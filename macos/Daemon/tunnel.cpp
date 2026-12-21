#include "mac_tunnel.hpp"
#include "client_requirement.h"
#include <arpa/inet.h>
#include <sys/kern_control.h>
#include <sys/sys_domain.h>
#include <sys/ioctl.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <spawn.h>
#include <unistd.h>
#include <string>
#include <vector>
#include <cstring>
#include <cerrno>
#include <cstdio>
#include <dispatch/dispatch.h>

#include <SystemConfiguration/SystemConfiguration.h>

using std::string;
extern "C" bool publishResolver(xpc_object_t, const char*, SCDynamicStoreRef*);

static bool run(std::vector<string> args) {
    std::vector<char*> argv;
    for (auto& a : args) argv.push_back(a.data());
    argv.push_back(nullptr);
    char* env[] = {nullptr};
    pid_t pid;
    if (posix_spawn(&pid, argv[0], nullptr, nullptr, argv.data(), env)) return false;
    int status;
    while (waitpid(pid, &status, 0) < 0) if (errno != EINTR) return false;
    return WIFEXITED(status) && WEXITSTATUS(status) == 0;
}

static bool configure(int fd, xpc_object_t request, string& error, SCDynamicStoreRef* session) {
    error = "Cannot open utun";
    ctl_info ctl{};
    strcpy(ctl.ctl_name, "com.apple.net.utun_control");
    if (fd < 0 || ioctl(fd, CTLIOCGINFO, &ctl)) return false;
    sockaddr_ctl addr{};
    addr.sc_len = sizeof(addr);
    addr.sc_family = AF_SYSTEM;
    addr.ss_sysaddr = AF_SYS_CONTROL;
    addr.sc_id = ctl.ctl_id;
    if (connect(fd, reinterpret_cast<sockaddr*>(&addr), sizeof(addr))) return false;
    char name[64]{};
    socklen_t len = sizeof(name);
    if (getsockopt(fd, SYSPROTO_CONTROL, 2 /* UTUN_OPT_IFNAME */, name, &len) ||
        !memchr(name, 0, sizeof(name)) || strncmp(name, "utun", 4) || !name[4] ||
        strspn(name + 4, "0123456789") != strlen(name + 4)) return false;
    const auto mtu = xpc_dictionary_get_uint64(request, "mtu");
    error = "Invalid tunnel configuration";
    if (mtu < 1280 || mtu > 10000) return false;
    if (!run({"/sbin/ifconfig", name, "mtu", std::to_string(mtu), "up"})) return false;
    bool v4 = false, v6 = false;
    for (bool route : {false, true}) {
        size_t size = 0;
        auto raw = static_cast<const uint8_t*>(xpc_dictionary_get_data(request,
            route ? "routes" : "addresses", &size));
        if (route && !size) continue;
        if (!raw || !size || size % sizeof(TunnelPrefix) || size > 256 * sizeof(TunnelPrefix)) return false;
        for (size_t i = 0; i < size; i += sizeof(TunnelPrefix)) {
            TunnelPrefix p;
            memcpy(&p, raw + i, sizeof(p));
            bool ipv6 = p.family == 6;
            if ((!ipv6 && p.family != 4) || (!route && !p.bits) || p.bits > (ipv6 ? 128 : 32)) return false;
            char ip[INET6_ADDRSTRLEN]{};
            if (!inet_ntop(ipv6 ? AF_INET6 : AF_INET, p.ip, ip, sizeof(ip))) return false;
            if (route) {
                if (!(ipv6 ? v6 : v4)) continue;
                // Two scoped-to-utun halves preserve the physical default.
                if (!p.bits) {
                    if (!xpc_dictionary_get_bool(request, "allowDefault")) return false;
                    for (auto half : ipv6 ? std::vector<string>{"::/1", "8000::/1"}
                                          : std::vector<string>{"0.0.0.0/1", "128.0.0.0/1"}) {
                        if (!run({"/sbin/route", "-n", "add", ipv6 ? "-inet6" : "-inet",
                                  "-net", half, "-interface", name})) {
                            error = "Cannot add split default " + half;
                            return false;
                        }
                    }
                    continue;
                }
                string prefix = string(ip) + "/" + std::to_string(p.bits);
                if (!run({"/sbin/route", "-n", "add", ipv6 ? "-inet6" : "-inet",
                          "-net", prefix, "-interface", name})) {
                    error = "Cannot add managed route " + prefix;
                    return false;
                }
            } else if (ipv6) {
                if (!run({"/sbin/ifconfig", name, "inet6", ip, "prefixlen",
                          std::to_string(p.bits), "alias"})) return false;
                v6 = true;
            } else {
                in_addr mask{htonl(0xffffffffu << (32 - p.bits))};
                char text[INET_ADDRSTRLEN]{};
                if (!inet_ntop(AF_INET, &mask, text, sizeof(text))) return false;
                std::vector<string> args{"/sbin/ifconfig", name, "inet", ip, ip, "netmask", text};
                if (v4) args.push_back("alias");
                if (!run(args)) return false;
                v4 = true;
            }
        }
    }
    error = "Cannot publish temporary tunnel DNS";
    return (v4 || v6) && publishResolver(request, name, session);
}

int main() {
    if (geteuid() != 0) return 1;
    auto queue = dispatch_queue_create("tunnel.serial", DISPATCH_QUEUE_SERIAL);
    auto listener = xpc_connection_create_mach_service(kTunnelService, queue, XPC_CONNECTION_MACH_SERVICE_LISTENER);
    if (!listener) return 2;
    xpc_connection_set_event_handler(listener, ^(xpc_object_t peer) {
        if (xpc_get_type(peer) != XPC_TYPE_CONNECTION) return;
        auto client = static_cast<xpc_connection_t>(peer);
        struct stat console{};
        if (stat("/dev/console", &console) || console.st_uid == 0 ||
            xpc_connection_get_euid(client) != console.st_uid ||
            xpc_connection_set_peer_code_signing_requirement(client, CLIENT_REQUIREMENT)) {
            xpc_connection_cancel(client);
            return;
        }
        xpc_connection_set_target_queue(client, queue);
        __block int held = -1;
        __block SCDynamicStoreRef session = nullptr;
        auto cleanup = ^{
            if (session) CFRelease(session);
            session = nullptr;
            if (held >= 0) close(held);
            held = -1;
        };
        xpc_connection_set_event_handler(client, ^(xpc_object_t request) {
            if (xpc_get_type(request) != XPC_TYPE_DICTIONARY) {
                cleanup();
                return;
            }
            auto reply = xpc_dictionary_create_reply(request);
            if (!reply) return;
            if (xpc_dictionary_get_bool(request, "release")) {
                cleanup();
            } else if (held < 0 && xpc_dictionary_get_uint64(request, "version") == 2) {
                int fd = socket(PF_SYSTEM, SOCK_DGRAM, SYSPROTO_CONTROL);
                string error;
                if (configure(fd, request, error, &session)) {
                    held = fd; // Retain until the recipient closes its XPC connection.
                    xpc_dictionary_set_fd(reply, "tunnel", fd);
                } else {
                    cleanup();
                    if (fd >= 0) close(fd);
                    xpc_dictionary_set_string(reply, "error", error.c_str());
                }
            }
            xpc_connection_send_message(client, reply);
            xpc_release(reply);
        });
        xpc_connection_resume(client);
    });
    xpc_connection_resume(listener);
    dispatch_main();
}
