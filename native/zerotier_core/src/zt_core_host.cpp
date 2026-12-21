#include "zt_core_host.hpp"

#include <chrono>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <iomanip>
#include <memory>
#include <sstream>

#ifdef _WIN32
#include <winsock2.h>
#include <ws2tcpip.h>
#include <iphlpapi.h>
#else
#include <arpa/inet.h>
#include <fcntl.h>
#include <netinet/in.h>
#include <sys/select.h>
#include <sys/socket.h>
#include <unistd.h>
#endif

#ifdef __APPLE__
#include <SystemConfiguration/SystemConfiguration.h>
#include <net/if.h>

// Scope only the overlay UDP transport, never the user's traffic.
static bool bindTransport(int fd, bool ipv6, bool enable) {
    if (fd < 0) return true;
    unsigned index = 0;
    if (enable) {
        auto key = ipv6 ? CFSTR("State:/Network/Global/IPv6") : CFSTR("State:/Network/Global/IPv4");
        auto state = static_cast<CFDictionaryRef>(SCDynamicStoreCopyValue(nullptr, key));
        if (!state) return false;
        auto iface = static_cast<CFStringRef>(CFDictionaryGetValue(state, CFSTR("PrimaryInterface")));
        char name[IF_NAMESIZE];
        if (iface && CFStringGetCString(iface, name, sizeof(name), kCFStringEncodingUTF8))
            index = if_nametoindex(name);
        CFRelease(state);
        if (!index) return false;
    }
    return setsockopt(fd, ipv6 ? IPPROTO_IPV6 : IPPROTO_IP,
                      ipv6 ? IPV6_BOUND_IF : IP_BOUND_IF, &index, sizeof(index)) == 0;
}
#endif

namespace {
#ifdef _WIN32
// Supply the actual ephemeral UDP port to the SDK for trusted LAN peers.
void registerLanPaths(ZT_Node* node, SOCKET udp) {
    sockaddr_in bound{};
    int length = sizeof(bound);
    if (getsockname(udp, reinterpret_cast<sockaddr*>(&bound), &length) != 0) return;
    ULONG size = 0;
    const ULONG flags = GAA_FLAG_SKIP_ANYCAST | GAA_FLAG_SKIP_MULTICAST | GAA_FLAG_SKIP_DNS_SERVER;
    if (GetAdaptersAddresses(AF_INET, flags, nullptr, nullptr, &size) != ERROR_BUFFER_OVERFLOW) return;
    std::vector<unsigned char> buffer(size);
    auto* adapters = reinterpret_cast<IP_ADAPTER_ADDRESSES*>(buffer.data());
    if (GetAdaptersAddresses(AF_INET, flags, nullptr, adapters, &size) != NO_ERROR) return;
    for (auto* a = adapters; a; a = a->Next) {
        if (a->OperStatus != IfOperStatusUp ||
            (a->IfType != IF_TYPE_ETHERNET_CSMACD && a->IfType != IF_TYPE_IEEE80211)) continue;
        MIB_IF_ROW2 row{};
        row.InterfaceLuid = a->Luid;
        if (GetIfEntry2(&row) != NO_ERROR || !row.InterfaceAndOperStatusFlags.HardwareInterface) continue;
        for (auto* u = a->FirstUnicastAddress; u; u = u->Next) {
            if (u->DadState != IpDadStatePreferred || u->Address.lpSockaddr->sa_family != AF_INET) continue;
            sockaddr_storage candidate{};
            auto* addr = reinterpret_cast<sockaddr_in*>(&candidate);
            *addr = *reinterpret_cast<sockaddr_in*>(u->Address.lpSockaddr);
            addr->sin_port = bound.sin_port;
            ZT_Node_addLocalInterfaceAddress(node, &candidate);
        }
    }
}
#endif


std::string jsonEscape(const std::string& input) {
    std::string out;
    out.reserve(input.size() + 8);
    for (unsigned char c : input) {
        switch (c) {
            case '\"': out += "\\\""; break;
            case '\\': out += "\\\\"; break;
            case '\b': out += "\\b"; break;
            case '\f': out += "\\f"; break;
            case '\n': out += "\\n"; break;
            case '\r': out += "\\r"; break;
            case '\t': out += "\\t"; break;
            default:
                if (c < 0x20) {
                    char buf[8];
                    std::snprintf(buf, sizeof(buf), "\\u%04x", c);
                    out += buf;
                } else {
                    out.push_back(static_cast<char>(c));
                }
                break;
        }
    }
    return out;
}

std::string sockaddrToIpString(const struct sockaddr_storage& ss) {
    char buf[INET6_ADDRSTRLEN] = {};
    if (ss.ss_family == AF_INET) {
        const auto* s4 = reinterpret_cast<const struct sockaddr_in*>(&ss);
        if (inet_ntop(AF_INET, const_cast<in_addr*>(&s4->sin_addr), buf, sizeof(buf))) {
            return std::string(buf);
        }
    } else if (ss.ss_family == AF_INET6) {
        const auto* s6 = reinterpret_cast<const struct sockaddr_in6*>(&ss);
        if (inet_ntop(AF_INET6, const_cast<in6_addr*>(&s6->sin6_addr), buf, sizeof(buf))) {
            return std::string(buf);
        }
    }
    return {};
}

uint16_t sockaddrPort(const struct sockaddr_storage& ss) {
    if (ss.ss_family == AF_INET) {
        return ntohs(reinterpret_cast<const struct sockaddr_in*>(&ss)->sin_port);
    }
    if (ss.ss_family == AF_INET6) {
        return ntohs(reinterpret_cast<const struct sockaddr_in6*>(&ss)->sin6_port);
    }
    return 0;
}

std::string formatMac(uint64_t mac) {
    char buf[24];
    std::snprintf(
        buf, sizeof(buf), "%02x:%02x:%02x:%02x:%02x:%02x",
        static_cast<unsigned>((mac >> 40) & 0xFF),
        static_cast<unsigned>((mac >> 32) & 0xFF),
        static_cast<unsigned>((mac >> 24) & 0xFF),
        static_cast<unsigned>((mac >> 16) & 0xFF),
        static_cast<unsigned>((mac >> 8) & 0xFF),
        static_cast<unsigned>(mac & 0xFF));
    return std::string(buf);
}

const char* networkStatusToWire(enum ZT_VirtualNetworkStatus status) {
    switch (status) {
        case ZT_NETWORK_STATUS_REQUESTING_CONFIGURATION: return "REQUESTING_CONFIGURATION";
        case ZT_NETWORK_STATUS_OK: return "OK";
        case ZT_NETWORK_STATUS_ACCESS_DENIED: return "ACCESS_DENIED";
        case ZT_NETWORK_STATUS_NOT_FOUND: return "NOT_FOUND";
        case ZT_NETWORK_STATUS_PORT_ERROR: return "PORT_ERROR";
        case ZT_NETWORK_STATUS_CLIENT_TOO_OLD: return "CLIENT_TOO_OLD";
        case ZT_NETWORK_STATUS_AUTHENTICATION_REQUIRED: return "AUTHENTICATION_REQUIRED";
        default: return "UNKNOWN";
    }
}

const char* peerRoleToWire(enum ZT_PeerRole role) {
    switch (role) {
        case ZT_PEER_ROLE_PLANET: return "PLANET";
        case ZT_PEER_ROLE_MOON: return "MOON";
        case ZT_PEER_ROLE_LEAF:
        default: return "LEAF";
    }
}

void closePlatformSocket(int64_t fd) {
    if (fd < 0) return;
#ifdef _WIN32
    closesocket(static_cast<SOCKET>(fd));
#else
    close(static_cast<int>(fd));
#endif
}

}  // namespace

