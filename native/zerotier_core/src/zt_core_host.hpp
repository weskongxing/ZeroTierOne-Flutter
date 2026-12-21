#pragma once

#include <atomic>
#include <condition_variable>
#include <deque>
#include <cstdint>
#include <filesystem>
#include <functional>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

#include "ZeroTierOne.h"
#include "tun_backend.hpp"
#include "tuntap_bridge.hpp"

struct ConnectOptions {
    uint64_t network_id = 0;
    std::string network_id_hex;
    bool disable_ipv6 = false;
    bool route_via_zerotier = false;
    bool use_custom_planet = false;
    std::string dns_mode = "NO_DNS";  // NO_DNS | NETWORK_DNS | CUSTOM_DNS
    std::vector<std::string> custom_dns_servers;
    std::vector<std::pair<uint64_t, uint64_t>> moons;  // (worldId, seed)
};

class ZtCoreHost {
public:
    using SnapshotCallback = std::function<void(const std::string& json_line)>;

    explicit ZtCoreHost(std::filesystem::path workdir, SnapshotCallback on_snapshot = nullptr);
    ~ZtCoreHost();

    /// Ensures node identity exists and returns `(nodeIdHex, coreVersion)`.
    bool probeIdentity(std::string& out_node_id, std::string& out_core_version, std::string& out_error);

    bool connect(const ConnectOptions& options, std::string& out_error);
    void disconnect();
    bool reconfigure(const ConnectOptions& options, std::string& out_error);
    bool orbitMoon(uint64_t world_id, uint64_t seed);
    bool deorbitMoon(uint64_t world_id);
    bool reloadPlanet(bool use_custom_planet, std::string& out_error);
    bool resetIdentity(std::string& out_error);
    void pushSnapshotNow();

    void shutdown();

    static std::string coreVersionString();
    static std::string formatHex64(uint64_t v, int width);

private:
    static int64_t nowMs();
    bool startNodeLocked(bool use_custom_planet, bool disable_ipv6, std::string& out_error);
    void stopNodeLocked();

    bool openSocketsLocked(bool disable_ipv6, std::string& out_error);
    void closeSocketsLocked();

    void wireRecvLoop(int64_t sock_fd);
    void backgroundLoop();

    void applyNetworkConfig(uint64_t nwid, enum ZT_VirtualNetworkConfigOperation op,
                            const ZT_VirtualNetworkConfig* cfg);

    std::string buildSnapshotJsonLocked();

    // ZeroTier C callbacks
    static void cbStatePut(ZT_Node*, void* uptr, void*, enum ZT_StateObjectType type,
                           const uint64_t id[2], const void* data, int len);
    static int cbStateGet(ZT_Node*, void* uptr, void*, enum ZT_StateObjectType type,
                          const uint64_t id[2], void* data, unsigned int len);
    static int cbWireSend(ZT_Node*, void* uptr, void*, int64_t local_sock,
                          const struct sockaddr_storage* addr, const void* data,
                          unsigned int len, unsigned int ttl);
    static void cbVirtualFrame(ZT_Node*, void* uptr, void*, uint64_t nwid, void**,
                               uint64_t src_mac, uint64_t dst_mac, unsigned int ether_type,
                               unsigned int vlan_id, const void* data, unsigned int len);
    static int cbVirtualConfig(ZT_Node*, void* uptr, void*, uint64_t nwid, void**,
                               enum ZT_VirtualNetworkConfigOperation op,
                               const ZT_VirtualNetworkConfig* cfg);
    static void cbEvent(ZT_Node*, void* uptr, void*, enum ZT_Event ev, const void* meta);

    std::filesystem::path stateObjectPath(enum ZT_StateObjectType type, const uint64_t id[2]) const;

    std::filesystem::path workdir_;
    SnapshotCallback on_snapshot_;

    mutable std::mutex mu_;
    ZT_Node* node_ = nullptr;
    std::mutex config_mu_;
    std::condition_variable config_ready_;
    std::deque<std::function<void()>> config_jobs_;
    std::thread config_thread_;
    std::atomic<bool> running_{false};
    std::atomic<bool> node_online_{false};
    std::atomic<int64_t> next_bg_deadline_{0};

    bool use_custom_planet_ = false;
    bool disable_ipv6_ = false;
    ConnectOptions active_options_;
    bool has_active_network_ = false;
    std::string connection_state_ = "DISCONNECTED";
    std::string last_error_;
    int64_t connected_since_ms_ = 0;
    std::string node_id_hex_;

    std::mutex send_v4_;
    int64_t sock_v4_ = -1;
    int64_t sock_v6_ = -1;
    std::thread wire_v4_thread_;
    std::thread wire_v6_thread_;
    std::thread bg_thread_;

    TunBackend tun_;
    TunTapBridge bridge_;
};
