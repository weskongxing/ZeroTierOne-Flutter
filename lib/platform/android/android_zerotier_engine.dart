import 'dart:async';

import 'package:flutter/services.dart';

import '../../core/zerotier_engine.dart';
import '../../data/models.dart';

/// Android implementation of [ZeroTierEngine] and [AndroidSystemBridge],
/// communicating with native Kotlin `ZeroTierVpnService` (`libZeroTierOneJNI.so`),
/// 8 Quick Settings tile slots, Recents hiding, and battery keep-alive APIs.
class AndroidZeroTierEngine
    implements ZeroTierEngine, AndroidSystemBridge {
  static const _control = MethodChannel('com.zerotier.one.flutter/control');
  static const _runtime = EventChannel('com.zerotier.one.flutter/runtime');

  final _controller = StreamController<ZeroTierRuntimeSnapshot>.broadcast();
  ZeroTierRuntimeSnapshot _current = const ZeroTierRuntimeSnapshot();
  StreamSubscription<dynamic>? _eventSub;

  @override
  Stream<ZeroTierRuntimeSnapshot> get runtimeStream => _controller.stream;

  @override
  ZeroTierRuntimeSnapshot get currentSnapshot => _current;

  @override
  Future<void> initialize() async {
    _eventSub?.cancel();
    _eventSub = _runtime.receiveBroadcastStream().listen((event) {
      if (event is Map) {
        final mapped = _deepCastMap(event);
        final snap = ZeroTierRuntimeSnapshot.fromJson(mapped);
        _current = snap;
        if (!_controller.isClosed) {
          _controller.add(snap);
        }
      }
    });
    try {
      final raw = await _control.invokeMethod<dynamic>('getSnapshot');
      if (raw is Map) {
        final snap = ZeroTierRuntimeSnapshot.fromJson(_deepCastMap(raw));
        _current = snap;
        if (!_controller.isClosed) {
          _controller.add(snap);
        }
      }
    } catch (_) {}
  }

  @override
  Future<void> probeIdentity() => _control.invokeMethod<void>('probeIdentity');

  @override
  Future<void> connectNetwork(String networkIdHex) =>
      _control.invokeMethod<void>('connectNetwork', {
        'networkIdHex': networkIdHex,
      });

  @override
  Future<void> disconnect() => _control.invokeMethod<void>('disconnect');

  @override
  Future<void> reconfigureNetwork(String networkIdHex) =>
      _control.invokeMethod<void>('reconfigureNetwork', {
        'networkIdHex': networkIdHex,
      });

  @override
  Future<void> orbitMoon(String worldIdHex, String seedHex) =>
      _control.invokeMethod<void>('orbitMoon', {
        'worldIdHex': worldIdHex,
        'seedHex': seedHex,
      });

  @override
  Future<void> deorbitMoon(String worldIdHex) =>
      _control.invokeMethod<void>('deorbitMoon', {
        'worldIdHex': worldIdHex,
      });

  @override
  Future<void> reloadPlanet() => _control.invokeMethod<void>('reloadPlanet');

  @override
  Future<void> refreshPeers() => _control.invokeMethod<void>('refreshPeers');

  @override
  Future<void> resetIdentity() => _control.invokeMethod<void>('resetIdentity');

  @override
  Future<void> setHideFromRecents(bool enabled) =>
      _control.invokeMethod<void>('setHideFromRecents', {'enabled': enabled});

  @override
  Future<bool> isIgnoringBatteryOptimizations() async {
    final res = await _control
        .invokeMethod<bool>('isIgnoringBatteryOptimizations');
    return res ?? false;
  }

  @override
  Future<void> openKeepAliveSettings() =>
      _control.invokeMethod<void>('openKeepAliveSettings');

  @override
  Future<String> bindAndRequestAddTile({
    required int slotIndex,
    required String label,
    required bool requestSystemAdd,
  }) async {
    final msg = await _control.invokeMethod<String>('bindAndRequestAddTile', {
      'slotIndex': slotIndex,
      'label': label,
      'requestSystemAdd': requestSystemAdd,
    });
    return msg ?? '';
  }

  @override
  Future<void> setTileSlotEnabled(int slotIndex, bool enabled) =>
      _control.invokeMethod<void>('setTileSlotEnabled', {
        'slotIndex': slotIndex,
        'enabled': enabled,
      });

  @override
  Future<void> refreshAllTiles() =>
      _control.invokeMethod<void>('refreshAllTiles');

  @override
  Future<void> dispose() async {
    await _eventSub?.cancel();
    await _controller.close();
  }

  static Map<String, dynamic> _deepCastMap(Map<dynamic, dynamic> input) {
    final out = <String, dynamic>{};
    input.forEach((key, value) {
      if (value is Map) {
        out[key.toString()] = _deepCastMap(value);
      } else if (value is List) {
        out[key.toString()] = value
            .map((e) => e is Map ? _deepCastMap(e) : e)
            .toList(growable: false);
      } else {
        out[key.toString()] = value;
      }
    });
    return out;
  }
}
