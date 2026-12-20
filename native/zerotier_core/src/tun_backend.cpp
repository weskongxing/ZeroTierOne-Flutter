#include "tun_backend.hpp"

#include <algorithm>
#include <cstring>
#include <sstream>
#include <thread>

#ifdef _WIN32
#include <winsock2.h>
#include <ws2tcpip.h>
#include <windows.h>
#include <iphlpapi.h>
#include <netioapi.h>
#include <wintun.h>
#endif

#if defined(_WIN32) || defined(__APPLE__)
#include <mutex>

// A controller may renew credentials without changing the OS interface.
static bool sameInterface(const TunConfig& a, const TunConfig& b) {
    return a.adapter_name == b.adapter_name && a.mtu == b.mtu &&
        a.disable_ipv6 == b.disable_ipv6 && a.route_via_zerotier == b.route_via_zerotier &&
        a.dns_servers == b.dns_servers && a.dns_domain == b.dns_domain &&
        std::equal(a.addresses.begin(), a.addresses.end(), b.addresses.begin(), b.addresses.end(),
            [](const TunAddress& x, const TunAddress& y) {
                return x.is_ipv6 == y.is_ipv6 && x.prefix_len == y.prefix_len &&
                    std::memcmp(x.bytes, y.bytes, sizeof(x.bytes)) == 0;
            }) &&
        std::equal(a.routes.begin(), a.routes.end(), b.routes.begin(), b.routes.end(),
            [](const TunRoute& x, const TunRoute& y) {
                return x.is_ipv6 == y.is_ipv6 && x.prefix_len == y.prefix_len &&
                    x.has_via == y.has_via && std::memcmp(x.target, y.target, sizeof(x.target)) == 0 &&
                    std::memcmp(x.via, y.via, sizeof(x.via)) == 0;
            });
}

#endif

#ifdef _WIN32
struct TunBackend::Impl {
    std::recursive_mutex lifecycle;
    std::mutex receive;
    TunConfig applied;
    HMODULE wintun_mod = nullptr;
    WINTUN_CREATE_ADAPTER_FUNC* create_adapter = nullptr;
    WINTUN_OPEN_ADAPTER_FUNC* open_adapter = nullptr;
    WINTUN_CLOSE_ADAPTER_FUNC* close_adapter = nullptr;
    WINTUN_GET_ADAPTER_LUID_FUNC* get_adapter_luid = nullptr;
    WINTUN_START_SESSION_FUNC* start_session = nullptr;
    WINTUN_END_SESSION_FUNC* end_session = nullptr;
    WINTUN_GET_READ_WAIT_EVENT_FUNC* get_read_event = nullptr;
    WINTUN_RECEIVE_PACKET_FUNC* receive_packet = nullptr;
    WINTUN_RELEASE_RECEIVE_PACKET_FUNC* release_packet = nullptr;
    WINTUN_ALLOCATE_SEND_PACKET_FUNC* allocate_send_packet = nullptr;
    WINTUN_SEND_PACKET_FUNC* send_packet = nullptr;

    WINTUN_ADAPTER_HANDLE adapter = nullptr;
    WINTUN_SESSION_HANDLE session = nullptr;
    HANDLE stop_event = nullptr;
    NET_LUID luid{};
    std::thread read_thread;
    std::wstring adapter_name_w;

