package com.zerotier.one.flutter

import android.app.Activity
import android.app.Application
import android.os.Bundle
import android.util.Log
import com.zerotier.one.flutter.data.ZeroTierStore
import com.zerotier.one.flutter.data.ZeroTierValidators
import com.zerotier.one.flutter.tiles.TileSlotManager
import com.zerotier.one.flutter.tiles.VpnPermissionRelayActivity
import com.zerotier.one.flutter.vpn.VpnStateHolder
import com.zerotier.one.flutter.vpn.ZeroTierDataStore
import com.zerotier.sdk.Event
import com.zerotier.sdk.EventListener
import com.zerotier.sdk.Node
import com.zerotier.sdk.PacketSender
import com.zerotier.sdk.VirtualNetworkConfigListener
import com.zerotier.sdk.VirtualNetworkFrameListener
import java.util.concurrent.Executors

class ZeroTierApp : Application() {
    val ztStore by lazy { ZeroTierStore(this) }

    private val probeExecutor = Executors.newSingleThreadExecutor { r ->
        Thread(r, "zt-identity-probe").apply { isDaemon = true }
    }
    private var resumedActivityCount = 0

    @Volatile
    var isAppInForeground: Boolean = false
        private set

    override fun onCreate() {
        super.onCreate()
        registerActivityLifecycleCallbacks(object : ActivityLifecycleCallbacks {
            override fun onActivityCreated(activity: Activity, savedInstanceState: Bundle?) = Unit
            override fun onActivityStarted(activity: Activity) = Unit
            override fun onActivityResumed(activity: Activity) {
                if (activity !is VpnPermissionRelayActivity) {
                    resumedActivityCount++
                    isAppInForeground = resumedActivityCount > 0
                }
            }
            override fun onActivityPaused(activity: Activity) {
                if (activity !is VpnPermissionRelayActivity) {
                    resumedActivityCount = (resumedActivityCount - 1).coerceAtLeast(0)
                    isAppInForeground = resumedActivityCount > 0
                }
            }
            override fun onActivityStopped(activity: Activity) = Unit
            override fun onActivitySaveInstanceState(activity: Activity, outState: Bundle) = Unit
            override fun onActivityDestroyed(activity: Activity) = Unit
        })

        val saved = ztStore.currentState
        if (saved.settings.nodeIdHex.isNotBlank()) {
            VpnStateHolder.update { it.copy(nodeIdHex = saved.settings.nodeIdHex) }
        }
        TileSlotManager.syncAllSlotComponents(this, saved.tileSlots)
        if (saved.settings.nodeIdHex.isBlank()) {
            probeNativeCoreIdentity()
        }
    }

    fun probeNativeCoreIdentity() {
        probeExecutor.execute {
            runCatching {
                System.loadLibrary("ZeroTierOneJNI")
                val dataStore = ZeroTierDataStore(this, ztStore)
                val noopSender = PacketSender { _, _, _, _ -> 0 }
                val noopFrame = VirtualNetworkFrameListener { _, _, _, _, _, _ -> }
                val noopNet = VirtualNetworkConfigListener { _, _, _ -> 0 }
                val noopEvent = object : EventListener {
                    override fun onEvent(event: Event?) = Unit
                    override fun onTrace(message: String?) = Unit
                }
                val node = Node(System.currentTimeMillis())
                node.init(
                    dataStore,
                    dataStore,
                    noopSender,
                    noopEvent,
                    noopFrame,
                    noopNet,
                    null,
                )
                val nodeHex = ZeroTierValidators.formatNodeAddress(node.address())
                val v = node.version
                val versionStr = "${v.major}.${v.minor}.${v.revision}"
                node.close()
                ztStore.updateSettings { it.copy(nodeIdHex = nodeHex) }
                VpnStateHolder.update { it.copy(nodeIdHex = nodeHex, coreVersion = versionStr) }
                Log.i("ZeroTierApp", "ZeroTier native core ready: v$versionStr, node=$nodeHex")
            }.onFailure { err ->
                Log.w("ZeroTierApp", "Failed probing ZeroTier native core", err)
            }
        }
    }
}
