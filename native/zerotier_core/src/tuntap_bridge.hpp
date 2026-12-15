#pragma once

#include <cstdint>
#include <deque>
#include <functional>
#include <mutex>
#include <unordered_map>
#include <vector>

#include "tun_backend.hpp"

/// Translates L3 IPv4/IPv6 packets from OS TUN <-> L2 Ethernet frames for ZeroTier Node,
/// mirroring ZeroTierOne-MD3E's `TunTapAdapter` + `ArpTable` + `NdpTable`.
class TunTapBridge {
public:
    using SendFrameFn = std::function<void(
        uint64_t nwid,
        uint64_t src_mac,
        uint64_t dst_mac,
        uint32_t ether_type,
        const uint8_t* data,
        size_t len)>;
    using InjectTunFn = std::function<void(const uint8_t* data, size_t len)>;

    TunTapBridge(SendFrameFn send_frame, InjectTunFn inject_tun);

    void configure(
        uint64_t nwid,
        uint64_t local_mac,
        const std::vector<TunAddress>& addresses,
        const std::vector<TunRoute>& routes);

    void reset();

    /// Called when an outbound L3 IP packet is read from OS TUN.
    void handleOutboundIpPacket(const uint8_t* packet, size_t len);

    /// Called when ZeroTier delivers an inbound L2 Ethernet frame.
    void handleInboundEthernetFrame(
        uint64_t nwid,
        uint64_t src_mac,
        uint64_t dst_mac,
        uint32_t ether_type,
        const uint8_t* frame_data,
        size_t len);

    /// Proactively sends ARP requests for all IPv4 managed-route gateways.
    void probeGateways();

private:
    static constexpr uint32_t kEtherIpv4 = 0x0800;
    static constexpr uint32_t kEtherArp = 0x0806;
    static constexpr uint32_t kEtherIpv6 = 0x86DD;
    static constexpr uint64_t kBroadcastMac = 0xFFFFFFFFFFFFULL;

    void handleOutboundIpv4(const uint8_t* packet, size_t len);
    void handleOutboundIpv6(const uint8_t* packet, size_t len);
    void handleInboundArp(uint64_t src_mac, const uint8_t* data, size_t len);
    void sendArpRequest(uint32_t target_ip_be);
    uint32_t resolveNextHopIpv4(uint32_t dst_ip_be) const;
    static uint64_t ipv4MulticastMac(uint32_t ip_be);
    static uint64_t ipv6MulticastMac(const uint8_t ip[16]);

    SendFrameFn send_frame_;
    InjectTunFn inject_tun_;

    mutable std::mutex mu_;
    uint64_t nwid_ = 0;
    uint64_t local_mac_ = 0;
    uint32_t local_ipv4_be_ = 0;
    uint8_t local_ipv4_prefix_ = 0;
    std::vector<TunRoute> routes_;
    std::unordered_map<uint32_t, uint64_t> arp_table_;
    std::unordered_map<uint32_t, std::deque<std::vector<uint8_t>>> pending_arp_;
};