ZtCoreHost::ZtCoreHost(std::filesystem::path workdir, SnapshotCallback on_snapshot)
    : workdir_(std::move(workdir)),
      on_snapshot_(std::move(on_snapshot)),
      bridge_(
          [this](uint64_t nwid, uint64_t src_mac, uint64_t dst_mac, uint32_t ether_type,
                 const uint8_t* data, size_t len) {
              ZT_Node* node = nullptr;
              {
#ifdef __APPLE__
                  // Shutdown joins this utun reader while holding mu_.
                  std::unique_lock<std::mutex> lock(mu_, std::defer_lock);
                  while (!lock.try_lock()) {
                      if (!tun_.isRunning()) return;
                      std::this_thread::yield();
                  }
#else
                  std::lock_guard<std::mutex> lock(mu_);
#endif
                  node = node_;
              }
              if (!node) return;
              volatile int64_t next_deadline = 0;
              ZT_Node_processVirtualNetworkFrame(
                  node, nullptr, nowMs(), nwid, src_mac, dst_mac, ether_type, 0,
                  data, static_cast<unsigned int>(len), &next_deadline);
              if (next_deadline > 0) {
                  next_bg_deadline_.store(next_deadline);
              }
          },
          [this](const uint8_t* data, size_t len) {
              tun_.writeInboundPacket(data, len);
          }) {
    std::error_code ec;
    std::filesystem::create_directories(workdir_, ec);
    std::filesystem::create_directories(workdir_ / "moons.d", ec);
    std::filesystem::create_directories(workdir_ / "peers.d", ec);
    std::filesystem::create_directories(workdir_ / "networks.d", ec);
}

ZtCoreHost::~ZtCoreHost() {
    shutdown();
}

int64_t ZtCoreHost::nowMs() {
    using namespace std::chrono;
    return duration_cast<milliseconds>(system_clock::now().time_since_epoch()).count();
}

std::string ZtCoreHost::coreVersionString() {
    int major = 0, minor = 0, rev = 0;
    ZT_version(&major, &minor, &rev);
    return std::to_string(major) + "." + std::to_string(minor) + "." + std::to_string(rev);
}

std::string ZtCoreHost::formatHex64(uint64_t v, int width) {
    std::ostringstream oss;
    oss << std::hex << std::nouppercase << std::setfill('0') << std::setw(width) << v;
    return oss.str();
}

bool ZtCoreHost::probeIdentity(std::string& out_node_id, std::string& out_core_version, std::string& out_error) {
    std::lock_guard<std::mutex> lock(mu_);
    out_core_version = coreVersionString();

    if (node_) {
        out_node_id = formatHex64(ZT_Node_address(node_) & 0xFFFFFFFFFFULL, 10);
        node_id_hex_ = out_node_id;
        return true;
    }

    struct ZT_Node_Callbacks cbs = {};
    cbs.version = 0;
    cbs.statePutFunction = &ZtCoreHost::cbStatePut;
    cbs.stateGetFunction = &ZtCoreHost::cbStateGet;
    cbs.wirePacketSendFunction = &ZtCoreHost::cbWireSend;
    cbs.virtualNetworkFrameFunction = &ZtCoreHost::cbVirtualFrame;
    cbs.virtualNetworkConfigFunction = &ZtCoreHost::cbVirtualConfig;
    cbs.eventCallback = &ZtCoreHost::cbEvent;

    ZT_Node* tmp = nullptr;
    const auto rc = ZT_Node_new(&tmp, this, nullptr, &cbs, nowMs());
    if (rc != ZT_RESULT_OK || !tmp) {
        out_error = "ZT_Node_new failed with code " + std::to_string(static_cast<int>(rc));
        return false;
    }
    out_node_id = formatHex64(ZT_Node_address(tmp) & 0xFFFFFFFFFFULL, 10);
    node_id_hex_ = out_node_id;
    ZT_Node_delete(tmp);
    return true;
}

bool ZtCoreHost::openSocketsLocked(bool disable_ipv6, std::string& out_error) {
    closeSocketsLocked();

    const int64_t s4 = static_cast<int64_t>(socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP));
    if (s4 < 0) {
        out_error = "Failed to create IPv4 UDP socket";
        return false;
    }
    struct sockaddr_in addr4 = {};