    bool loadWintun(std::string& err) {
        if (wintun_mod) return true;
        wchar_t exe_path[MAX_PATH] = {};
        GetModuleFileNameW(nullptr, exe_path, MAX_PATH);
        std::wstring dir(exe_path);
        const size_t pos = dir.find_last_of(L"\\/");
        if (pos != std::wstring::npos) {
            dir = dir.substr(0, pos + 1);
        }
        std::wstring dll_path = dir + L"wintun.dll";
        wintun_mod = LoadLibraryExW(dll_path.c_str(), nullptr, LOAD_WITH_ALTERED_SEARCH_PATH);
        if (!wintun_mod) {
            wintun_mod = LoadLibraryW(L"wintun.dll");
        }
        if (!wintun_mod) {
            err = "Failed to load wintun.dll next to zerotier-core.exe";
            return false;
        }
#define LOAD_SYM(field, name, type)                                   \
    field = reinterpret_cast<type*>(GetProcAddress(wintun_mod, name)); \
    if (!field) {                                                     \
        err = std::string("Missing Wintun export: ") + name;          \
        return false;                                                 \
    }
        LOAD_SYM(create_adapter, "WintunCreateAdapter", WINTUN_CREATE_ADAPTER_FUNC);
        LOAD_SYM(open_adapter, "WintunOpenAdapter", WINTUN_OPEN_ADAPTER_FUNC);
        LOAD_SYM(close_adapter, "WintunCloseAdapter", WINTUN_CLOSE_ADAPTER_FUNC);
        LOAD_SYM(get_adapter_luid, "WintunGetAdapterLUID", WINTUN_GET_ADAPTER_LUID_FUNC);
        LOAD_SYM(start_session, "WintunStartSession", WINTUN_START_SESSION_FUNC);
        LOAD_SYM(end_session, "WintunEndSession", WINTUN_END_SESSION_FUNC);
        LOAD_SYM(get_read_event, "WintunGetReadWaitEvent", WINTUN_GET_READ_WAIT_EVENT_FUNC);
        LOAD_SYM(receive_packet, "WintunReceivePacket", WINTUN_RECEIVE_PACKET_FUNC);
        LOAD_SYM(release_packet, "WintunReleaseReceivePacket", WINTUN_RELEASE_RECEIVE_PACKET_FUNC);
        LOAD_SYM(allocate_send_packet, "WintunAllocateSendPacket", WINTUN_ALLOCATE_SEND_PACKET_FUNC);
        LOAD_SYM(send_packet, "WintunSendPacket", WINTUN_SEND_PACKET_FUNC);
#undef LOAD_SYM
        return true;
    }

    static void runHiddenCommand(const std::wstring& cmd) {
        STARTUPINFOW si{};
        si.cb = sizeof(si);
        si.dwFlags = STARTF_USESHOWWINDOW;
        si.wShowWindow = SW_HIDE;
        PROCESS_INFORMATION pi{};
        std::wstring mutable_cmd = cmd;
        if (CreateProcessW(nullptr, mutable_cmd.data(), nullptr, nullptr, FALSE,
                           CREATE_NO_WINDOW, nullptr, nullptr, &si, &pi)) {
            WaitForSingleObject(pi.hProcess, 4000);
            CloseHandle(pi.hThread);
            CloseHandle(pi.hProcess);
        }
    }

