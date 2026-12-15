import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/zerotier_engine.dart';
import '../data/models.dart';
import '../data/zerotier_store.dart';
import '../data/zerotier_validators.dart';

final appVersionProvider = Provider<String>((_) => '—');

/// Overridden at bootstrap in `main.dart` with the real platform implementations.
final zeroTierStoreProvider = Provider<ZeroTierStore>(
  (_) => throw UnimplementedError('zeroTierStoreProvider must be overridden'),
);

final zeroTierEngineProvider = Provider<ZeroTierEngine>(
  (_) => throw UnimplementedError('zeroTierEngineProvider must be overridden'),
);

final androidSystemBridgeProvider = Provider<AndroidSystemBridge?>((_) => null);

final desktopSystemBridgeProvider = Provider<DesktopSystemBridge?>((_) => null);

/// System dynamic accent seed color (populated from dynamic_color on Android/Desktop).
final systemDynamicSeedProvider =
    NotifierProvider<SystemDynamicSeedNotifier, Color?>(
  SystemDynamicSeedNotifier.new,
);

class SystemDynamicSeedNotifier extends Notifier<Color?> {
  @override
  Color? build() => null;

  void setSeed(Color? color) {
    if (state != color) {
      state = color;
    }
  }
}

/// Persisted application state synchronized with [ZeroTierStore].
final persistedStateProvider =
    NotifierProvider<PersistedStateNotifier, PersistedState>(
  PersistedStateNotifier.new,
);

class PersistedStateNotifier extends Notifier<PersistedState> {
  StreamSubscription<PersistedState>? _sub;

  @override
  PersistedState build() {
    final store = ref.watch(zeroTierStoreProvider);
    _sub?.cancel();
    _sub = store.stream.listen((next) {
      state = next;
    });
    ref.onDispose(() => _sub?.cancel());
    return store.currentState;
  }
}

/// Live runtime state emitted by the platform ZeroTier engine.
final runtimeSnapshotProvider =
    NotifierProvider<RuntimeSnapshotNotifier, ZeroTierRuntimeSnapshot>(
  RuntimeSnapshotNotifier.new,
);

class RuntimeSnapshotNotifier extends Notifier<ZeroTierRuntimeSnapshot> {
  StreamSubscription<ZeroTierRuntimeSnapshot>? _sub;

  @override
  ZeroTierRuntimeSnapshot build() {
    final engine = ref.watch(zeroTierEngineProvider);
    final store = ref.watch(zeroTierStoreProvider);
    _sub?.cancel();
    _sub = engine.runtimeStream.listen((snap) {
      state = snap;
      if (snap.nodeIdHex.isNotEmpty &&
          snap.nodeIdHex != store.currentState.settings.nodeIdHex) {
        unawaited(
          store.updateSettings((s) => s.copyWith(nodeIdHex: snap.nodeIdHex)),
        );
      }
      final detail = snap.liveNetworkDetail;
      if (detail != null && detail.name.trim().isNotEmpty) {
        unawaited(store.updateNetworkName(detail.networkIdHex, detail.name));
      }
      if (snap.connectionState == VpnConnectionState.connected &&
          snap.activeNetworkIdHex != null) {
        final net = store.findNetwork(snap.activeNetworkIdHex!);
        if (net != null &&
            (snap.connectedSinceMs ?? 0) > net.lastConnectedAt) {
          unawaited(
            store.markNetworkConnected(
              snap.activeNetworkIdHex!,
              timestampMs: snap.connectedSinceMs,
            ),
          );
        }
      }
    });
    ref.onDispose(() => _sub?.cancel());
    final initial = engine.currentSnapshot;
    if (initial.nodeIdHex.isNotEmpty &&
        initial.nodeIdHex != store.currentState.settings.nodeIdHex) {
      unawaited(
        store.updateSettings((s) => s.copyWith(nodeIdHex: initial.nodeIdHex)),
      );
    }
    return initial;
  }
}

/// Derived locale from `settings.languageTag`.
final appLocaleProvider = Provider<Locale?>((ref) {
  final tag =
      ref.watch(persistedStateProvider.select((s) => s.settings.languageTag));
  return switch (tag) {
    'zh-CN' || 'zh' => const Locale('zh'),
    'zh-TW' || 'zh-HK' => const Locale('zh', 'TW'),
    'en' => const Locale('en'),
    _ => null,
  };
});

/// Toast / Banner message bus for user feedback across pages.
final appBannerMessageProvider =
    NotifierProvider<AppBannerMessageNotifier, ({int id, String text})?>(
  AppBannerMessageNotifier.new,
);

class AppBannerMessageNotifier extends Notifier<({int id, String text})?> {
  int _seq = 0;

  @override
  ({int id, String text})? build() => null;

  void show(String text) {
    if (text.trim().isEmpty) return;
    state = (id: ++_seq, text: text);
  }
}

/// High-level business actions shared across mobile & desktop UIs.
final zeroTierControllerProvider = Provider<ZeroTierController>(
  (ref) => ZeroTierController(ref),
);

