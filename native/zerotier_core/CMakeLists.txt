cmake_minimum_required(VERSION 3.18)
project(zerotier_core LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(ZT_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/../../externals/ZeroTierOne")
file(GLOB ZT_NODE_SRC "${ZT_ROOT}/node/*.cpp")

# Apply the exact same post-authorization auto-connect & fast config refresh patches
# as ZeroTierOne-MD3E into the build directory, keeping externals/ZeroTierOne clean.
set(ZT_PATCH_DIR "${CMAKE_CURRENT_BINARY_DIR}/patched")
file(MAKE_DIRECTORY "${ZT_PATCH_DIR}/node" "${ZT_PATCH_DIR}/include")
configure_file("${ZT_ROOT}/version.h" "${ZT_PATCH_DIR}/version.h" COPYONLY)
configure_file("${ZT_ROOT}/include/ZeroTierDebug.h" "${ZT_PATCH_DIR}/include/ZeroTierDebug.h" COPYONLY)

file(READ "${ZT_ROOT}/node/Network.cpp" _zt_network_src)
set(_zt_network_old "\t\tif (_config == nconf) {\n\t\t\treturn 1; // OK config, but duplicate of what we already have\n\t\t}\n\n\t\tZT_VirtualNetworkConfig ctmp;\n\t\tbool oldPortInitialized;\n\t\t{\t// do things that require lock here, but unlock before calling callbacks\n\t\t\tMutex::Lock _l(_lock);\n\n\t\t\t_config = nconf;")
set(_zt_network_new "\t\tZT_VirtualNetworkConfig ctmp;\n\t\tbool oldPortInitialized;\n\t\t{\t// do things that require lock here, but unlock before calling callbacks\n\t\t\tMutex::Lock _l(_lock);\n\t\t\tif ((_config == nconf)&&(_netconfFailure == NETCONF_FAILURE_NONE)) {\n\t\t\t\treturn 1; // OK config, but duplicate of what we already have\n\t\t\t}\n\n\t\t\t_config = nconf;")
string(FIND "${_zt_network_src}" "${_zt_network_old}" _zt_network_pos)
if(_zt_network_pos EQUAL -1)
    message(FATAL_ERROR "Failed to apply Network.cpp post-authorization patch")
endif()
string(REPLACE "${_zt_network_old}" "${_zt_network_new}" _zt_network_src "${_zt_network_src}")

set(_zt_network_rev_old "\tMutex::Lock _l(_lock);\n\tMembership &m = _membership(rev.target());\n\n\tconst Membership::AddCredentialResult result = m.addCredential(RR,tPtr,_config,rev);\n\n\tif ((result == Membership::ADD_ACCEPTED_NEW)&&(rev.fastPropagate())) {\n\t\tAddress *a = (Address *)0;\n\t\tMembership *m = (Membership *)0;\n\t\tHashtable<Address,Membership>::Iterator i(_memberships);\n\t\twhile (i.next(a,m)) {\n\t\t\tif ((*a != sentFrom)&&(*a != rev.signer())) {\n\t\t\t\tPacket outp(*a,RR->identity.address(),Packet::VERB_NETWORK_CREDENTIALS);\n\t\t\t\toutp.append((uint8_t)0x00); // no COM\n\t\t\t\toutp.append((uint16_t)0); // no capabilities\n\t\t\t\toutp.append((uint16_t)0); // no tags\n\t\t\t\toutp.append((uint16_t)1); // one revocation!\n\t\t\t\trev.serialize(outp);\n\t\t\t\toutp.append((uint16_t)0); // no certificates of ownership\n\t\t\t\tRR->sw->send(tPtr,outp,true);\n\t\t\t}\n\t\t}\n\t}\n\n\treturn result;")
set(_zt_network_rev_new "\tMembership::AddCredentialResult result;\n\tbool selfRevoked = false;\n\t{\n\t\tMutex::Lock _l(_lock);\n\t\tMembership &m = _membership(rev.target());\n\n\t\tresult = m.addCredential(RR,tPtr,_config,rev);\n\t\tif ((result == Membership::ADD_ACCEPTED_NEW)&&(rev.target() == RR->identity.address())) {\n\t\t\t_lastConfigUpdate = 0;\n\t\t\tselfRevoked = true;\n\t\t}\n\n\t\tif ((result == Membership::ADD_ACCEPTED_NEW)&&(rev.fastPropagate())) {\n\t\t\tAddress *a = (Address *)0;\n\t\t\tMembership *m = (Membership *)0;\n\t\t\tHashtable<Address,Membership>::Iterator i(_memberships);\n\t\t\twhile (i.next(a,m)) {\n\t\t\t\tif ((*a != sentFrom)&&(*a != rev.signer())) {\n\t\t\t\t\tPacket outp(*a,RR->identity.address(),Packet::VERB_NETWORK_CREDENTIALS);\n\t\t\t\t\toutp.append((uint8_t)0x00); // no COM\n\t\t\t\t\toutp.append((uint16_t)0); // no capabilities\n\t\t\t\t\toutp.append((uint16_t)0); // no tags\n\t\t\t\t\toutp.append((uint16_t)1); // one revocation!\n\t\t\t\t\trev.serialize(outp);\n\t\t\t\t\toutp.append((uint16_t)0); // no certificates of ownership\n\t\t\t\t\tRR->sw->send(tPtr,outp,true);\n\t\t\t\t}\n\t\t\t}\n\t\t}\n\t}\n\tif (selfRevoked) {\n\t\tthis->requestConfiguration(tPtr);\n\t}\n\n\treturn result;")
string(FIND "${_zt_network_src}" "${_zt_network_rev_old}" _zt_network_rev_pos)
if(_zt_network_rev_pos EQUAL -1)
    message(FATAL_ERROR "Failed to apply Network.cpp self-revocation patch")
endif()
string(REPLACE "${_zt_network_rev_old}" "${_zt_network_rev_new}" _zt_network_src "${_zt_network_src}")
file(WRITE "${ZT_PATCH_DIR}/node/Network.cpp" "${_zt_network_src}")

file(READ "${ZT_ROOT}/node/Node.cpp" _zt_node_src)
set(_zt_node_old1 "\tunsigned long timeUntilNextPingCheck = _lowBandwidthMode ? (ZT_PING_CHECK_INTERVAL * 5) : ZT_PING_CHECK_INTERVAL;")
set(_zt_node_new1 "\tbool anyNetworkAwaitingConfig = false;\n\t{\n\t\tMutex::Lock l(_networks_m);\n\t\tHashtable< uint64_t,SharedPtr<Network> >::Iterator i(_networks);\n\t\tuint64_t *nwid = (uint64_t *)0;\n\t\tSharedPtr<Network> *network = (SharedPtr<Network> *)0;\n\t\twhile (i.next(nwid,network)) {\n\t\t\tif ((*network)->status() == ZT_NETWORK_STATUS_REQUESTING_CONFIGURATION) {\n\t\t\t\tanyNetworkAwaitingConfig = true;\n\t\t\t\tbreak;\n\t\t\t}\n\t\t}\n\t}\n\tunsigned long timeUntilNextPingCheck = _lowBandwidthMode ? (ZT_PING_CHECK_INTERVAL * 5) : (anyNetworkAwaitingConfig ? 1000UL : ZT_PING_CHECK_INTERVAL);")
string(FIND "${_zt_node_src}" "${_zt_node_old1}" _zt_node_pos1)
if(_zt_node_pos1 EQUAL -1)
    message(FATAL_ERROR "Failed to apply Node.cpp ping interval patch")
endif()
string(REPLACE "${_zt_node_old1}" "${_zt_node_new1}" _zt_node_src "${_zt_node_src}")

set(_zt_node_old2 "\t\t\t\t\tnetworkConfigNeeded.push_back( std::pair< SharedPtr<Network>,bool >(*network,(((now - (*network)->lastConfigUpdate()) >= ZT_NETWORK_AUTOCONF_DELAY * timerScale)||(!(*network)->hasConfig()))) );")
set(_zt_node_new2 "\t\t\t\t\tconst int64_t refreshDelayMs = 10000LL * timerScale;\n\t\t\t\t\tconst bool needsConfigNow = ((now - (*network)->lastConfigUpdate()) >= refreshDelayMs) || (!(*network)->hasConfig()) || ((*network)->status() != ZT_NETWORK_STATUS_OK) || ((*network)->config().staticIpCount == 0);\n\t\t\t\t\tnetworkConfigNeeded.push_back( std::pair< SharedPtr<Network>,bool >(*network,needsConfigNow) );")
string(FIND "${_zt_node_src}" "${_zt_node_old2}" _zt_node_pos2)
if(_zt_node_pos2 EQUAL -1)
    message(FATAL_ERROR "Failed to apply Node.cpp autoconf refresh patch")
endif()
string(REPLACE "${_zt_node_old2}" "${_zt_node_new2}" _zt_node_src "${_zt_node_src}")

set(_zt_node_old3 "ZT_ResultCode Node::join(uint64_t nwid,void *uptr,void *tptr)\n{\n\tMutex::Lock _l(_networks_m);\n\tSharedPtr<Network> &nw = _networks[nwid];\n\tif (!nw) {\n\t\tnw = SharedPtr<Network>(new Network(RR,tptr,nwid,uptr,(const NetworkConfig *)0));\n\t}\n\treturn ZT_RESULT_OK;\n}")
set(_zt_node_new3 "ZT_ResultCode Node::join(uint64_t nwid,void *uptr,void *tptr)\n{\n\tSharedPtr<Network> existing;\n\t{\n\t\tMutex::Lock _l(_networks_m);\n\t\tSharedPtr<Network> &nw = _networks[nwid];\n\t\tif (!nw) {\n\t\t\tnw = SharedPtr<Network>(new Network(RR,tptr,nwid,uptr,(const NetworkConfig *)0));\n\t\t\t_lastPingCheck = 0;\n\t\t} else {\n\t\t\texisting = nw;\n\t\t}\n\t}\n\tif (existing) {\n\t\texisting->requestConfiguration(tptr);\n\t}\n\treturn ZT_RESULT_OK;\n}")
string(FIND "${_zt_node_src}" "${_zt_node_old3}" _zt_node_pos3)
if(_zt_node_pos3 EQUAL -1)
    message(FATAL_ERROR "Failed to apply Node.cpp immediate join request patch")
endif()
string(REPLACE "${_zt_node_old3}" "${_zt_node_new3}" _zt_node_src "${_zt_node_src}")
# Keep the SDK timer calculation by value. In optimized Windows builds the
# nested min/max expression can dereference an invalid temporary on first join.
set(_deadline_old [=[*nextBackgroundTaskDeadline = now + (int64_t)std::max(std::min(bondCheckInterval,std::min(timeUntilNextPingCheck,RR->sw->doTimerTasks(tptr,now))),(unsigned long)ZT_CORE_TIMER_TASK_GRANULARITY);]=])
set(_deadline_new [=[unsigned long delay = RR->sw->doTimerTasks(tptr,now);
        if (timeUntilNextPingCheck < delay) delay = timeUntilNextPingCheck;
        if (bondCheckInterval < delay) delay = bondCheckInterval;
        if (delay < ZT_CORE_TIMER_TASK_GRANULARITY) delay = ZT_CORE_TIMER_TASK_GRANULARITY;
        *nextBackgroundTaskDeadline = now + static_cast<int64_t>(delay);]=])
string(FIND "${_zt_node_src}" "${_deadline_old}" _deadline_pos)
if(_deadline_pos EQUAL -1)
    message(FATAL_ERROR "ZeroTier background timer expression changed")
endif()
string(REPLACE "${_deadline_old}" "${_deadline_new}" _zt_node_src "${_zt_node_src}")

file(WRITE "${ZT_PATCH_DIR}/node/Node.cpp" "${_zt_node_src}")

list(REMOVE_ITEM ZT_NODE_SRC "${ZT_ROOT}/node/Network.cpp" "${ZT_ROOT}/node/Node.cpp")
list(APPEND ZT_NODE_SRC "${ZT_PATCH_DIR}/node/Network.cpp" "${ZT_PATCH_DIR}/node/Node.cpp")

add_executable(zerotier-core
    ${ZT_NODE_SRC}
    "${ZT_ROOT}/osdep/OSUtils.cpp"
    src/tun_backend.cpp
    src/tuntap_bridge.cpp
    src/zt_core_host.cpp
    src/main.cpp
)

target_include_directories(zerotier-core PRIVATE
    "${ZT_ROOT}/include"
    "${ZT_ROOT}/node"
    "${ZT_ROOT}/ext"
    "${ZT_ROOT}/ext/prometheus-cpp-lite-1.0/core/include"
    "${ZT_ROOT}/ext/prometheus-cpp-lite-1.0/simpleapi/include"
    "${CMAKE_CURRENT_SOURCE_DIR}/src"
)

target_compile_definitions(zerotier-core PRIVATE
    ZT_USE_MINIUPNPC=0
    ZT_USE_NATPMP=0
)

if(WIN32)
    # ZeroTierOne's OSUtils.cpp expects ANSI Win32 APIs (not inherited Flutter -DUNICODE).
    remove_definitions(-DUNICODE -D_UNICODE)
    target_include_directories(zerotier-core PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/third_party/wintun/wintun/include"
    )
    target_compile_definitions(zerotier-core PRIVATE
        WIN32_LEAN_AND_MEAN
        NOMINMAX
        ZT_EXPORT=1
        ZT_SDK=1
        _CRT_SECURE_NO_WARNINGS
        _WINSOCK_DEPRECATED_NO_WARNINGS
        _WIN32_WINNT=0x0A00
    )
    if(MSVC)
        target_compile_options(zerotier-core PRIVATE /W1 /EHsc /bigobj /utf-8)
    endif()
    target_link_libraries(zerotier-core PRIVATE
        ws2_32
        iphlpapi
        advapi32
        ole32
        shlwapi
    )
else()
    target_link_libraries(zerotier-core PRIVATE pthread)
endif()

if(APPLE)
    target_compile_options(zerotier-core PRIVATE -fblocks)
    target_link_libraries(zerotier-core PRIVATE "-framework SystemConfiguration" "-framework CoreFoundation")
endif()
