import 'dart:async';

import '../data/models.dart';

/// Platform-agnostic ZeroTier core engine interface.
/// Implemented separately by:
/// - `lib/platform/android/android_zerotier_engine.dart` (MethodChannel -> Kotlin VpnService + libZeroTierOneJNI.so)
/// - `lib/platform/desktop/desktop_zerotier_engine.dart` (Subordinate `zerotier-core` child process + Wintun/utun/tun)
abstract class ZeroTierEngine {
  Stream<ZeroTierRuntimeSnapshot> get runtimeStream;
  ZeroTierRuntimeSnapshot get currentSnapshot;

  Future<void> initialize();
  Future<void> probeIdentity();
  Future<void> connectNetwork(String networkIdHex);
  Future<void> disconnect();
  Future<void> reconfigureNetwork(String networkIdHex);
  Future<void> orbitMoon(String worldIdHex, String seedHex);
  Future<void> deorbitMoon(String worldIdHex);
  Future<void> reloadPlanet();
  Future<void> refreshPeers();
  Future<void> resetIdentity();
  Future<void> dispose();
}

/// Android-only platform capabilities (Quick Settings tiles, Recents hiding,
/// battery keep-alive settings).
abstract class AndroidSystemBridge {
  Future<void> setHideFromRecents(bool enabled);
  Future<bool> isIgnoringBatteryOptimizations();
  Future<void> openKeepAliveSettings();
  Future<String> bindAndRequestAddTile({
    required int slotIndex,
    required String label,
    required bool requestSystemAdd,
  });
  Future<void> setTileSlotEnabled(int slotIndex, bool enabled);
  Future<void> refreshAllTiles();
}

/// Desktop-only platform capabilities (autostart, tray, window visibility,
/// graceful process exit with subordinate core cleanup).
abstract class DesktopSystemBridge {
  Future<bool> setAutostartEnabled(bool enabled);
  Future<bool> isAutostartEnabled();
  Future<void> syncTray({
    required ZeroTierRuntimeSnapshot runtime,
    required PersistedState state,
  });
  Future<void> showMainWindow();
  Future<void> hideToTray();
  Future<void> requestWindowClose();
  Future<void> requestCleanExit();
}