    void configureIpAndRoutes(const TunConfig& cfg) {
        // Assign unicast IPv4 & IPv6 addresses
        for (const auto& addr : cfg.addresses) {
            if (addr.is_ipv6 && cfg.disable_ipv6) continue;
            MIB_UNICASTIPADDRESS_ROW row;
            InitializeUnicastIpAddressEntry(&row);
            row.InterfaceLuid = luid;
            row.OnLinkPrefixLength = addr.prefix_len;
            row.DadState = IpDadStatePreferred;
            if (!addr.is_ipv6) {
                row.Address.Ipv4.sin_family = AF_INET;
                std::memcpy(&row.Address.Ipv4.sin_addr, addr.bytes, 4);
            } else {
                row.Address.Ipv6.sin6_family = AF_INET6;
                std::memcpy(&row.Address.Ipv6.sin6_addr, addr.bytes, 16);
            }
            CreateUnicastIpAddressEntry(&row);
        }

        // Set interface MTU
        MIB_IPINTERFACE_ROW ifRow;
        InitializeIpInterfaceEntry(&ifRow);
        ifRow.Family = AF_INET;
        ifRow.InterfaceLuid = luid;
        if (GetIpInterfaceEntry(&ifRow) == NO_ERROR) {
            ifRow.NlMtu = cfg.mtu > 0 ? cfg.mtu : 2800;
            ifRow.SitePrefixLength = 0;
            SetIpInterfaceEntry(&ifRow);
        }

        // Install managed routes
        for (const auto& route : cfg.routes) {
            if (route.is_ipv6 && cfg.disable_ipv6) continue;
            if (route.prefix_len == 0 && !cfg.route_via_zerotier) continue;

            if (route.prefix_len == 0 && !route.is_ipv6 && cfg.route_via_zerotier) {
                // Split default route (0.0.0.0/1 + 128.0.0.0/1) to avoid clobbering physical default
                const uint8_t halves[2][4] = {{0, 0, 0, 0}, {128, 0, 0, 0}};
                for (int i = 0; i < 2; ++i) {
                    MIB_IPFORWARD_ROW2 r;
                    InitializeIpForwardEntry(&r);
                    r.InterfaceLuid = luid;
                    r.DestinationPrefix.Prefix.Ipv4.sin_family = AF_INET;
                    std::memcpy(&r.DestinationPrefix.Prefix.Ipv4.sin_addr, halves[i], 4);
                    r.DestinationPrefix.PrefixLength = 1;
                    r.NextHop.Ipv4.sin_family = AF_INET;
                    if (route.has_via) {
                        std::memcpy(&r.NextHop.Ipv4.sin_addr, route.via, 4);
                    }
                    r.Metric = 10;
                    CreateIpForwardEntry2(&r);
                }
                continue;
            }

            MIB_IPFORWARD_ROW2 r;
            InitializeIpForwardEntry(&r);
            r.InterfaceLuid = luid;
            if (!route.is_ipv6) {
                r.DestinationPrefix.Prefix.Ipv4.sin_family = AF_INET;
                std::memcpy(&r.DestinationPrefix.Prefix.Ipv4.sin_addr, route.target, 4);
                r.NextHop.Ipv4.sin_family = AF_INET;
                if (route.has_via) {
                    std::memcpy(&r.NextHop.Ipv4.sin_addr, route.via, 4);
                }
            } else {
                r.DestinationPrefix.Prefix.Ipv6.sin6_family = AF_INET6;
                std::memcpy(&r.DestinationPrefix.Prefix.Ipv6.sin6_addr, route.target, 16);
                r.NextHop.Ipv6.sin6_family = AF_INET6;
                if (route.has_via) {
                    std::memcpy(&r.NextHop.Ipv6.sin6_addr, route.via, 16);
                }
            }
            r.DestinationPrefix.PrefixLength = route.prefix_len;
            r.Metric = 25;
            CreateIpForwardEntry2(&r);
        }

        // Configure interface DNS via netsh if requested
        if (!cfg.dns_servers.empty()) {
            bool first_v4 = true;
            bool first_v6 = true;
            for (const auto& s : cfg.dns_servers) {
                const bool is_v6 = s.find(':') != std::string::npos;
                if (is_v6 && cfg.disable_ipv6) continue;
                std::wstring ws(s.begin(), s.end());
                if (!is_v6) {
                    if (first_v4) {
                        runHiddenCommand(L"netsh interface ipv4 set dnsservers name=\"" +
                                         adapter_name_w + L"\" static " + ws + L" primary validate=no");
                        first_v4 = false;
                    } else {
                        runHiddenCommand(L"netsh interface ipv4 add dnsservers name=\"" +
                                         adapter_name_w + L"\" " + ws + L" validate=no");
                    }
                } else {
                    if (first_v6) {
                        runHiddenCommand(L"netsh interface ipv6 set dnsservers name=\"" +
                                         adapter_name_w + L"\" static " + ws + L" primary validate=no");
                        first_v6 = false;
                    } else {
                        runHiddenCommand(L"netsh interface ipv6 add dnsservers name=\"" +
                                         adapter_name_w + L"\" " + ws + L" validate=no");
                    }
                }
            }
        }
    }
};

TunBackend::TunBackend() : impl_(std::make_unique<Impl>()) {}
TunBackend::~TunBackend() { stop(); }

