import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import 'models.dart';
import 'zerotier_validators.dart';

class ZeroTierStore {
  ZeroTierStore({required Directory dataDir}) : _dataDir = dataDir;

  static const String stateFileName = 'zt_flutter_state.json';
  static const String customPlanetFileName = 'planet.custom';
  static const int maxTileSlots = 8;

  final Directory _dataDir;
  final _controller = StreamController<PersistedState>.broadcast();
  PersistedState _state = const PersistedState();
  Future<void> _writeChain = Future<void>.value();

  Directory get dataDir => _dataDir;
  File get stateFile => File(p.join(_dataDir.path, stateFileName));
  File get customPlanetFile =>
      File(p.join(_dataDir.path, customPlanetFileName));
  Directory get moonsDir => Directory(p.join(_dataDir.path, 'moons.d'));

  PersistedState get currentState => _state;
  Stream<PersistedState> get stream => _controller.stream;

  Future<PersistedState> load() async {
    await _dataDir.create(recursive: true);
    if (!await stateFile.exists()) {
      _state = const PersistedState();
      return _state;
    }
    try {
      final raw = await stateFile.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        _state = PersistedState.fromJson(decoded);
      }
    } catch (_) {
      _state = const PersistedState();
    }
    return _state;
  }

  Future<PersistedState> updateState(
    PersistedState Function(PersistedState state) transform,
  ) {
    final next = transform(_state);
    if (identical(next, _state)) return _writeChain.then((_) => next);
    _state = next;
    if (!_controller.isClosed) {
      _controller.add(next);
    }
    _writeChain = _writeChain.then((_) => _writeAtomically(next));
    return _writeChain.then((_) => next);
  }

  Future<void> _writeAtomically(PersistedState state) async {
    await _dataDir.create(recursive: true);
    final tmp = File('${stateFile.path}.tmp');
    final encoded = jsonEncode(state.toJson());
    await tmp.writeAsString(encoded, flush: true);
    if (await stateFile.exists()) {
      try {
        await stateFile.delete();
      } catch (_) {}
    }
    await tmp.rename(stateFile.path);
  }

  Future<void> upsertNetwork(NetworkRecord record) async {
    await updateState((s) {
      final idx =
          s.networks.indexWhere((n) => n.networkIdHex == record.networkIdHex);
      final next = List<NetworkRecord>.from(s.networks);
      if (idx >= 0) {
        next[idx] = record;
      } else {
        next.add(record);
      }
      return s.copyWith(networks: next);
    });
  }

  Future<void> updateNetworkName(String networkIdHex, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final norm = networkIdHex.toLowerCase();
    await updateState((s) {
      var changed = false;
      final next = s.networks.map((n) {
        if (n.networkIdHex == norm && n.name != trimmed) {
          changed = true;
          return n.copyWith(name: trimmed);
        }
        return n;
      }).toList();
      return changed ? s.copyWith(networks: next) : s;
    });
  }

  Future<void> markNetworkConnected(String networkIdHex, {int? timestampMs}) async {
    final now = timestampMs ?? DateTime.now().millisecondsSinceEpoch;
    final norm = networkIdHex.toLowerCase();
    await updateState((s) {
      final next = s.networks.map((n) {
        if (n.networkIdHex == norm) {
          return n.copyWith(lastConnectedAt: now);
        }
        return n;
      }).toList();
      return s.copyWith(networks: next);
    });
  }

  Future<List<int>> deleteNetwork(String networkIdHex) async {
    final norm = networkIdHex.toLowerCase();
    final freedSlots = <int>[];
    await updateState((s) {
      for (final slot in s.tileSlots) {
        if (slot.networkIdHex == norm) freedSlots.add(slot.slotIndex);
      }
      final nextDesktop =
          s.settings.desktop.defaultAutoRunNetworkIdHex == norm
              ? s.settings.desktop.copyWith(defaultAutoRunNetworkIdHex: null)
              : s.settings.desktop;
      return s.copyWith(
        networks: s.networks.where((n) => n.networkIdHex != norm).toList(),
        tileSlots: s.tileSlots.where((t) => t.networkIdHex != norm).toList(),
        settings: s.settings.copyWith(desktop: nextDesktop),
      );
    });
    if (RegExp(r'^[0-9a-f]{16}$').hasMatch(norm)) {
      final cache = File(p.join(_dataDir.path, 'networks.d', '$norm.conf'));
      if (await cache.exists()) await cache.delete();
    }
    return freedSlots;
  }

  NetworkRecord? findNetwork(String networkIdHex) {
    final norm = networkIdHex.toLowerCase();
    for (final net in _state.networks) {
      if (net.networkIdHex == norm) return net;
    }
    return null;
  }

  /// Resolves which network to auto-connect on PC client startup:
  /// 1. Explicitly pinned [DesktopPlatformSettings.defaultAutoRunNetworkIdHex]
  ///    (if still present in joined networks).
  /// 2. Most recently connected network ([NetworkRecord.lastConnectedAt] > 0).
  /// 3. First joined network as fallback.
  static NetworkRecord? resolveAutoRunTargetNetwork(PersistedState state) {
    if (state.networks.isEmpty) return null;
    final pinnedHex = state.settings.desktop.defaultAutoRunNetworkIdHex;
    if (pinnedHex != null && pinnedHex.isNotEmpty) {
      for (final net in state.networks) {
        if (net.networkIdHex == pinnedHex) return net;
      }
    }
    NetworkRecord? latest;
    for (final net in state.networks) {
      if (net.lastConnectedAt > 0 &&
          (latest == null || net.lastConnectedAt > latest.lastConnectedAt)) {
        latest = net;
      }
    }
    return latest ?? state.networks.first;
  }

  Future<void> upsertMoon(MoonOrbitRecord moon) async {
    await updateState((s) {
      final filtered =
          s.moons.where((m) => m.worldIdHex != moon.worldIdHex).toList();
      filtered.add(moon);
      return s.copyWith(moons: filtered);
    });
  }

  Future<void> removeMoon(String worldIdHex) async {
    final norm = worldIdHex.toLowerCase();
    final moonFile =
        File(p.join(moonsDir.path, '${norm.padLeft(16, '0')}.moon'));
    if (await moonFile.exists()) {
      try {
        await moonFile.delete();
      } catch (_) {}
    }
    await updateState(
      (s) => s.copyWith(
        moons: s.moons.where((m) => m.worldIdHex != norm).toList(),
      ),
    );
  }

  Future<MoonOrbitRecord> importMoonBytes(
    String fileName,
    List<int> bytes,
  ) async {
    if (bytes.length < 16) {
      throw const FormatException('Moon file content is too short (< 16 bytes)');
    }
    final stem = fileName.contains('.')
        ? fileName.substring(0, fileName.lastIndexOf('.'))
        : fileName;
    final hexOnly = ZeroTierValidators.filterHex(stem, 64);
    if (hexOnly.length < 10) {
      throw const FormatException(
        'Filename must include a 10 or 16 digit hex World ID (e.g. 000000xxxxxxxxxx.moon)',
      );
    }
    final worldHex = hexOnly.substring(hexOnly.length - 10);
    if (!ZeroTierValidators.isValidNodeOrMoonId(worldHex)) {
      throw FormatException('Invalid Moon World ID: $worldHex');
    }
    await moonsDir.create(recursive: true);
    final target =
        File(p.join(moonsDir.path, '${worldHex.padLeft(16, '0')}.moon'));
    await target.writeAsBytes(bytes, flush: true);
    final record = MoonOrbitRecord(
      worldIdHex: worldHex,
      seedHex: worldHex,
      label: fileName,
      fromFile: true,
    );
    await upsertMoon(record);
    return record;
  }

  Future<QuickTileSlot> allocateTileSlot(
    String networkIdHex, {
    String customLabel = '',
  }) async {
    final norm = networkIdHex.toLowerCase();
    final net = findNetwork(norm);
    if (net == null) {
      throw StateError('Network $norm does not exist');
    }
    final existing = _state.tileSlots
        .where((s) => s.networkIdHex == norm)
        .firstOrNull;
    if (existing != null) {
      final updated = existing.copyWith(customLabel: customLabel.trim());
      await updateState(
        (s) => s.copyWith(
          tileSlots: s.tileSlots
              .map((t) => t.slotIndex == existing.slotIndex ? updated : t)
              .toList(),
        ),
      );
      return updated;
    }
    final used = _state.tileSlots.map((s) => s.slotIndex).toSet();
    int? freeSlot;
    for (var i = 1; i <= maxTileSlots; i++) {
      if (!used.contains(i)) {
        freeSlot = i;
        break;
      }
    }
    if (freeSlot == null) {
      throw StateError('Maximum $maxTileSlots tile slots reached');
    }
    final slot = QuickTileSlot(
      slotIndex: freeSlot,
      networkIdHex: norm,
      customLabel: customLabel.trim(),
    );
    await updateState((s) {
      final list = [...s.tileSlots, slot]
        ..sort((a, b) => a.slotIndex.compareTo(b.slotIndex));
      return s.copyWith(tileSlots: list);
    });
    return slot;
  }

  Future<void> updateTileSlotLabel(int slotIndex, String customLabel) async {
    await updateState(
      (s) => s.copyWith(
        tileSlots: s.tileSlots
            .map(
              (t) => t.slotIndex == slotIndex
                  ? t.copyWith(customLabel: customLabel.trim())
                  : t,
            )
            .toList(),
      ),
    );
  }

  Future<void> removeTileSlot(int slotIndex) async {
    await updateState(
      (s) => s.copyWith(
        tileSlots: s.tileSlots.where((t) => t.slotIndex != slotIndex).toList(),
      ),
    );
  }

  Future<void> updateSettings(AppSettings Function(AppSettings s) transform) =>
      updateState((s) => s.copyWith(settings: transform(s.settings)));

  Future<void> updateAppearance(
    AppearanceSettings Function(AppearanceSettings a) transform,
  ) =>
      updateSettings((s) => s.copyWith(appearance: transform(s.appearance)));

  Future<void> updateAndroidSettings(
    AndroidPlatformSettings Function(AndroidPlatformSettings a) transform,
  ) =>
      updateSettings((s) => s.copyWith(android: transform(s.android)));

  Future<void> updateDesktopSettings(
    DesktopPlatformSettings Function(DesktopPlatformSettings d) transform,
  ) =>
      updateSettings((s) => s.copyWith(desktop: transform(s.desktop)));

  Future<void> saveCustomPlanetBytes(
    List<int> bytes,
    String sourceLabel,
  ) async {
    if (bytes.length < 64) {
      throw FormatException('Invalid planet file size (${bytes.length} bytes)');
    }
    await _dataDir.create(recursive: true);
    await customPlanetFile.writeAsBytes(bytes, flush: true);
    await updateSettings(
      (s) => s.copyWith(
        useCustomPlanet: true,
        customPlanetSource: sourceLabel,
      ),
    );
  }

  Future<bool> hasCustomPlanetFile() async {
    if (!await customPlanetFile.exists()) return false;
    return (await customPlanetFile.length()) >= 64;
  }

  Future<void> downloadCustomPlanet(String urlStr) async {
    final trimmed = urlStr.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw const FormatException('URL must start with http:// or https://');
    }
    final response =
        await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('HTTP ${response.statusCode}', uri: uri);
    }
    await saveCustomPlanetBytes(response.bodyBytes, trimmed);
  }

  Future<void> resetIdentityFiles() async {
    for (final name in const ['identity.public', 'identity.secret']) {
      final f = File(p.join(_dataDir.path, name));
      if (await f.exists()) {
        try {
          await f.delete();
        } catch (_) {}
      }
    }
    await updateSettings((s) => s.copyWith(nodeIdHex: ''));
  }

  Future<void> dispose() async {
    await _writeChain;
    await _controller.close();
  }
}
