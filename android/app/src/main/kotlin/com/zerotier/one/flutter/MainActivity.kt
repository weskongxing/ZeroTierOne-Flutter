package com.zerotier.one.flutter

import android.app.Activity
import android.content.Intent
import android.net.VpnService
import com.zerotier.one.flutter.system.ConnectionNotifications
import android.os.Handler
import android.os.Looper
import com.zerotier.one.flutter.data.ZeroTierValidators
import com.zerotier.one.flutter.system.BackgroundKeepAliveHelper
import com.zerotier.one.flutter.system.RecentsCardController
import com.zerotier.one.flutter.tiles.TileSlotManager
import com.zerotier.one.flutter.vpn.VpnStateHolder
import com.zerotier.one.flutter.vpn.ZeroTierVpnService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

class MainActivity : FlutterActivity() {

    companion object {
        private const val ACCENT_CHANNEL = "com.zerotier.one.flutter/accent"
        private const val CONTROL_CHANNEL = "com.zerotier.one.flutter/control"
        private const val RUNTIME_CHANNEL = "com.zerotier.one.flutter/runtime"
        private const val REQ_VPN_PERMISSION = 19001
        private const val REQ_NOTIFICATIONS = 19002
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    private var snapshotJob: Job? = null
    private var pendingVpnNetworkId: Long? = null

    private val ztApp: ZeroTierApp
        get() = application as ZeroTierApp

    override fun onConfigurationChanged(newConfig: android.content.res.Configuration) {
        super.onConfigurationChanged(newConfig)
        flutterEngine?.let {
            MethodChannel(it.dartExecutor.binaryMessenger, ACCENT_CHANNEL)
                .invokeMethod("changed", null)
        }
    }

    override fun onResume() {
        super.onResume()
        val state = ztApp.ztStore.reload()
        RecentsCardController.apply(this, state.settings.hideFromRecents)
        TileSlotManager.syncAllSlotComponents(this, state.tileSlots)
    }

    override fun onDestroy() {
        snapshotJob?.cancel()
        scope.cancel()
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ACCENT_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method != "getAccent") {
                    result.notImplemented()
                } else if (android.os.Build.VERSION.SDK_INT >= 31) {
                    result.success(getColor(android.R.color.system_accent1_600))
                } else {
                    val value = android.util.TypedValue()
                    val resolved = theme.resolveAttribute(android.R.attr.colorAccent, value, true)
                    result.success(when {
                        !resolved -> null
                        value.resourceId != 0 -> getColor(value.resourceId)
                        else -> value.data
                    })
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, RUNTIME_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    snapshotJob?.cancel()
                    if (events == null) return
                    snapshotJob = scope.launch {
                        VpnStateHolder.snapshot.collect { snap ->
                            val wire = snap.toWireMap()
                            mainHandler.post {
                                runCatching { events.success(wire) }
                            }
                        }
                    }
                }

                override fun onCancel(arguments: Any?) {
                    snapshotJob?.cancel()
                    snapshotJob = null
                }
            })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CONTROL_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getSnapshot" -> {
                        result.success(VpnStateHolder.current.toWireMap())
                    }
                    "probeIdentity" -> {
                        ztApp.probeNativeCoreIdentity()
                        result.success(null)
                    }
                    "connectNetwork" -> {
                        val hex = call.argument<String>("networkIdHex").orEmpty()
                        val nwid = ZeroTierValidators.parseNetworkId(hex)
                        if (nwid == null) {
                            result.error("INVALID_ID", "Invalid Network ID", null)
                            return@setMethodCallHandler
                        }
                        ztApp.ztStore.reload()
                        if (pendingVpnNetworkId == null) {
                            pendingVpnNetworkId = nwid
                            if (ConnectionNotifications.shouldAsk(this)) {
                                requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), REQ_NOTIFICATIONS)
                            } else {
                                continueConnect()
                            }
                        }
                        result.success(true)
                    }
                    "disconnect" -> {
                        ZeroTierVpnService.disconnect(applicationContext)
                        result.success(null)
                    }
                    "reconfigureNetwork" -> {
                        val hex = call.argument<String>("networkIdHex").orEmpty()
                        val nwid = ZeroTierValidators.parseNetworkId(hex)
                        if (nwid != null) {
                            ztApp.ztStore.reload()
                            ZeroTierVpnService.reconfigure(applicationContext, nwid)
                        }
                        result.success(null)
                    }
                    "orbitMoon" -> {
                        val worldHex = call.argument<String>("worldIdHex").orEmpty()
                        val seedHex = call.argument<String>("seedHex").orEmpty()
                        val worldId = ZeroTierValidators.parseNodeOrMoonId(worldHex)
                        val seedId = ZeroTierValidators.parseNodeOrMoonId(seedHex) ?: worldId
                        if (worldId != null && seedId != null) {
                            ZeroTierVpnService.orbitMoon(applicationContext, worldId, seedId)
                        }
                        result.success(null)
                    }
                    "deorbitMoon" -> {
                        val worldHex = call.argument<String>("worldIdHex").orEmpty()
                        val worldId = ZeroTierValidators.parseNodeOrMoonId(worldHex)
                        if (worldId != null) {
                            ZeroTierVpnService.deorbitMoon(applicationContext, worldId)
                        }
                        result.success(null)
                    }
                    "reloadPlanet" -> {
                        ztApp.ztStore.reload()
                        ZeroTierVpnService.reloadPlanet(applicationContext)
                        result.success(null)
                    }
                    "refreshPeers" -> {
                        ZeroTierVpnService.refreshPeers(applicationContext)
                        result.success(null)
                    }
                    "resetIdentity" -> {
                        ZeroTierVpnService.disconnect(applicationContext)
                        VpnStateHolder.update {
                            it.copy(nodeIdHex = "", nodeOnline = false, peers = emptyList())
                        }
                        ztApp.probeNativeCoreIdentity()
                        result.success(null)
                    }
                    "setHideFromRecents" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        RecentsCardController.apply(this, enabled)
                        result.success(null)
                    }
                    "isIgnoringBatteryOptimizations" -> {
                        result.success(BackgroundKeepAliveHelper.isIgnoringBatteryOptimizations(this))
                    }
                    "openKeepAliveSettings" -> {
                        BackgroundKeepAliveHelper.openAppKeepAliveSettings(this)
                        result.success(null)
                    }
                    "bindAndRequestAddTile" -> {
                        val slotIndex = call.argument<Int>("slotIndex") ?: 1
                        val label = call.argument<String>("label").orEmpty()
                        val requestSystemAdd = call.argument<Boolean>("requestSystemAdd") ?: false
                        ztApp.ztStore.reload()
                        if (requestSystemAdd) {
                            TileSlotManager.requestAddTileToQuickSettings(this, slotIndex, label) { msg ->
                                mainHandler.post { result.success(msg) }
                            }
                        } else {
                            TileSlotManager.setSlotEnabled(applicationContext, slotIndex, true)
                            TileSlotManager.requestRefreshAll(applicationContext)
                            result.success(getString(R.string.zt_tile_slot_activated, slotIndex))
                        }
                    }
                    "setTileSlotEnabled" -> {
                        val slotIndex = call.argument<Int>("slotIndex") ?: 1
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        TileSlotManager.setSlotEnabled(applicationContext, slotIndex, enabled)
                        result.success(null)
                    }
                    "refreshAllTiles" -> {
                        ztApp.ztStore.reload()
                        TileSlotManager.requestRefreshAll(applicationContext)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Suppress("DEPRECATION")
    private fun continueConnect() {
        val target = pendingVpnNetworkId ?: return
        val prepare = VpnService.prepare(this)
        if (prepare != null) {
            startActivityForResult(prepare, REQ_VPN_PERMISSION)
        } else {
            pendingVpnNetworkId = null
            ZeroTierVpnService.startConnect(applicationContext, target)
        }
    }

    override fun onSaveInstanceState(outState: android.os.Bundle) {
        pendingVpnNetworkId?.let { outState.putLong("pendingVpnNetwork", it) }
        super.onSaveInstanceState(outState)
    }

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        pendingVpnNetworkId = savedInstanceState?.getLong("pendingVpnNetwork")?.takeIf { it != 0L }
        super.onCreate(savedInstanceState)
    }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, results: IntArray) {
        super.onRequestPermissionsResult(code, permissions, results)
        if (code == REQ_NOTIFICATIONS) {
            ConnectionNotifications.markAsked(this)
            // Notification consent is independent from VPN consent.
            continueConnect()
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQ_VPN_PERMISSION) {
            val targetId = pendingVpnNetworkId
            pendingVpnNetworkId = null
            if (resultCode == Activity.RESULT_OK && targetId != null) {
                ZeroTierVpnService.startConnect(applicationContext, targetId)
            } else {
                VpnStateHolder.update {
                    it.copy(
                        connectionState = com.zerotier.one.flutter.data.VpnConnectionState.ERROR,
                        lastError = getString(R.string.zt_msg_vpn_denied),
                    )
                }
            }
        }
    }
}
