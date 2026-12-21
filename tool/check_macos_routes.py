"""Exercise macOS route planning without creating a tunnel or changing routes."""
from pathlib import Path
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1]
daemon = (root / 'macos/Daemon/tunnel.cpp').read_text()
# Use the production request parser, substituting only the OS operations.
parser = daemon[daemon.index('    const auto mtu'):daemon.index('    error = "Cannot publish')]
program = r'''
#include "mac_tunnel.hpp"
#include <arpa/inet.h>
#include <cassert>
#include <cstring>
#include <string>
#include <vector>
using namespace std;
vector<string> routesAdded;
bool run(vector<string> args) {
    if (args.front() == "/sbin/route") {
        assert(args[2] == "add" && args.back() == "utunTest");
        routesAdded.push_back(args[5]);
    }
    return true;
}
bool apply(xpc_object_t request) {
    string error;
    string name = "utunTest";
''' + parser + r'''
    return true;
}
int main() {
    auto request = xpc_dictionary_create(nullptr, nullptr, 0);
    xpc_dictionary_set_uint64(request, "mtu", 2800);
    TunnelPrefix ips[] = {{4,24,{10,1,1,1}}, {6,64,{0xfd,1}}};
    xpc_dictionary_set_data(request, "addresses", ips, sizeof(ips));
    TunnelPrefix defaults[] = {{4,0,{}}, {6,0,{}}};
    xpc_dictionary_set_data(request, "routes", defaults, sizeof(defaults));
    assert(!apply(request) && routesAdded.empty());
    xpc_dictionary_set_bool(request, "allowDefault", true);
    assert(apply(request));
    assert((routesAdded == vector<string>{"0.0.0.0/1","128.0.0.0/1","::/1","8000::/1"}));
    routesAdded.clear();
    TunnelPrefix local{4,24,{10,1,1,0}};
    xpc_dictionary_set_data(request, "routes", &local, sizeof(local));
    assert(apply(request) && routesAdded == vector<string>{"10.1.1.0/24"});
    xpc_release(request);
}
'''
with tempfile.TemporaryDirectory() as directory:
    path = Path(directory) / 'routes.cpp'
    path.write_text(program)
    exe = path.with_suffix('')
    subprocess.run(['clang++', '-std=c++17', '-I', root / 'native/zerotier_core/src',
                    path, '-o', exe], check=True)
    subprocess.run([exe], check=True)
print('macOS route planning passed')

# Exercise the host's production transport policy with a recording socket stub.
host = (root / 'native/zerotier_core/src/zt_core_host.cpp').read_text()
policy = host[host.index('    bool scope4 ='):host.index('    if (!transportReady)')]
program = r'''
#include "tun_backend.hpp"
#include <cassert>
#include <mutex>
bool scoped[2], available[2] = {true, true};
bool bindTransport(int, bool v6, bool enable) {
    scoped[v6] = enable;
    return !enable || available[v6];
}
bool ready;
void apply(const TunConfig& tun_cfg) {
    std::mutex mu_;
    int sock_v4_ = 4, sock_v6_ = 6;
    bool node_ = true, node = true, has_active_network_ = true;
''' + policy + r'''
    ready = transportReady;
}
int main() {
    TunConfig c;
    TunRoute subnet{};
    subnet.prefix_len = 24;
    subnet.has_via = true;
    c.routes.push_back(subnet);
    apply(c);
    assert(ready && scoped[0] && !scoped[1]);
    c.routes.clear();
    c.addresses.emplace_back();
    apply(c);
    assert(ready && scoped[0] && !scoped[1]);
    c.addresses.clear();
    apply(c);
    assert(ready && !scoped[0] && !scoped[1]);
    subnet.is_ipv6 = true;
    subnet.prefix_len = 64;
    c.routes.push_back(subnet);
    available[1] = false;
    apply(c);
    assert(ready && !scoped[0] && scoped[1]);
    c.routes.front().prefix_len = 0;
    apply(c);
    assert(!ready);
    available[1] = true;
    apply(c);
    assert(ready && scoped[1]);
}
'''
with tempfile.TemporaryDirectory() as directory:
    path = Path(directory) / 'transport.cpp'
    path.write_text(program)
    exe = path.with_suffix('')
    subprocess.run(['clang++', '-std=c++17', '-I', root / 'native/zerotier_core/src',
                    path, '-o', exe], check=True)
    subprocess.run([exe], check=True)
print('macOS transport scoping passed')
