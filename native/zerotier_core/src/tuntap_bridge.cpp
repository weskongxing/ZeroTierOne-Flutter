#include "tuntap_bridge.hpp"

#include <algorithm>
#include <cstring>

namespace {

uint32_t readBe32(const uint8_t* p) {
    return (static_cast<uint32_t>(p[0]) << 24) |
           (static_cast<uint32_t>(p[1]) << 16) |
           (static_cast<uint32_t>(p[2]) << 8) |
           static_cast<uint32_t>(p[3]);
}

void writeBe32(uint8_t* p, uint32_t v) {
    p[0] = static_cast<uint8_t>((v >> 24) & 0xFF);
    p[1] = static_cast<uint8_t>((v >> 16) & 0xFF);
    p[2] = static_cast<uint8_t>((v >> 8) & 0xFF);
    p[3] = static_cast<uint8_t>(v & 0xFF);
}

void writeMac48(uint8_t* p, uint64_t mac) {
    p[0] = static_cast<uint8_t>((mac >> 40) & 0xFF);
    p[1] = static_cast<uint8_t>((mac >> 32) & 0xFF);
    p[2] = static_cast<uint8_t>((mac >> 24) & 0xFF);
    p[3] = static_cast<uint8_t>((mac >> 16) & 0xFF);
    p[4] = static_cast<uint8_t>((mac >> 8) & 0xFF);
    p[5] = static_cast<uint8_t>(mac & 0xFF);
}

uint64_t readMac48(const uint8_t* p) {
    return (static_cast<uint64_t>(p[0]) << 40) |
           (static_cast<uint64_t>(p[1]) << 32) |
           (static_cast<uint64_t>(p[2]) << 24) |
           (static_cast<uint64_t>(p[3]) << 16) |
           (static_cast<uint64_t>(p[4]) << 8) |
           static_cast<uint64_t>(p[5]);
}

uint32_t prefixMask32(uint8_t prefix) {
    if (prefix == 0) return 0;
    if (prefix >= 32) return 0xFFFFFFFFu;
    return 0xFFFFFFFFu << (32 - prefix);
}

bool isIpv4Multicast(uint32_t ip_be) {
    return (ip_be & 0xF0000000u) == 0xE0000000u;
}

bool isIpv4Broadcast(uint32_t ip_be, uint32_t local_ip_be, uint8_t prefix) {
    if (ip_be == 0xFFFFFFFFu) return true;
    if (local_ip_be != 0 && prefix > 0 && prefix < 32) {
        const uint32_t mask = prefixMask32(prefix);
        const uint32_t bcast = (local_ip_be & mask) | (~mask);
        if (ip_be == bcast) return true;
    }
    return false;
}

}  // namespace

TunTapBridge::TunTapBridge(SendFrameFn send_frame, InjectTunFn inject_tun)
    : send_frame_(std::move(send_frame)), inject_tun_(std::move(inject_tun)) {}

void TunTapBridge::configure(
    uint64_t nwid,
    uint64_t local_mac,
    const std::vector<TunAddress>& addresses,
    const std::vector<TunRoute>& routes) {
    std::lock_guard<std::mutex> lock(mu_);
    const bool network_changed = (nwid_ != nwid);
    nwid_ = nwid;
    local_mac_ = local_mac & 0xFFFFFFFFFFFFULL;
    local_ipv4_be_ = 0;
    local_ipv4_prefix_ = 0;
    for (const auto& addr : addresses) {
        if (!addr.is_ipv6) {
            local_ipv4_be_ = readBe32(addr.bytes);
            local_ipv4_prefix_ = addr.prefix_len;
            break;
        }
    }
    routes_ = routes;
    if (network_changed) {
        arp_table_.clear();
        pending_arp_.clear();
    }
}

void TunTapBridge::reset() {
    std::lock_guard<std::mutex> lock(mu_);
    nwid_ = 0;
    local_mac_ = 0;
    local_ipv4_be_ = 0;
    local_ipv4_prefix_ = 0;
    routes_.clear();
    arp_table_.clear();
    pending_arp_.clear();
}

void TunTapBridge::handleOutboundIpPacket(const uint8_t* packet, size_t len) {
    if (!packet || len < 20) return;
    const uint8_t version = (packet[0] >> 4) & 0x0F;
    if (version == 4) {
        handleOutboundIpv4(packet, len);
    } else if (version == 6 && len >= 40) {
        handleOutboundIpv6(packet, len);
    }
}

