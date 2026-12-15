package com.zerotier.one.flutter.data

enum class DnsMode {
    NO_DNS,
    NETWORK_DNS,
    CUSTOM_DNS;

    companion object {
        fun fromWire(value: String?): DnsMode = when (value) {
            "NETWORK_DNS" -> NETWORK_DNS
            "CUSTOM_DNS" -> CUSTOM_DNS
            else -> NO_DNS
        }
    }
}

data class NetworkRecord(
    val networkId: Long,
    val networkIdHex: String,
    val name: String = "",
    val routeViaZeroTier: Boolean = false,
    val dnsMode: DnsMode = DnsMode.NO_DNS,
    val customDnsV4Primary: String = "",
    val customDnsV4Secondary: String = "",
    val customDnsV6Primary: String = "",
    val customDnsV6Secondary: String = "",
    val lastConnectedAt: Long = 0L,
) {
    val displayName: String
        get() = name.ifBlank { networkIdHex }

    fun customDnsServers(): List<String> = listOf(
        customDnsV4Primary,
        customDnsV4Secondary,
        customDnsV6Primary,
        customDnsV6Secondary,
    ).map { it.trim() }.filter { it.isNotEmpty() }
}

data class MoonOrbitRecord(
    val worldId: Long,
    val worldIdHex: String,
    val seed: Long,
    val seedHex: String,
    val label: String = "",
    val fromFile: Boolean = false,
)

data class QuickTileSlot(
    val slotIndex: Int,
    val networkId: Long,
    val networkIdHex: String,
    val customLabel: String = "",
)

data class AppSettings(
    val hideFromRecents: Boolean = false,
    val useCellularData: Boolean = false,
    val disableIpv6: Boolean = false,
    val disableConnectivityCheck: Boolean = false,
    val useCustomPlanet: Boolean = false,
    val customPlanetSource: String = "",
    val nodeIdHex: String = "",
)

data class PersistedState(
    val networks: List<NetworkRecord> = emptyList(),
    val moons: List<MoonOrbitRecord> = emptyList(),
    val tileSlots: List<QuickTileSlot> = emptyList(),
    val settings: AppSettings = AppSettings(),
)

enum class VpnConnectionState {
    DISCONNECTED,
    CONNECTING,
    CONNECTED,
    ERROR,
}

enum class LiveNetworkStatus {
    REQUESTING_CONFIGURATION,
    OK,
    ACCESS_DENIED,
    NOT_FOUND,
    PORT_ERROR,
    CLIENT_TOO_OLD,
    AUTHENTICATION_REQUIRED,
    UNKNOWN,
}

enum class LivePeerRole {
    LEAF,
    MOON,
    PLANET,
}

data class LiveNetworkDetail(
    val networkId: Long,
    val networkIdHex: String,
    val name: String,
    val status: LiveNetworkStatus,
    val type: String,
    val macAddress: String,
    val mtu: Int,
    val broadcastEnabled: Boolean,
    val bridgeEnabled: Boolean,
    val assignedAddresses: List<String>,
    val managedRoutes: List<String>,
    val dnsDomain: String,
    val dnsServers: List<String>,
) {
    fun toWireMap(): Map<String, Any?> = mapOf(
        "networkIdHex" to networkIdHex,
        "name" to name,
        "status" to status.name,
        "type" to type,
        "macAddress" to macAddress,
        "mtu" to mtu,
        "broadcastEnabled" to broadcastEnabled,
        "bridgeEnabled" to bridgeEnabled,
        "assignedAddresses" to assignedAddresses,
        "managedRoutes" to managedRoutes,
        "dnsDomain" to dnsDomain,
        "dnsServers" to dnsServers,
    )
}

data class LivePeerInfo(
    val addressHex: String,
    val role: LivePeerRole,
    val latencyMs: Int,
    val version: String,
    val activePath: String,
    val isDirect: Boolean,
    val pathCount: Int,
) {
    fun toWireMap(): Map<String, Any?> = mapOf(
        "addressHex" to addressHex,
        "role" to role.name,
        "latencyMs" to latencyMs,
        "version" to version,
        "activePath" to activePath,
        "isDirect" to isDirect,
        "pathCount" to pathCount,
    )
}

data class ZeroTierRuntimeSnapshot(
    val connectionState: VpnConnectionState = VpnConnectionState.DISCONNECTED,
    val activeNetworkId: Long? = null,
    val nodeIdHex: String = "",
    val nodeOnline: Boolean = false,
    val coreVersion: String = "1.12.2",
    val liveNetworkDetail: LiveNetworkDetail? = null,
    val peers: List<LivePeerInfo> = emptyList(),
    val lastError: String? = null,
    val connectedSinceMs: Long? = null,
) {
    fun toWireMap(): Map<String, Any?> = mapOf(
        "connectionState" to connectionState.name,
        "activeNetworkIdHex" to activeNetworkId?.let { ZeroTierValidators.formatNetworkId(it) },
        "nodeIdHex" to nodeIdHex,
        "nodeOnline" to nodeOnline,
        "coreVersion" to coreVersion,
        "liveNetworkDetail" to liveNetworkDetail?.toWireMap(),
        "peers" to peers.map { it.toWireMap() },
        "lastError" to lastError,
        "connectedSinceMs" to connectedSinceMs,
    )
}
