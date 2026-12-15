import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

import '../../data/models.dart';
import 'core_job_windows.dart';

/// Manages the subordinate `zerotier-core` child process on desktop platforms.
///
/// Anti-residue guarantees (modeled after `Frpc-WinUI`):
/// 1. Never installs a persistent Windows Service / systemd unit.
/// 2. Attaches the child process to a Windows Job Object with
///    `JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE`, so even Task Manager / hard kills
///    immediately terminate `zerotier-core.exe`.
/// 3. Passes `--parent-pid $pid` so `zerotier-core` also monitors parent life
///    and tears down Wintun/routes/DNS automatically on parent exit or IPC EOF.
class DesktopCoreSupervisor {
  DesktopCoreSupervisor({
    required this.workDir,
    required this.onSnapshot,
    required this.onCoreError,
  });

  final Directory workDir;
  final void Function(ZeroTierRuntimeSnapshot snapshot) onSnapshot;
  final void Function(String message) onCoreError;

  ServerSocket? _server;
  Socket? _client;
  Process? _process;
  WindowsCoreJob? _job;
  String _token = '';
  bool _authenticated = false;
  Completer<void>? _readyCompleter;
  StreamSubscription<String>? _lineSub;
  bool _disposed = false;
  bool _stopping = false;

  String resolveCoreBinaryPath() {
    final exeDir = p.dirname(Platform.resolvedExecutable);
    final binaryName = Platform.isWindows
        ? 'zerotier-core.exe'
        : 'zerotier-core';
    final adjacent = p.join(exeDir, binaryName);
    if (File(adjacent).existsSync()) return adjacent;

    // Development fallback paths inside build directory.
    final candidates = <String>[
      p.join(exeDir, 'zerotier_core', binaryName),
      p.join(exeDir, '..', 'zerotier_core', 'Release', binaryName),
      p.join(exeDir, '..', 'zerotier_core', 'Debug', binaryName),
    ];
    for (final c in candidates) {
      if (File(c).existsSync()) return p.normalize(c);
    }
    return adjacent;
  }

  /// Probes or creates the local node identity via `--probe-identity` without
  /// leaving a running background process.
  Future<({String nodeIdHex, String coreVersion})?> probeIdentity() async {
    final bin = resolveCoreBinaryPath();
    if (!await File(bin).exists()) {
      return null;
    }
    try {
      await workDir.create(recursive: true);
      final res = await Process.run(bin, [
        '--probe-identity',
        '--workdir',
        workDir.path,
      ]);
      if (res.exitCode != 0) return null;
      final out = (res.stdout as String).trim();
      if (out.isEmpty) return null;
      final decoded = jsonDecode(out) as Map<String, dynamic>;
      final nodeId = (decoded['nodeIdHex'] as String? ?? '').toLowerCase();
      final coreVer = decoded['coreVersion'] as String? ?? '1.12.2';
      if (nodeId.isEmpty) return null;
      return (nodeIdHex: nodeId, coreVersion: coreVer);
    } catch (_) {
      return null;
    }
  }

  bool get isRunning => _process != null && _client != null && _authenticated;

  Future<bool> ensureStarted() async {
    if (isRunning) return true;
    if (_disposed) return false;

    final bin = resolveCoreBinaryPath();
    if (!await File(bin).exists()) {
      onCoreError('zerotier-core binary not found at $bin');
      return false;
    }

    await stop();
    await workDir.create(recursive: true);

    _token = _randomHexToken(16);
    _authenticated = false;
    _readyCompleter = Completer<void>();

    _server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = _server!.port;

    _server!.listen((socket) {
      if (_client != null) {
        socket.destroy();
        return;
      }
      _client = socket;
      _lineSub = utf8.decoder
          .bind(socket)
          .transform(const LineSplitter())
          .listen(
            _handleLine,
            onError: (_) => _handleDisconnect(),
            onDone: _handleDisconnect,
          );
    });

    if (Platform.isWindows) {
      _job ??= WindowsCoreJob.create();
    }

    try {
      final proc = await Process.start(bin, [
        '--workdir',
        workDir.path,
        '--ipc-port',
        '$port',
        '--token',
        _token,
        '--parent-pid',
        '$pid',
      ], mode: ProcessStartMode.normal);
      _process = proc;
      _job?.assignProcessId(proc.pid);

      // Drain stdout/stderr so buffers never stall the child process.
      proc.stdout.drain<void>().ignore();
      proc.stderr.drain<void>().ignore();

      unawaited(
        proc.exitCode.then((_) {
          if (_process == proc) {
            _process = null;
            _handleDisconnect();
          }
        }),
      );

      await _readyCompleter!.future.timeout(const Duration(seconds: 8));
      return true;
    } catch (e) {
      onCoreError('Failed to start zerotier-core: $e');
      await stop();
      return false;
    }
  }

  Future<void> sendCommand(Map<String, dynamic> payload) async {
    if (!isRunning) {
      final ok = await ensureStarted();
      if (!ok) return;
    }
    final socket = _client;
    if (socket == null) return;
    socket.write('${jsonEncode(payload)}\n');
    await socket.flush().catchError((_) {});
  }

  void _handleLine(String line) {
    if (line.trim().isEmpty) return;
    try {
      final map = jsonDecode(line) as Map<String, dynamic>;
      final type = map['type'] as String? ?? '';
      if (type == 'hello') {
        if (map['token'] == _token) {
          _authenticated = true;
          if (_readyCompleter != null && !_readyCompleter!.isCompleted) {
            _readyCompleter!.complete();
          }
          // The handshake acknowledges IPC only. Keep the pending connection
          // visible until the first runtime snapshot arrives.
        } else {
          _client?.destroy();
        }
        return;
      }

      if (type == 'snapshot' && _authenticated) {
        onSnapshot(ZeroTierRuntimeSnapshot.fromJson(map));
      }
    } catch (_) {
      // Ignore malformed IPC lines.
    }
  }

  void _handleDisconnect() {
    final unexpected = _authenticated && !_stopping && !_disposed;
    _authenticated = false;
    if (unexpected) onCoreError('ZeroTier core disconnected unexpectedly.');
    _lineSub?.cancel();
    _lineSub = null;
    try {
      _client?.destroy();
    } catch (_) {}
    _client = null;
    if (_readyCompleter != null && !_readyCompleter!.isCompleted) {
      _readyCompleter!.completeError(StateError('zerotier-core disconnected'));
    }
  }

  Future<void> stop() async {
    _stopping = true;
    final socket = _client;
    if (socket != null && _authenticated) {
      try {
        socket.write('{"cmd":"shutdown"}\n');
        await socket.flush();
      } catch (_) {}
    }

    final proc = _process;
    if (proc != null) {
      try {
        await proc.exitCode.timeout(const Duration(milliseconds: 1500));
      } catch (_) {
        proc.kill(ProcessSignal.sigkill);
      }
      _process = null;
    }

    _handleDisconnect();

    try {
      await _server?.close();
    } catch (_) {}
    _server = null;
    _stopping = false;
  }

  Future<void> dispose() async {
    _disposed = true;
    await stop();
    _job?.close();
    _job = null;
  }

  static String _randomHexToken(int bytes) {
    final rng = Random.secure();
    final sb = StringBuffer();
    for (var i = 0; i < bytes; i++) {
      sb.write(rng.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return sb.toString();
  }
}