void TunTapBridge::handleOutboundIpv4(const uint8_t* packet, size_t len) {
    uint64_t nwid = 0;
    uint64_t src_mac = 0;
    uint64_t dst_mac = 0;
    bool need_arp = false;
    uint32_t arp_target = 0;

    const uint32_t dst_ip_be = readBe32(packet + 16);
    {
        std::lock_guard<std::mutex> lock(mu_);
        if (nwid_ == 0 || local_mac_ == 0) return;
        nwid = nwid_;
        src_mac = local_mac_;

        if (isIpv4Broadcast(dst_ip_be, local_ipv4_be_, local_ipv4_prefix_)) {
            dst_mac = kBroadcastMac;
        } else if (isIpv4Multicast(dst_ip_be)) {
            dst_mac = ipv4MulticastMac(dst_ip_be);
        } else {
            const uint32_t next_hop = resolveNextHopIpv4(dst_ip_be);
            auto it = arp_table_.find(next_hop);
            if (it != arp_table_.end()) {
                dst_mac = it->second;
            } else {
                auto& queue = pending_arp_[next_hop];
                if (queue.size() < 16) {
                    queue.emplace_back(packet, packet + len);
                }
                need_arp = true;
                arp_target = next_hop;
            }
        }
    }

    if (need_arp) {
        sendArpRequest(arp_target);
        return;
    }

    if (send_frame_) {
        send_frame_(nwid, src_mac, dst_mac, kEtherIpv4, packet, len);
    }
}

void TunTapBridge::handleOutboundIpv6(const uint8_t* packet, size_t len) {
    uint64_t nwid = 0;
    uint64_t src_mac = 0;
    {
        std::lock_guard<std::mutex> lock(mu_);
        if (nwid_ == 0 || local_mac_ == 0) return;
        nwid = nwid_;
        src_mac = local_mac_;
    }

    const uint8_t* dst_ip = packet + 24;
    uint64_t dst_mac = kBroadcastMac;
    if (dst_ip[0] == 0xFF) {
        dst_mac = ipv6MulticastMac(dst_ip);
    } else if (dst_ip[0] == 0xFC && (dst_ip[1] == 0x00 || (dst_ip[1] & 0xFE) == 0x00)) {
        // ZeroTier 6PLANE or RFC4193 unicast addressing: fallback to broadcast / NDP
        dst_mac = kBroadcastMac;
    }

    if (send_frame_) {
        send_frame_(nwid, src_mac, dst_mac, kEtherIpv6, packet, len);
    }
}

void TunTapBridge::handleInboundEthernetFrame(
    uint64_t nwid,
    uint64_t src_mac,
    uint64_t /*dst_mac*/,
    uint32_t ether_type,
    const uint8_t* frame_data,
    size_t len) {
    if (!frame_data || len == 0) return;

    {
        std::lock_guard<std::mutex> lock(mu_);
        if (nwid_ == 0 || nwid != nwid_) return;
    }

    if (ether_type == kEtherArp) {
        handleInboundArp(src_mac, frame_data, len);
        return;
    }

    if (ether_type == kEtherIpv4 && len >= 20) {
        const uint32_t src_ip_be = readBe32(frame_data + 12);
        if (src_ip_be != 0 && src_mac != 0 && src_mac != kBroadcastMac) {
            std::deque<std::vector<uint8_t>> queued;
            uint64_t active_nwid = 0;
            uint64_t local_mac = 0;
            {
                std::lock_guard<std::mutex> lock(mu_);
                arp_table_[src_ip_be] = src_mac & 0xFFFFFFFFFFFFULL;
                auto qit = pending_arp_.find(src_ip_be);
                if (qit != pending_arp_.end()) {
                    queued = std::move(qit->second);
                    pending_arp_.erase(qit);
                    active_nwid = nwid_;
                    local_mac = local_mac_;
                }
            }
            if (send_frame_) {
                for (const auto& pkt : queued) {
                    send_frame_(active_nwid, local_mac, src_mac & 0xFFFFFFFFFFFFULL,
                                kEtherIpv4, pkt.data(), pkt.size());
                }
            }
        }
        if (inject_tun_) {
            inject_tun_(frame_data, len);
        }
        return;
    }

    if (ether_type == kEtherIpv6 && len >= 40) {
        if (inject_tun_) {
            inject_tun_(frame_data, len);
        }
    }
}