bool TunBackend::start(const TunConfig& config, PacketCallback on_outbound_packet, std::string& out_error) {
    std::lock_guard<std::recursive_mutex> lock(impl_->lifecycle);
    if (running_.load() && sameInterface(config, impl_->applied)) return true;
    stop();
    if (!impl_->loadWintun(out_error)) return false;

    impl_->adapter_name_w.assign(config.adapter_name.begin(), config.adapter_name.end());
    // Clean up any stale adapter with same name before creating fresh session
    if (auto existing = impl_->open_adapter(impl_->adapter_name_w.c_str())) {
        impl_->close_adapter(existing);
    }

    static const GUID kAdapterGuid = {
        0x7a12f4c1, 0x4b22, 0x4e89, {0x9c, 0x3f, 0x2d, 0x91, 0x51, 0x10, 0xab, 0x01}};
    impl_->adapter = impl_->create_adapter(impl_->adapter_name_w.c_str(), L"ZeroTierOne", &kAdapterGuid);
    if (!impl_->adapter) {
        DWORD code = GetLastError();
        if (code == ERROR_ACCESS_DENIED) {
            out_error = "Administrator privileges required to create Wintun virtual adapter";
        } else {
            out_error = "WintunCreateAdapter failed (Win32 error " + std::to_string(code) + ")";
        }
        return false;
    }

    impl_->get_adapter_luid(impl_->adapter, &impl_->luid);
    impl_->configureIpAndRoutes(config);

    impl_->session = impl_->start_session(impl_->adapter, 0x400000); // 4 MiB ring
    if (!impl_->session) {
        DWORD code = GetLastError();
        impl_->close_adapter(impl_->adapter);
        impl_->adapter = nullptr;
        out_error = "WintunStartSession failed (Win32 error " + std::to_string(code) + ")";
        return false;
    }

    impl_->applied = config;
    impl_->stop_event = CreateEventW(nullptr, TRUE, FALSE, nullptr);
    running_.store(true);

    impl_->read_thread = std::thread([this, cb = std::move(on_outbound_packet)]() {
        HANDLE wait_handles[2] = {
            impl_->get_read_event(impl_->session),
            impl_->stop_event,
        };
        while (running_.load()) {
            DWORD packet_size = 0;
            BYTE* packet = impl_->receive_packet(impl_->session, &packet_size);
            if (packet) {
                if (packet_size > 0 && cb) {
                    cb(packet, static_cast<size_t>(packet_size));
                }
                impl_->release_packet(impl_->session, packet);
                continue;
            }
            if (GetLastError() == ERROR_NO_MORE_ITEMS) {
                DWORD res = WaitForMultipleObjects(2, wait_handles, FALSE, 500);
                if (res == WAIT_OBJECT_0 + 1) break;
            } else {
                break;
            }
        }
    });

    return true;
}

void TunBackend::writeInboundPacket(const uint8_t* data, size_t len) {
    std::lock_guard<std::mutex> lock(impl_->receive);
    if (!running_.load() || !impl_->session || !data || len == 0) return;
    BYTE* dst = impl_->allocate_send_packet(impl_->session, static_cast<DWORD>(len));
    if (!dst) return;
    std::memcpy(dst, data, len);
    impl_->send_packet(impl_->session, dst);
}

void TunBackend::stop() {
    std::lock_guard<std::recursive_mutex> lock(impl_->lifecycle);
    running_.store(false);
    if (impl_->stop_event) {
        SetEvent(impl_->stop_event);
    }
    if (impl_->read_thread.joinable()) {
        impl_->read_thread.join();
    }
    std::lock_guard<std::mutex> receiveLock(impl_->receive);
    if (impl_->session) {
        impl_->end_session(impl_->session);
        impl_->session = nullptr;
    }
    if (impl_->adapter) {
        impl_->close_adapter(impl_->adapter);
        impl_->adapter = nullptr;
    }
    if (impl_->stop_event) {
        CloseHandle(impl_->stop_event);
        impl_->stop_event = nullptr;
    }
}

#elif defined(__linux__) || defined(__APPLE__)
#include <arpa/inet.h>
#include <cstdlib>
#include <errno.h>
#include <fcntl.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <unistd.h>

#ifdef __linux__
#include <linux/if.h>
#include <linux/if_tun.h>
#else
#include <spawn.h>
#include <sys/wait.h>
#include <poll.h>
#include <crt_externs.h>
#if __has_include(<net/if_utun.h>)
#include <net/if_utun.h>
#else
#define UTUN_CONTROL_NAME "com.apple.net.utun_control"
#define UTUN_OPT_IFNAME 2
#endif
#include <sys/kern_control.h>
#include <sys/sys_domain.h>

