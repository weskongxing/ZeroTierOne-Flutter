import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/zerotier_engine.dart';
import 'data/zerotier_store.dart';
import 'platform/android/android_zerotier_engine.dart';
import 'platform/desktop/desktop_tray_and_window.dart';
import 'platform/desktop/desktop_zerotier_engine.dart';
import 'providers/app_providers.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  final package = await PackageInfo.fromPlatform();
  final supportDir = await getApplicationSupportDirectory();
  final store = ZeroTierStore(dataDir: supportDir);
  await store.load();

  late final ZeroTierEngine engine;
  AndroidSystemBridge? androidBridge;
  DesktopSystemBridge? desktopBridge;

  if (Platform.isAndroid) {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    final androidEngine = AndroidZeroTierEngine();
    engine = androidEngine;
    androidBridge = androidEngine;
    await engine.initialize();
    await androidBridge.setHideFromRecents(
      store.currentState.settings.android.hideFromRecents,
    );
    await androidBridge.refreshAllTiles();
  } else if (isDesktopPlatform) {
    final desktopEngine = DesktopZeroTierEngine(store);
    engine = desktopEngine;
    final launchedFromAutostart = args.contains('--autostart');
    final trayAndWindow = DesktopTrayAndWindow(
      store: store,
      engine: engine,
      launchedFromAutostart: launchedFromAutostart,
    );
    desktopBridge = trayAndWindow;
    await engine.initialize();
    await trayAndWindow.initialize();
  } else {
    final fallbackEngine = DesktopZeroTierEngine(store);
    engine = fallbackEngine;
    await engine.initialize();
  }

  runApp(
    ProviderScope(
      overrides: [
        appVersionProvider.overrideWithValue(package.version),
        zeroTierStoreProvider.overrideWithValue(store),
        zeroTierEngineProvider.overrideWithValue(engine),
        androidSystemBridgeProvider.overrideWithValue(androidBridge),
        desktopSystemBridgeProvider.overrideWithValue(desktopBridge),
      ],
      child: const ZeroTierFlutterApp(),
    ),
  );
}
