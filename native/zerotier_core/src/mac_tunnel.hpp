#pragma once
#include <xpc/xpc.h>
#include <cstdint>

constexpr char kTunnelService[] = "com.zerotier.one.zerotierOneFlutter.tunnel.v2";
// Only structured prefixes, numeric settings and an optional DNS search domain.
struct TunnelPrefix {
    uint8_t family;
    uint8_t bits;
    uint8_t ip[16];
};
static_assert(sizeof(TunnelPrefix) == 18);
