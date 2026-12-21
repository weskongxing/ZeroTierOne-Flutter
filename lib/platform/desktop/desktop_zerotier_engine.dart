import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/services.dart';

import '../../core/zerotier_engine.dart';
import '../../data/models.dart';
import '../../data/zerotier_store.dart';
import 'desktop_core_supervisor.dart';

/// Desktop implementation of [ZeroTierEngine] backed by a subordinate
/// `zerotier-core` child process managed by [DesktopCoreSupervisor].
class DesktopZeroTierEngine implements ZeroTierEngine {
  DesktopZeroTierEngine(this._store) {
    _supervisor = DesktopCoreSupervisor(
      workDir: _store.dataDir,
      onSnapshot: _emitSnapshot,
      onCoreError: (msg) {
        _emitSnapshot(
          _current.copyWith(
            connectionState: VpnConnectionState.error,
            lastError: msg,
            nodeOnline: false,
            liveNetworkDetail: null,
            connectedSinceMs: null,
            peers: const [],
          ),
        );
      },
    );
  }

  final ZeroTierStore _store;
  late final DesktopCoreSupervisor _supervisor;
  final _controller = StreamController<ZeroTierRuntimeSnapshot>.broadcast();
  ZeroTierRuntimeSnapshot _current = const ZeroTierRuntimeSnapshot();

  @override
  Stream<ZeroTierRuntimeSnapshot> get runtimeStream => _controller.stream;

  @override
  ZeroTierRuntimeSnapshot get currentSnapshot => _current;

  void _emitSnapshot(ZeroTierRuntimeSnapshot next) {
    _current = next;
    if (!_controller.isClosed) {
      _controller.add(next);
    }
  }

  Map<String, dynamic> _buildNetworkPayload(String cmd, String networkIdHex) {
    final state = _store.currentState;
    final net =
        _store.findNetwork(networkIdHex) ??
        NetworkRecord(networkIdHex: networkIdHex.toLowerCase());
    return {
      'cmd': cmd,
      'networkIdHex': net.networkIdHex,
      'disableIpv6': state.settings.disableIpv6,
      'routeViaZeroTier': net.routeViaZeroTier,
      'useCustomPlanet': state.settings.useCustomPlanet,
      'dnsMode': net.dnsMode.wireValue,
      'customDnsServers': net.customDnsServers(),
      'moons': state.moons
          .map((m) => '${m.worldIdHex}:${m.seedHex}')
          .toList(growable: false),
    };
  }

  @override
  Future<void> initialize() async {
    final savedNodeId = _store.currentState.settings.nodeIdHex;
    if (savedNodeId.isNotEmpty) {
      _emitSnapshot(_current.copyWith(nodeIdHex: savedNodeId));
    }
    await probeIdentity();
  }

  @override
  Future<void> probeIdentity() async {
    final probed = await _supervisor.probeIdentity();
    if (probed != null) {
      _emitSnapshot(
        _current.copyWith(
          nodeIdHex: probed.nodeIdHex,
          coreVersion: probed.coreVersion,
        ),
      );
    }
  }

  @override
  Future<void> connectNetwork(String networkIdHex) async {
    if (Platform.isMacOS) {
      if (_current.connectionState == VpnConnectionState.error && _supervisor.isRunning) {
        await _supervisor.stop();
      }
      const channel = MethodChannel('com.zerotier.one.flutter/tunnel');
      try {
        if (await channel.invokeMethod<bool>('ensureService') != true) {
          _supervisor.onCoreError(
            'macOS 13+ required. Allow ZeroTier One in System Settings > General > Login Items & Extensions, then reconnect.',
          );
          return;
        }
      } on PlatformException catch (e) {
        _supervisor.onCoreError('Tunnel service: ${e.message}');
        return;
      }
    }
    final norm = networkIdHex.toLowerCase();
    _emitSnapshot(
      _current.copyWith(
        connectionState: VpnConnectionState.connecting,
        activeNetworkIdHex: norm,
        liveNetworkDetail: null,
        connectedSinceMs: null,
        lastError: null,
      ),
    );
    await _supervisor.sendCommand(_buildNetworkPayload('connect', norm));
  }

  @override
  Future<void> disconnect() async {
    if (_supervisor.isRunning) {
      await _supervisor.sendCommand({'cmd': 'disconnect'});
      await _supervisor.stop();
    }
    _emitSnapshot(
      _current.copyWith(
        connectionState: VpnConnectionState.disconnected,
        activeNetworkIdHex: null,
        nodeOnline: false,
        liveNetworkDetail: null,
        peers: const [],
        lastError: null,
        connectedSinceMs: null,
      ),
    );
  }

  @override
  Future<void> reconfigureNetwork(String networkIdHex) async {
    if (!_supervisor.isRunning) return;
    await _supervisor.sendCommand(
      _buildNetworkPayload('reconfigure', networkIdHex.toLowerCase()),
    );
  }

  @override
  Future<void> orbitMoon(String worldIdHex, String seedHex) async {
    if (!_supervisor.isRunning) return;
    await _supervisor.sendCommand({
      'cmd': 'orbit',
      'worldIdHex': worldIdHex.toLowerCase(),
      'seedHex': seedHex.toLowerCase(),
    });
  }

  @override
  Future<void> deorbitMoon(String worldIdHex) async {
    if (!_supervisor.isRunning) return;
    await _supervisor.sendCommand({
      'cmd': 'deorbit',
      'worldIdHex': worldIdHex.toLowerCase(),
    });
  }

  @override
  Future<void> reloadPlanet() async {
    if (!_supervisor.isRunning) return;
    await _supervisor.sendCommand({
      'cmd': 'reloadPlanet',
      'useCustomPlanet': _store.currentState.settings.useCustomPlanet,
    });
  }

  @override
  Future<void> refreshPeers() async {
    if (!_supervisor.isRunning) return;
    await _supervisor.sendCommand({'cmd': 'refreshPeers'});
  }

  @override
  Future<void> resetIdentity() async {
    await disconnect();
    await _store.resetIdentityFiles();
    await probeIdentity();
  }

  @override
  Future<void> dispose() async {
    await _supervisor.dispose();
    await _controller.close();
  }
}