// Only fixed utilities, a kernel-provided utun index, and numeric IP data are
// elevated. Never pass a network name, path, DNS string or user command here.
static bool configureMacInterface(const std::string& name, const TunConfig& cfg,
                                  std::string& error) {
    std::ostringstream commands;
    commands << "set -e; /sbin/ifconfig " << name << " mtu "
             << std::clamp<uint32_t>(cfg.mtu, 1280, 10000) << " up";
    bool ipv4 = false;
    bool ipv6 = false;
    for (const auto& addr : cfg.addresses) {
        if (addr.is_ipv6 && cfg.disable_ipv6) continue;
        char ip[INET6_ADDRSTRLEN] = {};
        if (!inet_ntop(addr.is_ipv6 ? AF_INET6 : AF_INET, addr.bytes, ip, sizeof(ip)) ||
            addr.prefix_len == 0 || addr.prefix_len > (addr.is_ipv6 ? 128 : 32)) {
            error = "Invalid macOS tunnel address";
            return false;
        }
        commands << "; /sbin/ifconfig " << name;
        if (addr.is_ipv6) {
            commands << " inet6 " << ip << " prefixlen " << unsigned(addr.prefix_len) << " alias";
            ipv6 = true;
        } else {
            in_addr mask{};
            mask.s_addr = htonl(0xffffffffu << (32 - addr.prefix_len));
            char netmask[INET_ADDRSTRLEN] = {};
            inet_ntop(AF_INET, &mask, netmask, sizeof(netmask));
            commands << " inet " << ip << " " << ip << " netmask " << netmask;
            if (ipv4) commands << " alias";
            ipv4 = true;
        }
    }
    if (!ipv4 && !ipv6) {
        error = "No usable macOS tunnel address";
        return false;
    }

    // utun is point-to-point. The packet bridge resolves next-hop MACs.
    // Never replace an existing system route or redirect the default route.
    for (const auto& route : cfg.routes) {
        if ((route.is_ipv6 ? !ipv6 : !ipv4) || route.prefix_len == 0 ||
            route.prefix_len > (route.is_ipv6 ? 128 : 32)) continue;
        char ip[INET6_ADDRSTRLEN] = {};
        if (!inet_ntop(route.is_ipv6 ? AF_INET6 : AF_INET, route.target, ip, sizeof(ip))) continue;
        commands << "; /sbin/route -n add " << (route.is_ipv6 ? "-inet6" : "-inet")
                 << " -net " << ip << "/" << unsigned(route.prefix_len)
                 << " -interface " << name
                 << " || /sbin/route -n get " << (route.is_ipv6 ? "-inet6 " : "-inet ")
                 << ip << " | /usr/bin/grep -Eq 'interface: " << name << "$'";
    }
    const std::string command = commands.str();
    const char* args[] = {"/usr/bin/osascript", "-e", "on run argv",
                          "-e", "do shell script (item 1 of argv) with administrator privileges",
                          "-e", "end run", command.c_str(), nullptr};
    pid_t child = 0;
    if (posix_spawn(&child, args[0], nullptr, nullptr, const_cast<char**>(args),
                    *_NSGetEnviron()) != 0) {
        error = "Could not open the macOS authorization dialog";
        return false;
    }
    int status = 0;
    pid_t done;
    do {
        done = waitpid(child, &status, 0);
    } while (done < 0 && errno == EINTR);
    if (done != child || !WIFEXITED(status) || WEXITSTATUS(status) != 0) {
        error = "macOS authorization cancelled or tunnel setup failed. Disconnect and reconnect to retry.";
        return false;
    }
    return true;
}
#endif

struct TunBackend::Impl {
#ifdef __APPLE__
    std::recursive_mutex lifecycle;
    std::mutex receive;
    TunConfig applied;
    bool declined = false;
#endif
    int fd = -1;
    std::string if_name;
    std::thread read_thread;
};

TunBackend::TunBackend() : impl_(std::make_unique<Impl>()) {}
TunBackend::~TunBackend() { stop(); }