class ZeroTierController {
  ZeroTierController(this._ref);

  final Ref _ref;

  ZeroTierStore get _store => _ref.read(zeroTierStoreProvider);
  ZeroTierEngine get _engine => _ref.read(zeroTierEngineProvider);
  AndroidSystemBridge? get _android => _ref.read(androidSystemBridgeProvider);
  DesktopSystemBridge? get _desktop => _ref.read(desktopSystemBridgeProvider);

  void emitMessage(String text) {
    _ref.read(appBannerMessageProvider.notifier).show(text);
  }

  /// Validates and saves a joined network record. Returns normalized 16-hex ID
  /// on success, or null if validation failed (caller displays localized error).
  Future<String?> saveNetwork({
    required String networkIdRaw,
    required bool routeViaZeroTier,
    required DnsMode dnsMode,
    required String dnsV4Primary,
    required String dnsV4Secondary,
    required String dnsV6Primary,
    required String dnsV6Secondary,
  }) async {
    final norm = ZeroTierValidators.normalizeNetworkId(networkIdRaw);
    if (norm == null) return null;
    final existing = _store.findNetwork(norm);
    final record = (existing ?? NetworkRecord(networkIdHex: norm)).copyWith(
      routeViaZeroTier: routeViaZeroTier,
      dnsMode: dnsMode,
      customDnsV4Primary: dnsV4Primary.trim(),
      customDnsV4Secondary: dnsV4Secondary.trim(),
      customDnsV6Primary: dnsV6Primary.trim(),
      customDnsV6Secondary: dnsV6Secondary.trim(),
    );
    await _store.upsertNetwork(record);
    return norm;
  }

  Future<bool> updateNetworkConfig({
    required String networkIdHex,
    required bool routeViaZeroTier,
    required DnsMode dnsMode,
    required String dnsV4Primary,
    required String dnsV4Secondary,
    required String dnsV6Primary,
    required String dnsV6Secondary,
  }) async {
    final existing = _store.findNetwork(networkIdHex);
    if (existing == null) return false;
    await _store.upsertNetwork(
      existing.copyWith(
        routeViaZeroTier: routeViaZeroTier,
        dnsMode: dnsMode,
        customDnsV4Primary: dnsV4Primary.trim(),
        customDnsV4Secondary: dnsV4Secondary.trim(),
        customDnsV6Primary: dnsV6Primary.trim(),
        customDnsV6Secondary: dnsV6Secondary.trim(),
      ),
    );
    final runtime = _ref.read(runtimeSnapshotProvider);
    final isActive = runtime.activeNetworkIdHex == existing.networkIdHex &&
        runtime.connectionState == VpnConnectionState.connected;
    if (isActive) {
      await _engine.reconfigureNetwork(existing.networkIdHex);
      return true;
    }
    return false;
  }

  Future<void> connectNetwork(String networkIdHex) async {
    final norm = networkIdHex.toLowerCase();
    await _store.markNetworkConnected(norm);
    await _engine.connectNetwork(norm);
  }

  Future<void> disconnect() async {
    await _engine.disconnect();
  }

  Future<void> deleteNetwork(String networkIdHex) async {
    final norm = networkIdHex.toLowerCase();
    final runtime = _ref.read(runtimeSnapshotProvider);
    if (runtime.activeNetworkIdHex == norm &&
        (runtime.connectionState == VpnConnectionState.connected ||
            runtime.connectionState == VpnConnectionState.connecting)) {
      await _engine.disconnect();
    }
    final freedSlots = await _store.deleteNetwork(norm);
    final android = _android;
    if (android != null) {
      for (final slot in freedSlots) {
        await android.setTileSlotEnabled(slot, false);
      }
      await android.refreshAllTiles();
    }
  }

  Future<void> refreshPeers() => _engine.refreshPeers();

  Future<MoonOrbitRecord?> orbitMoonManual({
    required String worldIdRaw,
    required String seedRaw,
    required String label,
  }) async {
    final worldHex = ZeroTierValidators.normalizeNodeOrMoonId(worldIdRaw);
    final seedHex = seedRaw.trim().isEmpty
        ? worldHex
        : ZeroTierValidators.normalizeNodeOrMoonId(seedRaw);
    if (worldHex == null || seedHex == null) return null;
    final record = MoonOrbitRecord(
      worldIdHex: worldHex,
      seedHex: seedHex,
      label: label.trim(),
      fromFile: false,
    );
    await _store.upsertMoon(record);
    await _engine.orbitMoon(worldHex, seedHex);
    return record;
  }

  Future<MoonOrbitRecord> importMoonBytes(
    String fileName,
    List<int> bytes,
  ) async {
    final record = await _store.importMoonBytes(fileName, bytes);
    await _engine.orbitMoon(record.worldIdHex, record.seedHex);
    return record;
  }

  Future<void> removeMoon(MoonOrbitRecord moon) async {
    await _store.removeMoon(moon.worldIdHex);
    await _engine.deorbitMoon(moon.worldIdHex);
  }

