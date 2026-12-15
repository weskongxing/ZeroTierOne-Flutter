package com.zerotier.one.flutter.data

import android.content.Context
import android.util.Log
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import org.json.JSONObject
import java.io.File

/**
 * Reads the shared `zt_flutter_state.json` persisted by Flutter's `ZeroTierStore`
 * in `context.filesDir` (`getApplicationSupportDirectory()` on Android), so both
 * `ZeroTierVpnService` and `ZeroTierTileService` operate seamlessly even when no
 * Flutter engine is attached.
 */
class ZeroTierStore(private val context: Context) {

    companion object {
        private const val TAG = "ZeroTierStore"
        private const val STATE_FILE_NAME = "zt_flutter_state.json"
        const val CUSTOM_PLANET_FILE_NAME = "planet.custom"
        const val MAX_TILE_SLOTS = 8
    }

    private val stateFile: File get() = File(context.filesDir, STATE_FILE_NAME)
    private val _state = MutableStateFlow(loadFromDisk())
    val state: StateFlow<PersistedState> = _state.asStateFlow()

    val currentState: PersistedState
        get() {
            val fresh = loadFromDisk()
            _state.value = fresh
            return fresh
        }

    fun reload(): PersistedState = currentState

    private fun loadFromDisk(): PersistedState {
        val file = stateFile
        if (!file.exists()) return PersistedState()
        return runCatching {
            val root = JSONObject(file.readText(Charsets.UTF_8))
            val networksArr = root.optJSONArray("networks")
            val networks = buildList {
                if (networksArr != null) {
                    for (i in 0 until networksArr.length()) {
                        val obj = networksArr.optJSONObject(i) ?: continue
                        val hex = obj.optString("networkIdHex", "").lowercase()
                        val id = ZeroTierValidators.parseNetworkId(hex) ?: continue
                        add(
                            NetworkRecord(
                                networkId = id,
                                networkIdHex = hex,
                                name = obj.optString("name", ""),
                                routeViaZeroTier = obj.optBoolean("routeViaZeroTier", false),
                                dnsMode = DnsMode.fromWire(obj.optString("dnsMode", "NO_DNS")),
                                customDnsV4Primary = obj.optString("customDnsV4Primary", ""),
                                customDnsV4Secondary = obj.optString("customDnsV4Secondary", ""),
                                customDnsV6Primary = obj.optString("customDnsV6Primary", ""),
                                customDnsV6Secondary = obj.optString("customDnsV6Secondary", ""),
                                lastConnectedAt = obj.optLong("lastConnectedAt", 0L),
                            ),
                        )
                    }
                }
            }

            val moonsArr = root.optJSONArray("moons")
            val moons = buildList {
                if (moonsArr != null) {
                    for (i in 0 until moonsArr.length()) {
                        val obj = moonsArr.optJSONObject(i) ?: continue
                        val worldHex = obj.optString("worldIdHex", "").lowercase()
                        val seedHex = obj.optString("seedHex", worldHex).lowercase()
                        val worldId = ZeroTierValidators.parseNodeOrMoonId(worldHex) ?: continue
                        val seedId = ZeroTierValidators.parseNodeOrMoonId(seedHex) ?: worldId
                        add(
                            MoonOrbitRecord(
                                worldId = worldId,
                                worldIdHex = worldHex,
                                seed = seedId,
                                seedHex = seedHex,
                                label = obj.optString("label", ""),
                                fromFile = obj.optBoolean("fromFile", false),
                            ),
                        )
                    }
                }
            }

            val tilesArr = root.optJSONArray("tileSlots")
            val tileSlots = buildList {
                if (tilesArr != null) {
                    for (i in 0 until tilesArr.length()) {
                        val obj = tilesArr.optJSONObject(i) ?: continue
                        val hex = obj.optString("networkIdHex", "").lowercase()
                        val id = ZeroTierValidators.parseNetworkId(hex) ?: continue
                        val slot = obj.optInt("slotIndex", 0)
                        if (slot in 1..MAX_TILE_SLOTS) {
                            add(
                                QuickTileSlot(
                                    slotIndex = slot,
                                    networkId = id,
                                    networkIdHex = hex,
                                    customLabel = obj.optString("customLabel", ""),
                                ),
                            )
                        }
                    }
                }
            }

            val sObj = root.optJSONObject("settings")
            val androidObj = sObj?.optJSONObject("android")
            val settings = AppSettings(
                hideFromRecents = androidObj?.optBoolean("hideFromRecents", false) ?: false,
                useCellularData = androidObj?.optBoolean("useCellularData", false) ?: false,
                disableIpv6 = sObj?.optBoolean("disableIpv6", false) ?: false,
                disableConnectivityCheck = sObj?.optBoolean("disableConnectivityCheck", false) ?: false,
                useCustomPlanet = sObj?.optBoolean("useCustomPlanet", false) ?: false,
                customPlanetSource = sObj?.optString("customPlanetSource", "") ?: "",
                nodeIdHex = sObj?.optString("nodeIdHex", "")?.lowercase() ?: "",
            )

            PersistedState(
                networks = networks,
                moons = moons,
                tileSlots = tileSlots,
                settings = settings,
            )
        }.onFailure {
            Log.w(TAG, "Failed to parse shared zt_flutter_state.json", it)
        }.getOrDefault(PersistedState())
    }

    fun findNetwork(networkId: Long): NetworkRecord? =
        currentState.networks.firstOrNull { it.networkId == networkId }

    fun getTileSlot(slotIndex: Int): QuickTileSlot? =
        currentState.tileSlots.firstOrNull { it.slotIndex == slotIndex }

    fun hasCustomPlanetFile(): Boolean {
        val f = File(context.filesDir, CUSTOM_PLANET_FILE_NAME)
        return f.exists() && f.length() >= 64
    }

    // Best-effort no-op / state-flow notify hooks called by ZeroTierVpnService;
    // Flutter's RuntimeSnapshotNotifier persists authoritative updates atomically.
    fun updateNetworkName(networkId: Long, name: String) = Unit
    fun markNetworkConnected(networkId: Long) = Unit
    fun updateSettings(transform: (AppSettings) -> AppSettings) {
        val cur = _state.value
        _state.value = cur.copy(settings = transform(cur.settings))
    }
}