void TunTapBridge::handleInboundArp(uint64_t /*src_mac*/, const uint8_t* data, size_t len) {
    if (len < 28) return;
    const uint16_t htype = static_cast<uint16_t>((data[0] << 8) | data[1]);
    const uint16_t ptype = static_cast<uint16_t>((data[2] << 8) | data[3]);
    const uint8_t hlen = data[4];
    const uint8_t plen = data[5];
    const uint16_t oper = static_cast<uint16_t>((data[6] << 8) | data[7]);
    if (htype != 1 || ptype != kEtherIpv4 || hlen != 6 || plen != 4) return;

    const uint64_t sha = readMac48(data + 8);
    const uint32_t spa = readBe32(data + 14);
    const uint32_t tpa = readBe32(data + 24);

    std::deque<std::vector<uint8_t>> flush_packets;
    uint64_t active_nwid = 0;
    uint64_t local_mac = 0;
    bool should_reply = false;

    {
        std::lock_guard<std::mutex> lock(mu_);
        active_nwid = nwid_;
        local_mac = local_mac_;
        if (spa != 0 && sha != 0) {
            arp_table_[spa] = sha;
            auto it = pending_arp_.find(spa);
            if (it != pending_arp_.end()) {
                flush_packets = std::move(it->second);
                pending_arp_.erase(it);
            }
        }
        if (oper == 1 && local_ipv4_be_ != 0 && tpa == local_ipv4_be_) {
            should_reply = true;
        }
    }

    if (should_reply && send_frame_ && active_nwid != 0 && local_mac != 0) {
        uint8_t reply[28] = {};
        reply[0] = 0x00; reply[1] = 0x01;  // Ethernet
        reply[2] = 0x08; reply[3] = 0x00;  // IPv4
        reply[4] = 6; reply[5] = 4;
        reply[6] = 0x00; reply[7] = 0x02;  // ARP reply
        writeMac48(reply + 8, local_mac);
        writeBe32(reply + 14, tpa);
        writeMac48(reply + 18, sha);
        writeBe32(reply + 24, spa);
        send_frame_(active_nwid, local_mac, sha, kEtherArp, reply, sizeof(reply));
    }

    if (send_frame_ && active_nwid != 0 && local_mac != 0) {
        for (const auto& pkt : flush_packets) {
            send_frame_(active_nwid, local_mac, sha, kEtherIpv4, pkt.data(), pkt.size());
        }
    }
}

void TunTapBridge::sendArpRequest(uint32_t target_ip_be) {
    uint64_t nwid = 0;
    uint64_t local_mac = 0;
    uint32_t local_ip = 0;
    {
        std::lock_guard<std::mutex> lock(mu_);
        nwid = nwid_;
        local_mac = local_mac_;
        local_ip = local_ipv4_be_;
    }
    if (nwid == 0 || local_mac == 0 || local_ip == 0 || !send_frame_) return;

    uint8_t req[28] = {};
    req[0] = 0x00; req[1] = 0x01;  // Ethernet
    req[2] = 0x08; req[3] = 0x00;  // IPv4
    req[4] = 6; req[5] = 4;
    req[6] = 0x00; req[7] = 0x01;  // ARP request
    writeMac48(req + 8, local_mac);
    writeBe32(req + 14, local_ip);
    std::memset(req + 18, 0, 6);
    writeBe32(req + 24, target_ip_be);

    send_frame_(nwid, local_mac, kBroadcastMac, kEtherArp, req, sizeof(req));
}

void TunTapBridge::probeGateways() {
    std::vector<uint32_t> gateways;
    {
        std::lock_guard<std::mutex> lock(mu_);
        for (const auto& r : routes_) {
            if (!r.is_ipv6 && r.has_via) {
                const uint32_t via = readBe32(r.via);
                if (via != 0 && arp_table_.find(via) == arp_table_.end()) {
                    gateways.push_back(via);
                }
            }
        }
    }
    for (uint32_t gw : gateways) {
        sendArpRequest(gw);
    }
}

uint32_t TunTapBridge::resolveNextHopIpv4(uint32_t dst_ip_be) const {
    if (local_ipv4_be_ != 0 && local_ipv4_prefix_ > 0) {
        const uint32_t mask = prefixMask32(local_ipv4_prefix_);
        if ((dst_ip_be & mask) == (local_ipv4_be_ & mask)) {
            return dst_ip_be;
        }
    }

    int best_prefix = -1;
    uint32_t best_next_hop = dst_ip_be;
    for (const auto& r : routes_) {
        if (r.is_ipv6) continue;
        const uint32_t target = readBe32(r.target);
        const uint32_t mask = prefixMask32(r.prefix_len);
        if ((dst_ip_be & mask) == (target & mask)) {
            if (static_cast<int>(r.prefix_len) > best_prefix) {
                best_prefix = static_cast<int>(r.prefix_len);
                best_next_hop = r.has_via ? readBe32(r.via) : dst_ip_be;
            }
        }
    }
    return best_next_hop;
}

uint64_t TunTapBridge::ipv4MulticastMac(uint32_t ip_be) {
    return 0x01005E000000ULL | static_cast<uint64_t>(ip_be & 0x007FFFFFu);
}

uint64_t TunTapBridge::ipv6MulticastMac(const uint8_t ip[16]) {
    return 0x333300000000ULL |
           (static_cast<uint64_t>(ip[12]) << 24) |
           (static_cast<uint64_t>(ip[13]) << 16) |
           (static_cast<uint64_t>(ip[14]) << 8) |
           static_cast<uint64_t>(ip[15]);
}
