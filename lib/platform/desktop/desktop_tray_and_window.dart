import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../../core/zerotier_engine.dart';
import '../../data/models.dart';
import '../../data/zerotier_store.dart';
import 'desktop_autostart.dart';

/// Desktop system integration: system tray icon + context menu, window close
/// intercept (minimize to tray vs clean exit), autostart sync, and startup
/// auto-run / silent launch behavior.
class DesktopTrayAndWindow
    with WindowListener, TrayListener
    implements DesktopSystemBridge {
  DesktopTrayAndWindow({
    required this.store,
    required this.engine,
    required this.launchedFromAutostart,
  });

  final ZeroTierStore store;
  final ZeroTierEngine engine;
  final bool launchedFromAutostart;

  bool _initialized = false;
  bool _exiting = false;
  VpnConnectionState? _lastTrayState;
  String _lastMenuSignature = '';

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    await windowManager.ensureInitialized();
    windowManager.addListener(this);
    trayManager.addListener(this);

    final windowOptions = WindowOptions(
      size: const Size(1060, 720),
      minimumSize: Platform.isWindows || Platform.isMacOS
          ? const Size(360, 480)
          : const Size(820, 580),
      titleBarStyle: Platform.isWindows ? TitleBarStyle.hidden : null,
      center: true,
      title: 'ZeroTier One',
    );

    final desktop = store.currentState.settings.desktop;
    final startHidden =
        desktop.silentLaunchToTray &&
        (!Platform.isMacOS || launchedFromAutostart);

    await windowManager.waitUntilReadyToShow(windowOptions);
    await windowManager.setPreventClose(true);
    if (startHidden) {
      await windowManager.hide();
    } else {
      await windowManager.show();
      await windowManager.focus();
    }

    // Reconcile persisted autostart flag with real OS state.
    final osAutostart = await DesktopAutostart.isEnabled();
    if (osAutostart != desktop.launchAtStartup) {
      await store.updateDesktopSettings(
        (d) => d.copyWith(launchAtStartup: osAutostart),
      );
    }

    await syncTray(runtime: engine.currentSnapshot, state: store.currentState);

    // Trigger auto-run on launch if configured.
    if (desktop.autoRunOnLaunch) {
      final target = ZeroTierStore.resolveAutoRunTargetNetwork(
        store.currentState,
      );
      if (target != null) {
        unawaited(
          store
              .markNetworkConnected(target.networkIdHex)
              .then((_) => engine.connectNetwork(target.networkIdHex)),
        );
      }
    }
  }

  String _trayIconAsset(VpnConnectionState state) {
    if (Platform.isMacOS) {
      return 'assets/images/tray/macos/status_template.png';
    }
    final name = switch (state) {
      VpnConnectionState.connected => 'connected',
      VpnConnectionState.connecting => 'connecting',
      VpnConnectionState.disconnected ||
      VpnConnectionState.error => 'disconnected',
    };
    if (Platform.isWindows) {
      return 'assets/images/tray/windows/status_$name.ico';
    }
    return 'assets/images/tray/unix/status_$name.png';
  }

  @override
  Future<void> syncTray({
    required ZeroTierRuntimeSnapshot runtime,
    required PersistedState state,
  }) async {
    if (!_initialized || _exiting) return;
    try {
      if (_lastTrayState != runtime.connectionState) {
        await trayManager.setIcon(
          _trayIconAsset(runtime.connectionState),
          isTemplate: Platform.isMacOS,
        );
        _lastTrayState = runtime.connectionState;
      }

      final isZh = _isChineseLocale(state.settings.languageTag);
      final statusLabel = switch (runtime.connectionState) {
        VpnConnectionState.connected => isZh ? '已连接' : 'Connected',
        VpnConnectionState.connecting => isZh ? '连接中…' : 'Connecting…',
        VpnConnectionState.error => isZh ? '异常' : 'Error',
        VpnConnectionState.disconnected => isZh ? '未连接' : 'Disconnected',
      };
      await trayManager.setToolTip('ZeroTier One — $statusLabel');

      final signature = [
        runtime.connectionState.wireValue,
        runtime.activeNetworkIdHex ?? '',
        state.settings.languageTag,
        state.settings.desktop.launchAtStartup.toString(),
        state.settings.desktop.defaultAutoRunNetworkIdHex ?? '',
        ...state.networks.map((n) => '${n.networkIdHex}:${n.displayName}'),
      ].join('|');

      if (signature == _lastMenuSignature) return;

      final isRunning =
          runtime.connectionState == VpnConnectionState.connected ||
          runtime.connectionState == VpnConnectionState.connecting;

      final menu = Menu(
        items: [
          MenuItem(key: 'show', label: isZh ? '显示主窗口' : 'Show Window'),
          MenuItem.separator(),
          MenuItem(
            key: isRunning ? 'disconnect' : 'connect_default',
            label: isRunning
                ? (isZh ? '断开连接' : 'Disconnect')
                : (isZh ? '连接网络' : 'Connect'),
            disabled: !isRunning && state.networks.isEmpty,
          ),
          if (state.networks.isNotEmpty)
            MenuItem.submenu(
              key: 'switch_network',
              label: isZh ? '切换网络' : 'Switch Network',
              submenu: Menu(
                items: [
                  for (final net in state.networks)
                    MenuItem.checkbox(
                      key: 'net:${net.networkIdHex}',
                      label: net.displayName,
                      checked:
                          runtime.activeNetworkIdHex == net.networkIdHex &&
                          isRunning,
                    ),
                ],
              ),
            ),
          MenuItem.separator(),
          MenuItem.checkbox(
            key: 'toggle_autostart',
            label: isZh ? '开机自启动' : 'Launch at Startup',
            checked: state.settings.desktop.launchAtStartup,
          ),
          MenuItem.separator(),
          MenuItem(
            key: 'exit',
            label: isZh ? '退出 ZeroTier One' : 'Quit ZeroTier One',
          ),
        ],
      );
      await trayManager.setContextMenu(menu);
      _lastMenuSignature = signature;
    } catch (_) {
      // Tray operations can occasionally race during OS shell restarts.
    }
  }

  bool _isChineseLocale(String languageTag) {
    if (languageTag.startsWith('zh')) return true;
    if (languageTag.startsWith('en')) return false;
    return Platform.localeName.toLowerCase().startsWith('zh');
  }

  @override
  Future<bool> setAutostartEnabled(bool enabled) =>
      DesktopAutostart.setEnabled(enabled);

  @override
  Future<bool> isAutostartEnabled() => DesktopAutostart.isEnabled();

  @override
  Future<void> showMainWindow() async {
    if (await windowManager.isMinimized()) {
      await windowManager.restore();
    }
    await windowManager.show();
    await windowManager.focus();
  }

  @override
  Future<void> hideToTray() async {
    await windowManager.hide();
  }

  @override
  Future<void> requestCleanExit() async {
    if (_exiting) return;
    _exiting = true;
    try {
      await engine.disconnect();
      await engine.dispose();
    } catch (_) {}
    try {
      trayManager.removeListener(this);
      await trayManager.destroy();
    } catch (_) {}
    try {
      windowManager.removeListener(this);
      await windowManager.setPreventClose(false);
      await windowManager.destroy();
    } catch (_) {}
    exit(0);
  }

  // --- WindowListener ---
  @override
  void onWindowClose() => unawaited(requestWindowClose());

  @override
  Future<void> requestWindowClose() async {
    if (_exiting) return;
    final minimize = store.currentState.settings.desktop.minimizeToTrayOnClose;
    if (minimize) {
      await hideToTray();
    } else {
      await requestCleanExit();
    }
  }

  // --- TrayListener ---
  @override
  void onTrayIconMouseDown() {
    unawaited(showMainWindow());
  }

  @override
  void onTrayIconRightMouseDown() {
    unawaited(trayManager.popUpContextMenu());
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    final key = menuItem.key ?? '';
    if (key == 'show') {
      unawaited(showMainWindow());
    } else if (key == 'disconnect') {
      unawaited(engine.disconnect());
    } else if (key == 'connect_default') {
      final target = ZeroTierStore.resolveAutoRunTargetNetwork(
        store.currentState,
      );
      if (target != null) {
        unawaited(
          store
              .markNetworkConnected(target.networkIdHex)
              .then((_) => engine.connectNetwork(target.networkIdHex)),
        );
      }
    } else if (key.startsWith('net:')) {
      final nwid = key.substring(4);
      unawaited(
        store
            .markNetworkConnected(nwid)
            .then((_) => engine.connectNetwork(nwid)),
      );
    } else if (key == 'toggle_autostart') {
      final next = !store.currentState.settings.desktop.launchAtStartup;
      unawaited(
        setAutostartEnabled(next).then((ok) {
          if (ok) {
            return store.updateDesktopSettings(
              (d) => d.copyWith(launchAtStartup: next),
            );
          }
          return Future<void>.value();
        }),
      );
    } else if (key == 'exit') {
      unawaited(requestCleanExit());
    }
  }
}