  Future<void> importPlanetBytes(List<int> bytes, String sourceLabel) async {
    await _store.saveCustomPlanetBytes(bytes, sourceLabel);
    await _engine.reloadPlanet();
  }

  Future<void> downloadPlanet(String url) async {
    await _store.downloadCustomPlanet(url);
    await _engine.reloadPlanet();
  }

  Future<bool> setUseCustomPlanet(bool enabled) async {
    if (enabled && !await _store.hasCustomPlanetFile()) {
      return false;
    }
    await _store.updateSettings((s) => s.copyWith(useCustomPlanet: enabled));
    await _engine.reloadPlanet();
    return true;
  }

  Future<void> setLanguageTag(String tag) async {
    await _store.updateSettings((s) => s.copyWith(languageTag: tag));
  }

  Future<void> setDisableIpv6(bool enabled) async {
    await _store.updateSettings((s) => s.copyWith(disableIpv6: enabled));
    final runtime = _ref.read(runtimeSnapshotProvider);
    if (runtime.activeNetworkIdHex != null &&
        runtime.connectionState == VpnConnectionState.connected) {
      await _engine.reconfigureNetwork(runtime.activeNetworkIdHex!);
    }
  }

  Future<void> setDisableConnectivityCheck(bool enabled) async {
    await _store.updateSettings(
      (s) => s.copyWith(disableConnectivityCheck: enabled),
    );
  }

  Future<void> resetNodeIdentity() async {
    await _engine.disconnect();
    await _store.resetIdentityFiles();
    await _engine.resetIdentity();
  }

  // --- Appearance ---
  Future<void> updateAppearance(
    AppearanceSettings Function(AppearanceSettings current) transform,
  ) =>
      _store.updateAppearance(transform);

  // --- Android-only actions ---
  Future<void> setHideFromRecents(bool enabled) async {
    await _store.updateAndroidSettings((a) => a.copyWith(hideFromRecents: enabled));
    await _android?.setHideFromRecents(enabled);
  }

  Future<void> setUseCellularData(bool enabled) async {
    await _store.updateAndroidSettings((a) => a.copyWith(useCellularData: enabled));
  }

  Future<String?> bindQuickTile({
    required String networkIdHex,
    required String customLabel,
    required bool requestSystemAdd,
  }) async {
    final slot = await _store.allocateTileSlot(
      networkIdHex,
      customLabel: customLabel,
    );
    final net = _store.findNetwork(networkIdHex);
    final label = slot.customLabel.isNotEmpty
        ? slot.customLabel
        : (net?.displayName ?? slot.networkIdHex.substring(0, 10));
    final android = _android;
    if (android == null) return null;
    final msg = await android.bindAndRequestAddTile(
      slotIndex: slot.slotIndex,
      label: label,
      requestSystemAdd: requestSystemAdd,
    );
    await android.refreshAllTiles();
    return msg;
  }

  Future<void> updateQuickTileLabel(int slotIndex, String label) async {
    await _store.updateTileSlotLabel(slotIndex, label);
    await _android?.refreshAllTiles();
  }

  Future<void> removeQuickTile(QuickTileSlot slot) async {
    await _store.removeTileSlot(slot.slotIndex);
    await _android?.setTileSlotEnabled(slot.slotIndex, false);
    await _android?.refreshAllTiles();
  }

  Future<String?> requestAddExistingTile(QuickTileSlot slot) async {
    final net = _store.findNetwork(slot.networkIdHex);
    final label = slot.customLabel.isNotEmpty
        ? slot.customLabel
        : (net?.displayName ?? slot.networkIdHex.substring(0, 10));
    return _android?.bindAndRequestAddTile(
      slotIndex: slot.slotIndex,
      label: label,
      requestSystemAdd: true,
    );
  }

  // --- Desktop-only actions ---
  Future<bool> setLaunchAtStartup(bool enabled) async {
    final ok = await (_desktop?.setAutostartEnabled(enabled) ?? Future.value(true));
    if (ok) {
      await _store.updateDesktopSettings((d) => d.copyWith(launchAtStartup: enabled));
    }
    return ok;
  }

  Future<void> setSilentLaunchToTray(bool enabled) =>
      _store.updateDesktopSettings((d) => d.copyWith(silentLaunchToTray: enabled));

  Future<void> setMinimizeToTrayOnClose(bool enabled) =>
      _store.updateDesktopSettings(
        (d) => d.copyWith(minimizeToTrayOnClose: enabled),
      );

  Future<void> setAutoRunOnLaunch(bool enabled) =>
      _store.updateDesktopSettings((d) => d.copyWith(autoRunOnLaunch: enabled));

  Future<void> setDefaultAutoRunNetwork(String? networkIdHex) =>
      _store.updateDesktopSettings(
        (d) => d.copyWith(
          defaultAutoRunNetworkIdHex: networkIdHex?.toLowerCase(),
        ),
      );

  Future<void> requestDesktopExit() async {
    final desktop = _desktop;
    if (desktop != null) {
      await desktop.requestCleanExit();
    }
  }
}
