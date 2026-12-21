#include <atomic>
#include <chrono>
#include <csignal>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <iostream>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

#include "zt_core_host.hpp"

#ifdef _WIN32
#include <winsock2.h>
#include <ws2tcpip.h>
#include <windows.h>
#else
#include <arpa/inet.h>
#include <netinet/in.h>
#include <signal.h>
#include <sys/socket.h>
#include <unistd.h>
#endif

namespace {

std::atomic<bool> g_stop{false};

void signalHandler(int) {
    g_stop.store(true);
}

// Minimal JSON field extractors for our controlled newline-delimited IPC protocol.
std::string extractJsonString(const std::string& json, const std::string& key, const std::string& def = "") {
    const std::string needle = "\"" + key + "\"";
    auto pos = json.find(needle);
    if (pos == std::string::npos) return def;
    pos = json.find(':', pos + needle.size());
    if (pos == std::string::npos) return def;
    ++pos;
    while (pos < json.size() && (json[pos] == ' ' || json[pos] == '\t')) ++pos;
    if (pos >= json.size() || json[pos] != '\"') return def;
    ++pos;
    std::string out;
    while (pos < json.size()) {
        char c = json[pos++];
        if (c == '\\' && pos < json.size()) {
            char next = json[pos++];
            switch (next) {
                case '\"': out.push_back('\"'); break;
                case '\\': out.push_back('\\'); break;
                case 'n': out.push_back('\n'); break;
                case 'r': out.push_back('\r'); break;
                case 't': out.push_back('\t'); break;
                default: out.push_back(next); break;
            }
        } else if (c == '\"') {
            break;
        } else {
            out.push_back(c);
        }
    }
    return out;
}

bool extractJsonBool(const std::string& json, const std::string& key, bool def = false) {
    const std::string needle = "\"" + key + "\"";
    auto pos = json.find(needle);
    if (pos == std::string::npos) return def;
    pos = json.find(':', pos + needle.size());
    if (pos == std::string::npos) return def;
    ++pos;
    while (pos < json.size() && (json[pos] == ' ' || json[pos] == '\t')) ++pos;
    if (json.compare(pos, 4, "true") == 0) return true;
    if (json.compare(pos, 5, "false") == 0) return false;
    return def;
}

std::vector<std::string> extractJsonStringArray(const std::string& json, const std::string& key) {
    std::vector<std::string> out;
    const std::string needle = "\"" + key + "\"";
    auto pos = json.find(needle);
    if (pos == std::string::npos) return out;
    pos = json.find('[', pos + needle.size());
    if (pos == std::string::npos) return out;
    ++pos;
    while (pos < json.size()) {
        while (pos < json.size() && (json[pos] == ' ' || json[pos] == ',' || json[pos] == '\t')) ++pos;
        if (pos >= json.size() || json[pos] == ']') break;
        if (json[pos] != '\"') break;
        ++pos;
        std::string item;
        while (pos < json.size()) {
            char c = json[pos++];
            if (c == '\\' && pos < json.size()) {
                item.push_back(json[pos++]);
            } else if (c == '\"') {
                break;
            } else {
                item.push_back(c);
            }
        }
        out.push_back(item);
    }
    return out;
}

uint64_t parseHex64(const std::string& hex) {
    if (hex.empty()) return 0;
    try {
        return std::stoull(hex, nullptr, 16);
    } catch (...) {
        return 0;
    }
}

ConnectOptions parseConnectOptions(const std::string& line) {
    ConnectOptions opts;
    opts.network_id_hex = extractJsonString(line, "networkIdHex");
    opts.network_id = parseHex64(opts.network_id_hex);
    opts.disable_ipv6 = extractJsonBool(line, "disableIpv6", false);
    opts.route_via_zerotier = extractJsonBool(line, "routeViaZeroTier", false);
    opts.use_custom_planet = extractJsonBool(line, "useCustomPlanet", false);
    opts.dns_mode = extractJsonString(line, "dnsMode", "NO_DNS");
    opts.custom_dns_servers = extractJsonStringArray(line, "customDnsServers");
    const auto moons_raw = extractJsonStringArray(line, "moons");
    for (const auto& entry : moons_raw) {
        const auto sep = entry.find(':');
        if (sep == std::string::npos) continue;
        const uint64_t world_id = parseHex64(entry.substr(0, sep));
        const uint64_t seed = parseHex64(entry.substr(sep + 1));
        if (world_id != 0) {
            opts.moons.emplace_back(world_id, seed);
        }
    }
    return opts;
}

void startParentWatchdog(uint64_t parent_pid) {
    if (parent_pid == 0) return;
    std::thread([parent_pid]() {
#ifdef _WIN32
        HANDLE h = OpenProcess(SYNCHRONIZE, FALSE, static_cast<DWORD>(parent_pid));
        if (h) {
            WaitForSingleObject(h, INFINITE);
            CloseHandle(h);
            g_stop.store(true);
            return;
        }
        // If parent already exited before OpenProcess succeeded, trigger immediate stop.
        if (GetLastError() == ERROR_INVALID_PARAMETER) {
            g_stop.store(true);
            return;
        }
        while (!g_stop.load()) {
            std::this_thread::sleep_for(std::chrono::milliseconds(500));
            HANDLE probe = OpenProcess(SYNCHRONIZE, FALSE, static_cast<DWORD>(parent_pid));
            if (!probe) {
                if (GetLastError() == ERROR_INVALID_PARAMETER) {
                    g_stop.store(true);
                    return;
                }
            } else {
                const DWORD res = WaitForSingleObject(probe, 0);
                CloseHandle(probe);
                if (res == WAIT_OBJECT_0) {
                    g_stop.store(true);
                    return;
                }
            }
        }
#else
        while (!g_stop.load()) {
            if (kill(static_cast<pid_t>(parent_pid), 0) != 0) {
                g_stop.store(true);
                return;
            }
            std::this_thread::sleep_for(std::chrono::milliseconds(500));
        }
#endif
    }).detach();
}

}  // namespace

