#import <Foundation/Foundation.h>
#import <SystemConfiguration/SystemConfiguration.h>
#include <arpa/inet.h>
#include "mac_tunnel.hpp"

// Private session keys disappear even if launchd kills the helper. Never edit
// Setup:/Network, the active physical service, or /etc/resolv.conf.
extern "C" bool publishResolver(xpc_object_t request, const char *name, SCDynamicStoreRef *session) {
    @autoreleasepool {
        size_t len = 0;
        auto data = static_cast<const uint8_t *>(xpc_dictionary_get_data(request, "dns", &len));
        auto domain = xpc_dictionary_get_string(request, "domain");
        if (!len && !domain) return true;
        if (len > 16 * sizeof(TunnelPrefix) || len % sizeof(TunnelPrefix)) return false;
        NSMutableArray *servers = [NSMutableArray array];
        for (size_t i = 0; i < len; i += sizeof(TunnelPrefix)) {
            TunnelPrefix p;
            memcpy(&p, data + i, sizeof(p));
            if (p.family != 4 && p.family != 6) return false;
            char address[INET6_ADDRSTRLEN];
            if (!inet_ntop(p.family == 4 ? AF_INET : AF_INET6, p.ip, address, sizeof(address))) return false;
            [servers addObject:@(address)];
        }
        NSMutableDictionary *dns = [NSMutableDictionary dictionary];
        if (servers.count) {
            dns[@"ServerAddresses"] = servers;
            dns[@"SupplementalMatchDomains"] = @[@""];
            dns[@"SupplementalMatchOrders"] = @[@1];
            dns[@"SearchOrder"] = @1;
        }
        if (domain && *domain && strlen(domain) <= 253 &&
            strspn(domain, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.-_") == strlen(domain)) {
            dns[@"SearchDomains"] = @[@(domain)];
        }
        if (!dns.count) return true;
        NSString *key = [NSString stringWithFormat:@"State:/Network/Service/%s-%s/DNS", kTunnelService, name];
        *session = SCDynamicStoreCreate(nullptr, CFSTR("ZeroTier tunnel DNS"), nullptr, nullptr);
        return *session && SCDynamicStoreAddTemporaryValue(*session, (__bridge CFStringRef)key,
                                                          (__bridge CFDictionaryRef)dns);
    }
}
