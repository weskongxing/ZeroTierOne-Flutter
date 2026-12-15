#pragma once

#include <atomic>
#include <cstdint>
#include <functional>
#include <memory>
#include <string>
#include <vector>

struct TunAddress {
    bool is_ipv6 = false;
    uint8_t bytes[16] = {};
    uint8_t prefix_len = 0;
    std::string text;
};

struct TunRoute {
    bool is_ipv6 = false;
    uint8_t target[16] = {};
    uint8_t prefix_len = 0;
    bool has_via = false;
    uint8_t via[16] = {};
};

struct TunConfig {
    std::string adapter_name = "ZeroTierOne";
    uint32_t mtu = 2800;
    bool disable_ipv6 = false;
    bool route_via_zerotier = false;
    std::vector<TunAddress> addresses;
    std::vector<TunRoute> routes;
    std::vector<std::string> dns_servers;
    std::string dns_domain;
};

class TunBackend {
public:
    using PacketCallback = std::function<void(const uint8_t* data, size_t len)>;

    TunBackend();
    ~TunBackend();

    bool start(const TunConfig& config, PacketCallback on_outbound_packet, std::string& out_error);
    void writeInboundPacket(const uint8_t* data, size_t len);
    void stop();
    bool isRunning() const { return running_.load(); }

private:
    struct Impl;
    std::unique_ptr<Impl> impl_;
    std::atomic<bool> running_{false};
};