bool TunBackend::start(const TunConfig& config, PacketCallback on_outbound_packet, std::string& out_error) {
#ifdef __APPLE__
    std::lock_guard<std::recursive_mutex> lock(impl_->lifecycle);
    if (sameInterface(config, impl_->applied)) {
        if (running_.load()) return true;
        if (impl_->declined) {
            out_error = "macOS network setup failed. Disconnect and reconnect to retry.";
            return false;
        }
    }
#endif
    stop();
#ifdef __linux__
    int fd = open("/dev/net/tun", O_RDWR);
    if (fd < 0) {
        out_error = "Failed to open /dev/net/tun (requires root / CAP_NET_ADMIN)";
        return false;
    }
    struct ifreq ifr{};
    ifr.ifr_flags = IFF_TUN | IFF_NO_PI;
    std::strncpy(ifr.ifr_name, "ztfl0", IFNAMSIZ - 1);
    if (ioctl(fd, TUNSETIFF, &ifr) < 0) {
        close(fd);
        out_error = "TUNSETIFF failed (requires root / CAP_NET_ADMIN)";
        return false;
    }
    impl_->fd = fd;
    impl_->if_name = ifr.ifr_name;
    std::string up = "ip link set dev " + impl_->if_name + " mtu " + std::to_string(config.mtu) + " up";
    (void)std::system(up.c_str());
    for (const auto& addr : config.addresses) {
        if (addr.is_ipv6 && config.disable_ipv6) continue;
        std::string cmd = "ip addr add " + addr.text + " dev " + impl_->if_name;
        (void)std::system(cmd.c_str());
    }
#else
    if (config.addresses.empty()) {
        out_error = "Waiting for an assigned ZeroTier address";
        return false;
    }
    int fd = socket(PF_SYSTEM, SOCK_DGRAM, SYSPROTO_CONTROL);
    if (fd < 0) {
        out_error = "Failed to create utun control socket (requires root)";
        return false;
    }
    struct ctl_info info{};
    std::strncpy(info.ctl_name, UTUN_CONTROL_NAME, sizeof(info.ctl_name) - 1);
    if (ioctl(fd, CTLIOCGINFO, &info) < 0) {
        close(fd);
        out_error = "CTLIOCGINFO failed for utun";
        return false;
    }
    struct sockaddr_ctl sc{};
    sc.sc_id = info.ctl_id;
    sc.sc_len = sizeof(sc);
    sc.sc_family = AF_SYSTEM;
    sc.ss_sysaddr = AF_SYS_CONTROL;
    sc.sc_unit = 0;
    if (connect(fd, reinterpret_cast<struct sockaddr*>(&sc), sizeof(sc)) < 0) {
        close(fd);
        out_error = "Failed to connect utun control socket (requires root)";
        return false;
    }
    char name[64] = {};
    socklen_t namelen = sizeof(name);
    if (getsockopt(fd, SYSPROTO_CONTROL, UTUN_OPT_IFNAME, name, &namelen) != 0 ||
        !std::memchr(name, 0, sizeof(name)) || std::strncmp(name, "utun", 4) ||
        !name[4] || std::strspn(name + 4, "0123456789") != std::strlen(name + 4)) {
        close(fd);
        out_error = "Cannot determine macOS utun interface";
        return false;
    }
    if (fcntl(fd, F_SETFD, FD_CLOEXEC) < 0 || fcntl(fd, F_SETFL, O_NONBLOCK) < 0) {
        close(fd);
        out_error = "Cannot set macOS tunnel socket flags";
        return false;
    }
    if (!configureMacInterface(name, config, out_error)) {
        close(fd);
        impl_->applied = config;
        impl_->declined = true;
        return false;
    }
    impl_->applied = config;
    impl_->if_name = name;
    impl_->fd = fd;
#endif
    running_.store(true);
    impl_->read_thread = std::thread([this, cb = std::move(on_outbound_packet)]() {
        uint8_t buf[65536];
        while (running_.load()) {
#ifdef __APPLE__
            pollfd event{impl_->fd, POLLIN, 0};
            const int ready = poll(&event, 1, 150);
            if (ready == 0 || (ready < 0 && errno == EINTR)) continue;
            if (ready < 0 || !(event.revents & POLLIN)) break;
#endif
            ssize_t n = read(impl_->fd, buf, sizeof(buf));
            if (n <= 0) {
                if (n < 0 && (errno == EINTR || errno == EAGAIN)) continue;
                break;
            }
#ifdef __APPLE__
            if (n > 4 && cb) cb(buf + 4, static_cast<size_t>(n - 4));
#else
            if (cb) cb(buf, static_cast<size_t>(n));
#endif
        }
    });
    return true;
}

void TunBackend::writeInboundPacket(const uint8_t* data, size_t len) {
#ifdef __APPLE__
    std::lock_guard<std::mutex> lock(impl_->receive);
#endif
    if (!running_.load() || impl_->fd < 0 || !data || len == 0) return;
#ifdef __APPLE__
    uint8_t frame[65540];
    if (len + 4 > sizeof(frame)) return;
    uint32_t af = ((data[0] >> 4) == 6) ? htonl(AF_INET6) : htonl(AF_INET);
    std::memcpy(frame, &af, 4);
    std::memcpy(frame + 4, data, len);
    (void)write(impl_->fd, frame, len + 4);
#else
    (void)write(impl_->fd, data, len);
#endif
}

void TunBackend::stop() {
#ifdef __APPLE__
    std::lock_guard<std::recursive_mutex> lock(impl_->lifecycle);
    impl_->declined = false;
    running_.store(false);
    if (impl_->read_thread.joinable()) impl_->read_thread.join();
    std::lock_guard<std::mutex> receiveLock(impl_->receive);
#else
    running_.store(false);
#endif
    if (impl_->fd >= 0) {
        close(impl_->fd);
        impl_->fd = -1;
    }
    if (impl_->read_thread.joinable()) {
        impl_->read_thread.join();
    }
}
#endif