#ifdef __APPLE__
    addr4.sin_len = sizeof(addr4);
#endif
    addr4.sin_family = AF_INET;
    addr4.sin_addr.s_addr = htonl(INADDR_ANY);
    addr4.sin_port = 0;
    if (bind(static_cast<decltype(socket(0, 0, 0))>(s4),
             reinterpret_cast<const struct sockaddr*>(&addr4), sizeof(addr4)) != 0) {
        closePlatformSocket(s4);
        out_error = "Failed to bind IPv4 UDP socket";
        return false;
    }
#ifdef __APPLE__
    // Bound recvfrom so shutdown can join idle UDP readers.
    const timeval receive_timeout = {0, 250000};
    setsockopt(s4, SOL_SOCKET, SO_RCVTIMEO, &receive_timeout, sizeof(receive_timeout));
#endif
    sock_v4_ = s4;

    if (!disable_ipv6) {
        const int64_t s6 = static_cast<int64_t>(socket(AF_INET6, SOCK_DGRAM, IPPROTO_UDP));
        if (s6 >= 0) {
#ifdef __APPLE__
            setsockopt(s6, SOL_SOCKET, SO_RCVTIMEO, &receive_timeout, sizeof(receive_timeout));
#endif
            int v6only = 1;
            setsockopt(static_cast<decltype(socket(0, 0, 0))>(s6), IPPROTO_IPV6, IPV6_V6ONLY,
                       reinterpret_cast<const char*>(&v6only), sizeof(v6only));
            struct sockaddr_in6 addr6 = {};
#ifdef __APPLE__
            addr6.sin6_len = sizeof(addr6);
#endif
            addr6.sin6_family = AF_INET6;
            addr6.sin6_addr = in6addr_any;
            addr6.sin6_port = 0;
            if (bind(static_cast<decltype(socket(0, 0, 0))>(s6),
                     reinterpret_cast<const struct sockaddr*>(&addr6), sizeof(addr6)) == 0) {
                sock_v6_ = s6;
            } else {
                closePlatformSocket(s6);
            }
        }
    }
    return true;
}

void ZtCoreHost::closeSocketsLocked() {
    if (sock_v4_ >= 0) {
        closePlatformSocket(sock_v4_);
        sock_v4_ = -1;
    }
    if (sock_v6_ >= 0) {
        closePlatformSocket(sock_v6_);
        sock_v6_ = -1;
    }
}

bool ZtCoreHost::startNodeLocked(bool use_custom_planet, bool disable_ipv6, std::string& out_error) {
    if (node_ && use_custom_planet_ == use_custom_planet && disable_ipv6_ == disable_ipv6) {
        return true;
    }
    stopNodeLocked();

    use_custom_planet_ = use_custom_planet;
    disable_ipv6_ = disable_ipv6;
    if (!openSocketsLocked(disable_ipv6, out_error)) {
        return false;
    }

    struct ZT_Node_Callbacks cbs = {};
    cbs.version = 0;
    cbs.statePutFunction = &ZtCoreHost::cbStatePut;
    cbs.stateGetFunction = &ZtCoreHost::cbStateGet;
    cbs.wirePacketSendFunction = &ZtCoreHost::cbWireSend;
    cbs.virtualNetworkFrameFunction = &ZtCoreHost::cbVirtualFrame;
    cbs.virtualNetworkConfigFunction = &ZtCoreHost::cbVirtualConfig;
    cbs.eventCallback = &ZtCoreHost::cbEvent;

    ZT_Node* created = nullptr;
    const auto rc = ZT_Node_new(&created, this, nullptr, &cbs, nowMs());
    if (rc != ZT_RESULT_OK || !created) {
        closeSocketsLocked();
        out_error = "ZT_Node_new failed with code " + std::to_string(static_cast<int>(rc));
        return false;
    }

    node_ = created;
#ifdef _WIN32
    registerLanPaths(node_, static_cast<SOCKET>(sock_v4_));
#endif
    node_id_hex_ = formatHex64(ZT_Node_address(node_) & 0xFFFFFFFFFFULL, 10);
    node_online_.store(false);
    running_.store(true);
    next_bg_deadline_.store(nowMs() + 50);

    const int64_t s4 = sock_v4_;
    const int64_t s6 = sock_v6_;
    wire_v4_thread_ = std::thread([this, s4]() { wireRecvLoop(s4); });
    if (s6 >= 0) {
        wire_v6_thread_ = std::thread([this, s6]() { wireRecvLoop(s6); });
    }
    // Serialize SDK callbacks outside the SDK lock and join before deleting the node.
    config_thread_ = std::thread([this]() {
        std::unique_lock<std::mutex> lock(config_mu_);
        while (true) {
            config_ready_.wait(lock, [this] { return !running_ || !config_jobs_.empty(); });
            if (!running_) return;
            auto job = std::move(config_jobs_.front());
            config_jobs_.pop_front();
            lock.unlock();
            job();
            lock.lock();
        }
    });
    bg_thread_ = std::thread([this]() { backgroundLoop(); });
    return true;
}

void ZtCoreHost::stopNodeLocked() {
    {
        std::lock_guard<std::mutex> lock(config_mu_);
        running_.store(false);
        config_jobs_.clear();
    }
    config_ready_.notify_one();
    closeSocketsLocked();

    // Release mutex while joining worker threads so callbacks cannot deadlock.
    auto v4 = std::move(wire_v4_thread_);
    auto v6 = std::move(wire_v6_thread_);
    auto bg = std::move(bg_thread_);
    ZT_Node* old_node = node_;
    node_ = nullptr;
    node_online_.store(false);
    has_active_network_ = false;
    connected_since_ms_ = 0;

    mu_.unlock();
    if (config_thread_.joinable()) config_thread_.join();
    tun_.stop();
    bridge_.reset();
    if (v4.joinable()) v4.join();
    if (v6.joinable()) v6.join();
    if (bg.joinable()) bg.join();
    if (old_node) {
        ZT_Node_delete(old_node);
    }
    mu_.lock();
}