int main(int argc, char** argv) {
#ifdef _WIN32
    WSADATA wsa = {};
    WSAStartup(MAKEWORD(2, 2), &wsa);
#endif
#ifdef __APPLE__
    std::signal(SIGPIPE, SIG_IGN);
#endif
    std::signal(SIGINT, signalHandler);
    std::signal(SIGTERM, signalHandler);

    bool probe_identity = false;
    std::string workdir;
    uint16_t ipc_port = 0;
    std::string token;
    uint64_t parent_pid = 0;

    for (int i = 1; i < argc; ++i) {
        const std::string arg = argv[i];
        if (arg == "--probe-identity") {
            probe_identity = true;
        } else if (arg == "--workdir" && i + 1 < argc) {
            workdir = argv[++i];
        } else if (arg == "--ipc-port" && i + 1 < argc) {
            ipc_port = static_cast<uint16_t>(std::atoi(argv[++i]));
        } else if (arg == "--token" && i + 1 < argc) {
            token = argv[++i];
        } else if (arg == "--parent-pid" && i + 1 < argc) {
            parent_pid = static_cast<uint64_t>(std::strtoull(argv[++i], nullptr, 10));
        }
    }

    if (workdir.empty()) {
        std::cerr << "{\"error\":\"--workdir is required\"}\n";
#ifdef _WIN32
        WSACleanup();
#endif
        return 2;
    }

    if (probe_identity) {
        ZtCoreHost host(workdir);
        std::string node_id;
        std::string core_ver;
        std::string err;
        if (!host.probeIdentity(node_id, core_ver, err)) {
            std::cerr << "{\"error\":\"" << err << "\"}\n";
#ifdef _WIN32
            WSACleanup();
#endif
            return 1;
        }
        std::cout << "{\"nodeIdHex\":\"" << node_id
                  << "\",\"coreVersion\":\"" << core_ver << "\"}\n";
        std::cout.flush();
#ifdef _WIN32
        WSACleanup();
#endif
        return 0;
    }

    if (ipc_port == 0) {
        std::cerr << "{\"error\":\"--ipc-port is required\"}\n";
#ifdef _WIN32
        WSACleanup();
#endif
        return 2;
    }

    // Zero-residue parent watchdog (second line of defense alongside Windows Job Object).
    startParentWatchdog(parent_pid);

    auto ipc_sock = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
#ifdef _WIN32
    const bool invalid_ipc = (ipc_sock == INVALID_SOCKET);
#else
    const bool invalid_ipc = (ipc_sock < 0);
#endif
    if (invalid_ipc) {
        std::cerr << "{\"error\":\"failed to create IPC socket\"}\n";
#ifdef _WIN32
        WSACleanup();
#endif
        return 3;
    }

    struct sockaddr_in server = {};
#ifdef __APPLE__
    server.sin_len = sizeof(server);
#endif
    server.sin_family = AF_INET;
    server.sin_port = htons(ipc_port);
    inet_pton(AF_INET, "127.0.0.1", &server.sin_addr);

    if (connect(ipc_sock, reinterpret_cast<const struct sockaddr*>(&server), sizeof(server)) != 0) {
        std::cerr << "{\"error\":\"failed to connect IPC server\"}\n";
#ifdef _WIN32
        closesocket(ipc_sock);
        WSACleanup();
#else
        close(ipc_sock);
#endif
        return 4;
    }

    std::mutex send_mu;
    auto sendLine = [&](const std::string& line) {
        std::lock_guard<std::mutex> lock(send_mu);
        const std::string payload = line + "\n";
        send(ipc_sock, payload.c_str(), static_cast<int>(payload.size()), 0);
    };

    ZtCoreHost host(workdir, sendLine);

    // Send hello handshake with shared secret token.
    std::string node_id;
    std::string core_ver;
    std::string probe_err;
    host.probeIdentity(node_id, core_ver, probe_err);
    sendLine("{\"type\":\"hello\",\"token\":\"" + token + "\",\"nodeIdHex\":\"" + node_id +
             "\",\"coreVersion\":\"" + core_ver + "\"}");

    std::string rx_buffer;
    char chunk[4096];
    while (!g_stop.load()) {
        fd_set rfds;
        FD_ZERO(&rfds);
        FD_SET(ipc_sock, &rfds);
        struct timeval tv;
        tv.tv_sec = 0;
        tv.tv_usec = 200000;
        const int ready = select(static_cast<int>(ipc_sock + 1), &rfds, nullptr, nullptr, &tv);
        if (ready < 0) break;
        if (ready == 0) continue;

        const auto n = recv(ipc_sock, chunk, static_cast<int>(sizeof(chunk)), 0);
        if (n <= 0) {
            // Parent closed IPC channel -> clean zero-residue exit.
            break;
        }
        rx_buffer.append(chunk, static_cast<size_t>(n));

        size_t nl = std::string::npos;
        while ((nl = rx_buffer.find('\n')) != std::string::npos) {
            std::string line = rx_buffer.substr(0, nl);
            rx_buffer.erase(0, nl + 1);
            if (!line.empty() && line.back() == '\r') line.pop_back();
            if (line.empty()) continue;

            const std::string cmd = extractJsonString(line, "cmd");
            std::string err;
            if (cmd == "connect" || cmd == "reconfigure") {
                const auto options = parseConnectOptions(line);
                const auto& id = options.network_id_hex;
                // stoull also accepts partial hex strings. Require the entire ID.
                if (id.size() != 16 || options.network_id == 0 ||
                    id.find_first_not_of("0123456789abcdefABCDEF") != std::string::npos) {
                    host.pushSnapshotNow();
                } else if (cmd == "connect") {
                    host.connect(options, err);
                } else {
                    host.reconfigure(options, err);
                }
            } else if (cmd == "disconnect") {
                host.disconnect();
            } else if (cmd == "orbit") {
                const uint64_t world_id = parseHex64(extractJsonString(line, "worldIdHex"));
                const uint64_t seed = parseHex64(extractJsonString(line, "seedHex"));
                host.orbitMoon(world_id, seed);
                host.pushSnapshotNow();
            } else if (cmd == "deorbit") {
                const uint64_t world_id = parseHex64(extractJsonString(line, "worldIdHex"));
                host.deorbitMoon(world_id);
                host.pushSnapshotNow();
            } else if (cmd == "reloadPlanet") {
                const bool use_custom = extractJsonBool(line, "useCustomPlanet", false);
                host.reloadPlanet(use_custom, err);
                host.pushSnapshotNow();
            } else if (cmd == "refreshPeers" || cmd == "snapshot") {
                host.pushSnapshotNow();
            } else if (cmd == "resetIdentity") {
                host.resetIdentity(err);
            } else if (cmd == "shutdown") {
                g_stop.store(true);
                break;
            }
        }
    }

    host.shutdown();
#ifdef _WIN32
    closesocket(ipc_sock);
    WSACleanup();
#else
    close(ipc_sock);
#endif
    return 0;
}
