#import <Foundation/Foundation.h>
#import <SystemConfiguration/SystemConfiguration.h>
#include "mac_tunnel.hpp"
static NSDictionary* published;
static Boolean capture(SCDynamicStoreRef, CFStringRef key, CFPropertyListRef value) {
    assert([(__bridge NSString*)key hasSuffix:@"utunTest/DNS"]);
    published = [(__bridge NSDictionary*)value copy];
    return true;
}
#define SCDynamicStoreAddTemporaryValue capture
#include "resolver.mm"
int main() {
    SCDynamicStoreRef session = nullptr;
    auto request = xpc_dictionary_create(nullptr, nullptr, 0);
    assert(publishResolver(request,"utunTest",&session) && !session);
    xpc_dictionary_set_string(request,"domain","mc00.zt");
    assert(publishResolver(request,"utunTest",&session));
    assert([published[@"SearchDomains"][0] isEqual:@"mc00.zt"]);
    CFRelease(session);
    TunnelPrefix ips[] = {{4,32,{10,0,2,3}}, {6,128,{0x20,1,0x0d,0xb8,0,0,0,0,0,0,0,0,0,0,0,1}}};
    xpc_dictionary_set_data(request,"dns",ips,sizeof(ips));
    assert(publishResolver(request,"utunTest",&session));
    assert([published[@"ServerAddresses"][0] isEqual:@"10.0.2.3"]);
    assert([published[@"ServerAddresses"][1] isEqual:@"2001:db8::1"]);
    CFRelease(session);
    xpc_dictionary_set_data(request,"dns",ips,sizeof(ips)-1);
    assert(!publishResolver(request,"utunTest",&session));
    puts("Resolver payload tests passed");
}