bool ZtCoreHost::connect(const ConnectOptions& options, std::string& out_error) {
    std::string snapshot;
    {
        std::lock_guard<std::mutex> lock(mu_);
        last_error_.clear();
        connection_state_ = "CONNECTING";

        const bool need_restart = (node_ == nullptr) ||
                                  (use_custom_planet_ != options.use_custom_planet) ||
                                  (disable_ipv6_ != options.disable_ipv6);
        if (need_restart) {
            if (!startNodeLocked(options.use_custom_planet, options.disable_ipv6, out_error)) {
                connection_state_ = "ERROR";
                last_error_ = out_error;
                snapshot = buildSnapshotJsonLocked();
                goto emit_and_fail;
            }
        } else if (has_active_network_ && active_options_.network_id != options.network_id) {
            ZT_Node_leave(node_, active_options_.network_id, nullptr, nullptr);
            tun_.stop();
            bridge_.reset();
        }

        active_options_ = options;
        has_active_network_ = true;
        connected_since_ms_ = 0;

        for (const auto& m : options.moons) {
            ZT_Node_orbit(node_, nullptr, m.first, m.second);
        }

        const auto rc = ZT_Node_join(node_, options.network_id, nullptr, nullptr);
        if (rc != ZT_RESULT_OK) {
            out_error = "ZT_Node_join failed with code " + std::to_string(static_cast<int>(rc));
            connection_state_ = "ERROR";
            last_error_ = out_error;
            snapshot = buildSnapshotJsonLocked();
            goto emit_and_fail;
        }
        next_bg_deadline_.store(nowMs());
        snapshot = buildSnapshotJsonLocked();
    }

    if (on_snapshot_ && !snapshot.empty()) {
        on_snapshot_(snapshot);
    }
    return true;

emit_and_fail:
    if (on_snapshot_ && !snapshot.empty()) {
        on_snapshot_(snapshot);
    }
    return false;
}

void ZtCoreHost::disconnect() {
    std::string snapshot;
    {
        std::lock_guard<std::mutex> lock(mu_);
        // Preserve recent SDK configuration on stop. Explicit leave deletes it.
        stopNodeLocked();
        connection_state_ = "DISCONNECTED";
        last_error_.clear();
        active_options_ = ConnectOptions{};
        snapshot = buildSnapshotJsonLocked();
    }
    if (on_snapshot_ && !snapshot.empty()) {
        on_snapshot_(snapshot);
    }
}

bool ZtCoreHost::reconfigure(const ConnectOptions& options, std::string& out_error) {
    std::lock_guard<std::mutex> lock(mu_);
    // Discard a delayed settings update after the user switched networks.
    if (!node_ || !has_active_network_ || options.network_id != active_options_.network_id) {
        return true;
    }
    const bool need_restart = (use_custom_planet_ != options.use_custom_planet) ||
                              (disable_ipv6_ != options.disable_ipv6);
    active_options_ = options;
    if (need_restart) {
        mu_.unlock();
        const bool ok = connect(options, out_error);
        mu_.lock();
        return ok;
    }
    ZT_VirtualNetworkConfig* cfg = ZT_Node_networkConfig(node_, active_options_.network_id);
    if (cfg) {
        ZT_VirtualNetworkConfig copy = *cfg;
        ZT_Node_freeQueryResult(node_, cfg);
        mu_.unlock();
        applyNetworkConfig(copy.nwid, ZT_VIRTUAL_NETWORK_CONFIG_OPERATION_CONFIG_UPDATE, &copy);
        mu_.lock();
    }
    return true;
}

bool ZtCoreHost::orbitMoon(uint64_t world_id, uint64_t seed) {
    std::lock_guard<std::mutex> lock(mu_);
    if (!node_) return true;
    const auto rc = ZT_Node_orbit(node_, nullptr, world_id, seed);
    next_bg_deadline_.store(nowMs());
    return rc == ZT_RESULT_OK;
}

bool ZtCoreHost::deorbitMoon(uint64_t world_id) {
    std::lock_guard<std::mutex> lock(mu_);
    if (!node_) return true;
    const auto rc = ZT_Node_deorbit(node_, nullptr, world_id);
    next_bg_deadline_.store(nowMs());
    return rc == ZT_RESULT_OK;
}

bool ZtCoreHost::reloadPlanet(bool use_custom_planet, std::string& out_error) {
    ConnectOptions opts;
    bool was_connected = false;
    {
        std::lock_guard<std::mutex> lock(mu_);
        use_custom_planet_ = use_custom_planet;
        if (has_active_network_) {
            opts = active_options_;
            opts.use_custom_planet = use_custom_planet;
            was_connected = true;
        }
    }
    if (was_connected) {
        return connect(opts, out_error);
    }
    return true;
}

bool ZtCoreHost::resetIdentity(std::string& out_error) {
    disconnect();
    std::error_code ec;
    std::filesystem::remove(workdir_ / "identity.public", ec);
    std::filesystem::remove(workdir_ / "identity.secret", ec);
    std::string node_id, ver;
    const bool ok = probeIdentity(node_id, ver, out_error);
    pushSnapshotNow();
    return ok;
}

void ZtCoreHost::pushSnapshotNow() {
    std::string snapshot;
    {
        std::lock_guard<std::mutex> lock(mu_);
        // disconnect() publishes the final state after all workers have stopped.
        if (!running_ && connection_state_ != "DISCONNECTED" && connection_state_ != "ERROR") return;
        snapshot = buildSnapshotJsonLocked();
    }
    if (on_snapshot_ && !snapshot.empty()) {
        on_snapshot_(snapshot);
    }
}

void ZtCoreHost::shutdown() {
    std::lock_guard<std::mutex> lock(mu_);
    // Preserve recent SDK configuration on stop. Explicit leave deletes it.
    stopNodeLocked();
    connection_state_ = "DISCONNECTED";
}

void ZtCoreHost::wireRecvLoop(int64_t sock_fd) {
    uint8_t buf[65536];
    while (running_.load()) {
        fd_set rfds;
        FD_ZERO(&rfds);
        FD_SET(static_cast<decltype(socket(0, 0, 0))>(sock_fd), &rfds);
        struct timeval tv;
        tv.tv_sec = 0;
        tv.tv_usec = 200000;
        const int ready = select(static_cast<int>(sock_fd + 1), &rfds, nullptr, nullptr, &tv);
        if (ready <= 0) continue;

        struct sockaddr_storage remote = {};
        socklen_t remote_len = sizeof(remote);
        const auto n = recvfrom(
            static_cast<decltype(socket(0, 0, 0))>(sock_fd),
            reinterpret_cast<char*>(buf),
            static_cast<int>(sizeof(buf)),
            0,
            reinterpret_cast<struct sockaddr*>(&remote),
            &remote_len);
        if (n <= 0) {
            if (!running_.load()) break;
            continue;
        }

        ZT_Node* node = nullptr;
        {
            std::lock_guard<std::mutex> lock(mu_);
            node = node_;
        }
        if (!node) break;

        volatile int64_t next_deadline = 0;
        ZT_Node_processWirePacket(
            node, nullptr, nowMs(), sock_fd, &remote, buf,
            static_cast<unsigned int>(n), &next_deadline);
        if (next_deadline > 0) {
            next_bg_deadline_.store(next_deadline);
        }
    }
}

void ZtCoreHost::backgroundLoop() {
    int64_t last_snapshot_ms = 0;
    while (running_.load()) {
        const int64_t now = nowMs();
        const int64_t deadline = next_bg_deadline_.load();
        if (now >= deadline) {
            ZT_Node* node = nullptr;
            {
                std::lock_guard<std::mutex> lock(mu_);
                node = node_;
            }
            if (!node) break;
            volatile int64_t next_deadline = now + 250;
            ZT_Node_processBackgroundTasks(node, nullptr, now, &next_deadline);
            next_bg_deadline_.store(next_deadline > now ? next_deadline : now + 250);
        }

        if (now - last_snapshot_ms >= 1500) {
            last_snapshot_ms = now;
            pushSnapshotNow();
        }
        std::this_thread::sleep_for(std::chrono::milliseconds(40));
    }
}

void ZtCoreHost::applyNetworkConfig(
    uint64_t nwid,
    enum ZT_VirtualNetworkConfigOperation op,
    const ZT_VirtualNetworkConfig* cfg) {
    {
        std::lock_guard<std::mutex> lock(mu_);
        if (!has_active_network_ || active_options_.network_id != nwid) return;
    }
    if (op == ZT_VIRTUAL_NETWORK_CONFIG_OPERATION_DOWN ||
        op == ZT_VIRTUAL_NETWORK_CONFIG_OPERATION_DESTROY ||
        cfg == nullptr) {
        tun_.stop();
        bridge_.reset();
        pushSnapshotNow();
        return;
    }

    ConnectOptions opts;
    ZT_Node* node = nullptr;
    {
        std::lock_guard<std::mutex> lock(mu_);
        if (!has_active_network_ || active_options_.network_id != nwid) return;
        opts = active_options_;
        node = node_;
    }

    if (cfg->status != ZT_NETWORK_STATUS_OK) {
        // A cached configuration must not outlive a controller rejection.
        if (cfg->status == ZT_NETWORK_STATUS_ACCESS_DENIED ||
            cfg->status == ZT_NETWORK_STATUS_NOT_FOUND) {
            tun_.stop();
            bridge_.reset();
            std::error_code ec;
            std::filesystem::remove(workdir_ / "networks.d" / (formatHex64(nwid, 16) + ".conf"), ec);
            std::lock_guard<std::mutex> lock(mu_);
            connected_since_ms_ = 0;
            connection_state_ = "CONNECTING";
        }
        pushSnapshotNow();
        return;
    }

    TunConfig tun_cfg;
    tun_cfg.adapter_name = "ZeroTier " + formatHex64(nwid, 16);
    tun_cfg.mtu = cfg->mtu > 0 ? cfg->mtu : 2800;
    tun_cfg.disable_ipv6 = opts.disable_ipv6;
    tun_cfg.route_via_zerotier = opts.route_via_zerotier;

    for (unsigned int i = 0; i < cfg->assignedAddressCount; ++i) {
        const auto& ss = cfg->assignedAddresses[i];
        TunAddress addr;
        addr.prefix_len = static_cast<uint8_t>(sockaddrPort(ss));
        if (ss.ss_family == AF_INET) {
            addr.is_ipv6 = false;
            const auto* s4 = reinterpret_cast<const struct sockaddr_in*>(&ss);
            std::memcpy(addr.bytes, &s4->sin_addr, 4);
            addr.text = sockaddrToIpString(ss) + "/" + std::to_string(addr.prefix_len);
            tun_cfg.addresses.push_back(addr);
            if (node) {
                const uint32_t host_ip = ntohl(s4->sin_addr.s_addr);
                ZT_Node_multicastSubscribe(node, nullptr, nwid, 0xFFFFFFFFFFFFULL, host_ip);
            }
        } else if (ss.ss_family == AF_INET6 && !opts.disable_ipv6) {
            addr.is_ipv6 = true;
            const auto* s6 = reinterpret_cast<const struct sockaddr_in6*>(&ss);
            std::memcpy(addr.bytes, &s6->sin6_addr, 16);
            addr.text = sockaddrToIpString(ss) + "/" + std::to_string(addr.prefix_len);
            tun_cfg.addresses.push_back(addr);
        }
    }

    if (node) {
        ZT_Node_multicastSubscribe(node, nullptr, nwid, 0xFFFFFFFFFFFFULL, 0);
    }

    for (unsigned int i = 0; i < cfg->routeCount; ++i) {
        const auto& r = cfg->routes[i];
        TunRoute tr;
#ifdef __APPLE__
        if (sockaddrPort(r.target) == 0 && !opts.route_via_zerotier) continue;
#endif
        if (r.target.ss_family == AF_INET) {
            tr.is_ipv6 = false;
            tr.prefix_len = static_cast<uint8_t>(sockaddrPort(r.target));
            std::memcpy(tr.target, &reinterpret_cast<const struct sockaddr_in*>(&r.target)->sin_addr, 4);
            if (r.via.ss_family == AF_INET) {
                tr.has_via = true;
                std::memcpy(tr.via, &reinterpret_cast<const struct sockaddr_in*>(&r.via)->sin_addr, 4);
            }
            tun_cfg.routes.push_back(tr);
        } else if (r.target.ss_family == AF_INET6 && !opts.disable_ipv6) {
            tr.is_ipv6 = true;
            tr.prefix_len = static_cast<uint8_t>(sockaddrPort(r.target));
            std::memcpy(tr.target, &reinterpret_cast<const struct sockaddr_in6*>(&r.target)->sin6_addr, 16);
            if (r.via.ss_family == AF_INET6) {
                tr.has_via = true;
                std::memcpy(tr.via, &reinterpret_cast<const struct sockaddr_in6*>(&r.via)->sin6_addr, 16);
            }
            tun_cfg.routes.push_back(tr);
        }
    }

    if (opts.dns_mode == "NETWORK_DNS") {
        tun_cfg.dns_domain = cfg->dns.domain;
        for (int i = 0; i < ZT_MAX_DNS_SERVERS; ++i) {
            if (cfg->dns.server_addr[i].ss_family == 0) break;
            const auto ip = sockaddrToIpString(cfg->dns.server_addr[i]);
            if (!ip.empty()) tun_cfg.dns_servers.push_back(ip);
        }
    } else if (opts.dns_mode == "CUSTOM_DNS") {
        tun_cfg.dns_servers = opts.custom_dns_servers;
    }

    bridge_.configure(nwid, cfg->mac, tun_cfg.addresses, tun_cfg.routes);

    std::string tun_err;
#ifdef __APPLE__
    // A managed subnet can contain the physical endpoint of its own gateway.
    // Scope the transport before installing routes, including connected prefixes.
    // A missing primary interface (e.g. IPv6 on an IPv4-only host) must not
    // block the other family unless we are taking over its default route.
    bool scope4 = false, scope6 = false, default4 = false, default6 = false;
    for (const auto& a : tun_cfg.addresses) {
        (a.is_ipv6 ? scope6 : scope4) = true;
    }
    for (const auto& r : tun_cfg.routes) {
        (r.is_ipv6 ? scope6 : scope4) = true;
        if (!r.prefix_len) (r.is_ipv6 ? default6 : default4) = true;
    }
    bool transportReady;
    {
        std::lock_guard<std::mutex> lock(mu_);
        if (!node_ || node_ != node || !has_active_network_) return;
        const bool bound4 = bindTransport(sock_v4_, false, scope4);
        const bool bound6 = bindTransport(sock_v6_, true, scope6);
        transportReady = (bound4 || !default4) && (bound6 || !default6);
    }
    if (!transportReady) {
        tun_.stop();
        tun_err = "Cannot protect ZeroTier transport from default route recursion";
    }
    const bool ok = transportReady && tun_.start(
#else
    const bool ok = tun_.start(
#endif
        tun_cfg,
        [this](const uint8_t* data, size_t len) {
            bridge_.handleOutboundIpPacket(data, len);
        },
        tun_err);

    {
        std::lock_guard<std::mutex> lock(mu_);
        if (ok) {
            connection_state_ = "CONNECTED";
            last_error_.clear();
            if (connected_since_ms_ == 0) {
                connected_since_ms_ = std::chrono::duration_cast<std::chrono::milliseconds>(
                                          std::chrono::system_clock::now().time_since_epoch())
                                          .count();
            }
        } else {
            connection_state_ = "ERROR";
            last_error_ = tun_err;
        }
    }

    if (ok) {
        bridge_.probeGateways();
    }
    pushSnapshotNow();
}

std::string ZtCoreHost::buildSnapshotJsonLocked() {
    std::ostringstream oss;
    bool online = node_online_.load();
    std::string node_id = node_id_hex_;
    if (node_) {
        ZT_NodeStatus st = {};
        ZT_Node_status(node_, &st);
        online = st.online != 0;
        node_id = formatHex64(st.address & 0xFFFFFFFFFFULL, 10);
        node_id_hex_ = node_id;
    }

    oss << "{";
    oss << "\"type\":\"snapshot\",";
    oss << "\"connectionState\":\"" << jsonEscape(connection_state_) << "\",";
    if (has_active_network_) {
        oss << "\"activeNetworkIdHex\":\"" << jsonEscape(active_options_.network_id_hex) << "\",";
    } else {
        oss << "\"activeNetworkIdHex\":null,";
    }
    oss << "\"nodeIdHex\":\"" << jsonEscape(node_id) << "\",";
    oss << "\"nodeOnline\":" << (online ? "true" : "false") << ",";
    oss << "\"coreVersion\":\"" << jsonEscape(coreVersionString()) << "\",";
    if (last_error_.empty()) {
        oss << "\"lastError\":null,";
    } else {
        oss << "\"lastError\":\"" << jsonEscape(last_error_) << "\",";
    }
    if (connected_since_ms_ > 0) {
        oss << "\"connectedSinceMs\":" << connected_since_ms_ << ",";
    } else {
        oss << "\"connectedSinceMs\":null,";
    }

    // liveNetworkDetail
    if (node_ && has_active_network_) {
        ZT_VirtualNetworkConfig* cfg = ZT_Node_networkConfig(node_, active_options_.network_id);
        if (cfg) {
            oss << "\"liveNetworkDetail\":{";
            oss << "\"networkIdHex\":\"" << formatHex64(cfg->nwid, 16) << "\",";
            oss << "\"name\":\"" << jsonEscape(cfg->name) << "\",";
            oss << "\"status\":\"" << networkStatusToWire(cfg->status) << "\",";
            oss << "\"type\":\"" << (cfg->type == ZT_NETWORK_TYPE_PUBLIC ? "PUBLIC" : "PRIVATE") << "\",";
            oss << "\"macAddress\":\"" << formatMac(cfg->mac) << "\",";
            oss << "\"mtu\":" << cfg->mtu << ",";
            oss << "\"broadcastEnabled\":" << (cfg->broadcastEnabled ? "true" : "false") << ",";
            oss << "\"bridgeEnabled\":" << (cfg->bridge ? "true" : "false") << ",";

            oss << "\"assignedAddresses\":[";
            for (unsigned int i = 0; i < cfg->assignedAddressCount; ++i) {
                if (i > 0) oss << ",";
                const auto ip = sockaddrToIpString(cfg->assignedAddresses[i]);
                const auto prefix = sockaddrPort(cfg->assignedAddresses[i]);
                oss << "\"" << jsonEscape(ip + "/" + std::to_string(prefix)) << "\"";
            }
            oss << "],";

            oss << "\"managedRoutes\":[";
            for (unsigned int i = 0; i < cfg->routeCount; ++i) {
                if (i > 0) oss << ",";
                const auto target = sockaddrToIpString(cfg->routes[i].target);
                const auto prefix = sockaddrPort(cfg->routes[i].target);
                std::string entry = target + "/" + std::to_string(prefix);
                if (cfg->routes[i].via.ss_family != 0) {
                    const auto via = sockaddrToIpString(cfg->routes[i].via);
                    if (!via.empty()) entry += " via " + via;
                }
                oss << "\"" << jsonEscape(entry) << "\"";
            }
            oss << "],";

            oss << "\"dnsDomain\":\"" << jsonEscape(cfg->dns.domain) << "\",";
            oss << "\"dnsServers\":[";
            bool first_dns = true;
            for (int i = 0; i < ZT_MAX_DNS_SERVERS; ++i) {
                if (cfg->dns.server_addr[i].ss_family == 0) break;
                const auto ip = sockaddrToIpString(cfg->dns.server_addr[i]);
                if (ip.empty()) continue;
                if (!first_dns) oss << ",";
                first_dns = false;
                oss << "\"" << jsonEscape(ip) << "\"";
            }
            oss << "]},";
            ZT_Node_freeQueryResult(node_, cfg);
        } else {
            oss << "\"liveNetworkDetail\":null,";
        }
    } else {
        oss << "\"liveNetworkDetail\":null,";
    }

    // peers
    oss << "\"peers\":[";
    if (node_) {
        ZT_PeerList* list = ZT_Node_peers(node_);
        if (list) {
            for (unsigned long i = 0; i < list->peerCount; ++i) {
                if (i > 0) oss << ",";
                const auto& p = list->peers[i];
                std::string version = "-";
                if (p.versionMajor >= 0) {
                    version = std::to_string(p.versionMajor) + "." +
                              std::to_string(p.versionMinor) + "." +
                              std::to_string(p.versionRev);
                }
                std::string active_path;
                bool is_direct = false;
                for (unsigned int j = 0; j < p.pathCount; ++j) {
                    const auto& path = p.paths[j];
                    if (path.expired) continue;
                    const auto ip = sockaddrToIpString(path.address);
                    const auto port = sockaddrPort(path.address);
                    if (!ip.empty()) {
                        const std::string formatted = (path.address.ss_family == AF_INET6)
                                                          ? ("[" + ip + "]:" + std::to_string(port))
                                                          : (ip + ":" + std::to_string(port));
                        if (path.preferred || active_path.empty()) {
                            active_path = formatted;
                            is_direct = true;
                        }
                    }
                }

                oss << "{";
                oss << "\"addressHex\":\"" << formatHex64(p.address & 0xFFFFFFFFFFULL, 10) << "\",";
                oss << "\"role\":\"" << peerRoleToWire(p.role) << "\",";
                oss << "\"latencyMs\":" << p.latency << ",";
                oss << "\"version\":\"" << jsonEscape(version) << "\",";
                oss << "\"activePath\":\"" << jsonEscape(active_path) << "\",";
                oss << "\"isDirect\":" << (is_direct ? "true" : "false") << ",";
                oss << "\"pathCount\":" << p.pathCount;
                oss << "}";
            }
            ZT_Node_freeQueryResult(node_, list);
        }
    }
    oss << "]}";
    return oss.str();
}

std::filesystem::path ZtCoreHost::stateObjectPath(enum ZT_StateObjectType type, const uint64_t id[2]) const {
    switch (type) {
        case ZT_STATE_OBJECT_IDENTITY_PUBLIC:
            return workdir_ / "identity.public";
        case ZT_STATE_OBJECT_IDENTITY_SECRET:
            return workdir_ / "identity.secret";
        case ZT_STATE_OBJECT_PLANET:
            if (use_custom_planet_) {
                const auto custom = workdir_ / "planet.custom";
                if (std::filesystem::exists(custom)) return custom;
            }
            return workdir_ / "planet";
        case ZT_STATE_OBJECT_MOON:
            return workdir_ / "moons.d" / (formatHex64(id[0], 16) + ".moon");
        case ZT_STATE_OBJECT_PEER:
            return workdir_ / "peers.d" / formatHex64(id[0] & 0xFFFFFFFFFFULL, 10);
        case ZT_STATE_OBJECT_NETWORK_CONFIG:
            return workdir_ / "networks.d" / (formatHex64(id[0], 16) + ".conf");
        default:
            return {};
    }
}

void ZtCoreHost::cbStatePut(ZT_Node*, void* uptr, void*, enum ZT_StateObjectType type,
                            const uint64_t id[2], const void* data, int len) {
    auto* self = static_cast<ZtCoreHost*>(uptr);
    if (!self) return;
    // Never overwrite user's custom planet file from ZeroTier core auto-update.
    if (type == ZT_STATE_OBJECT_PLANET && self->use_custom_planet_) {
        return;
    }
    const auto path = self->stateObjectPath(type, id);
    if (path.empty()) return;
    std::error_code ec;
    if (len < 0) {
        std::filesystem::remove(path, ec);
        return;
    }
    std::filesystem::create_directories(path.parent_path(), ec);
    std::ofstream ofs(path, std::ios::binary | std::ios::trunc);
    if (ofs && data && len > 0) {
        ofs.write(static_cast<const char*>(data), len);
    }
}

int ZtCoreHost::cbStateGet(ZT_Node*, void* uptr, void*, enum ZT_StateObjectType type,
                           const uint64_t id[2], void* data, unsigned int len) {
    auto* self = static_cast<ZtCoreHost*>(uptr);
    if (!self || !data || len == 0) return -1;
    const auto path = self->stateObjectPath(type, id);
    if (path.empty() || !std::filesystem::exists(path)) return -1;
    if (type == ZT_STATE_OBJECT_NETWORK_CONFIG) {
        std::error_code ec;
        const auto modified = std::filesystem::last_write_time(path, ec);
        if (ec) return -1;
        const auto now = std::filesystem::file_time_type::clock::now();
        if (modified > now || now - modified > std::chrono::minutes(5)) return -1;
    }
    std::ifstream ifs(path, std::ios::binary | std::ios::ate);
    if (!ifs) return -1;
    const auto size = ifs.tellg();
    if (size < 0 || static_cast<uint64_t>(size) > len) return -1;
    ifs.seekg(0, std::ios::beg);
    ifs.read(static_cast<char*>(data), size);
    return static_cast<int>(ifs.gcount());
}

int ZtCoreHost::cbWireSend(ZT_Node*, void* uptr, void*, int64_t local_sock,
                           const struct sockaddr_storage* addr, const void* data,
                           unsigned int len, unsigned int ttl) {
    auto* self = static_cast<ZtCoreHost*>(uptr);
    if (!self || !addr || !data || len == 0) return -1;

    int64_t sock = local_sock;
    if (addr->ss_family == AF_INET) {
        sock = self->sock_v4_;
    } else if (addr->ss_family == AF_INET6) {
        if (self->disable_ipv6_) return 0;
        sock = self->sock_v6_;
    }
    if (sock < 0) return -1;

    // IP_TTL is socket-wide. Do not leak a short probe TTL to normal packets.
    std::unique_lock<std::mutex> lock(self->send_v4_, std::defer_lock);
    if (addr->ss_family == AF_INET) lock.lock();
    const auto fd = static_cast<decltype(socket(0, 0, 0))>(sock);
    int original = 0;
    socklen_t size = sizeof(original);
    bool changed = false;
    if (ttl > 0 && addr->ss_family == AF_INET &&
        getsockopt(fd, IPPROTO_IP, IP_TTL, reinterpret_cast<char*>(&original), &size) == 0) {
        const int value = static_cast<int>(ttl);
        changed = setsockopt(fd, IPPROTO_IP, IP_TTL,
                             reinterpret_cast<const char*>(&value), sizeof(value)) == 0;
    }

    const socklen_t addr_len = (addr->ss_family == AF_INET6)
                                   ? static_cast<socklen_t>(sizeof(struct sockaddr_in6))
                                   : static_cast<socklen_t>(sizeof(struct sockaddr_in));
    const auto sent = sendto(
        static_cast<decltype(socket(0, 0, 0))>(sock),
        static_cast<const char*>(data),
        static_cast<int>(len),
        0,
        reinterpret_cast<const struct sockaddr*>(addr),
        addr_len);
    if (changed) {
        setsockopt(fd, IPPROTO_IP, IP_TTL, reinterpret_cast<const char*>(&original), sizeof(original));
    }
    return sent >= 0 ? 0 : -1;
}

void ZtCoreHost::cbVirtualFrame(ZT_Node*, void* uptr, void*, uint64_t nwid, void**,
                                uint64_t src_mac, uint64_t dst_mac, unsigned int ether_type,
                                unsigned int /*vlan_id*/, const void* data, unsigned int len) {
    auto* self = static_cast<ZtCoreHost*>(uptr);
    if (!self || !data || len == 0) return;
    self->bridge_.handleInboundEthernetFrame(
        nwid, src_mac, dst_mac, ether_type,
        static_cast<const uint8_t*>(data), static_cast<size_t>(len));
}

int ZtCoreHost::cbVirtualConfig(ZT_Node*, void* uptr, void*, uint64_t nwid, void**,
                                enum ZT_VirtualNetworkConfigOperation op,
                                const ZT_VirtualNetworkConfig* cfg) {
    auto* self = static_cast<ZtCoreHost*>(uptr);
    if (!self) return 0;
    // The SDK owns cfg only for the duration of this callback.
    std::shared_ptr<ZT_VirtualNetworkConfig> copy;
    if (cfg) {
        copy = std::make_shared<ZT_VirtualNetworkConfig>(*cfg);
    }
    {
        std::lock_guard<std::mutex> lock(self->config_mu_);
        if (!self->running_) return 0;
        self->config_jobs_.emplace_back([self, nwid, op, copy]() {
            self->applyNetworkConfig(nwid, op, copy.get());
        });
    }
    self->config_ready_.notify_one();
    return 0;
}

void ZtCoreHost::cbEvent(ZT_Node*, void* uptr, void*, enum ZT_Event ev, const void* /*meta*/) {
    auto* self = static_cast<ZtCoreHost*>(uptr);
    if (!self) return;
    if (ev == ZT_EVENT_ONLINE) {
        self->node_online_.store(true);
    } else if (ev == ZT_EVENT_OFFLINE || ev == ZT_EVENT_DOWN) {
        self->node_online_.store(false);
    }
}
