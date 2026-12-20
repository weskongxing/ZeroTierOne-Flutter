import 'dart:async';
import 'dart:io';
import 'dart:ui' show AppExitResponse;

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

import 'package:flutter/services.dart' show MethodChannel;

import 'platform/desktop/windows_title_bar.dart';
import 'providers/app_providers.dart';
import 'ui/shell/desktop_shell.dart';
import 'ui/shell/mobile_shell.dart';
import 'ui/style/ui_style_engine.dart';

bool get isDesktopPlatform =>
    !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

class ZeroTierFlutterApp extends ConsumerStatefulWidget {
  const ZeroTierFlutterApp({super.key});

  @override
  ConsumerState<ZeroTierFlutterApp> createState() => _ZeroTierFlutterAppState();
}

class _ZeroTierFlutterAppState extends ConsumerState<ZeroTierFlutterApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  static const _accent = MethodChannel('com.zerotier.one.flutter/accent');
  late final AppLifecycleListener _lifecycleListener;
  Timer? _refresh;
  int _generation = 0;
  void _scheduleRefresh() {
    _refresh?.cancel();
    _refresh = Timer(const Duration(milliseconds: 120), _loadSystemDynamicSeed);
  }

  @override
  void initState() {
    super.initState();
    unawaited(_loadSystemDynamicSeed());

    _accent.setMethodCallHandler((call) async {
      if (call.method == 'changed') _scheduleRefresh();
    });
    _lifecycleListener = AppLifecycleListener(
      onResume: _scheduleRefresh,
      onExitRequested: !isDesktopPlatform
          ? null
          : () async {
              final desktop = ref.read(desktopSystemBridgeProvider);
              if (desktop == null) return AppExitResponse.exit;
              // macOS window close is handled by WindowListener. Cmd-Q quits.
              if (Platform.isMacOS) {
                await desktop.requestCleanExit();
                return AppExitResponse.exit;
              }
              await desktop.requestWindowClose();
              return AppExitResponse.cancel;
            },
    );
  }

  @override
  void dispose() {
    _accent.setMethodCallHandler(null);
    _refresh?.cancel();
    _lifecycleListener.dispose();
    super.dispose();
  }

  Future<void> _loadSystemDynamicSeed() async {
    final generation = ++_generation;
    try {
      final seed = Platform.isAndroid || Platform.isMacOS
          ? await _accent.invokeMethod<int>('getAccent')
          : (await DynamicColorPlugin.getAccentColor())?.toARGB32();
      if (mounted && generation == _generation) {
        ref
            .read(systemDynamicSeedProvider.notifier)
            .setSeed(seed == null ? null : Color(seed | 0xff000000));
      }
    } catch (_) {
      // Retain the last known seed if the platform service is unavailable.
    }
  }

  @override
  Widget build(BuildContext context) {
    final persisted = ref.watch(persistedStateProvider);
    final runtime = ref.watch(runtimeSnapshotProvider);
    final locale = ref.watch(appLocaleProvider);
    final systemSeed = ref.watch(systemDynamicSeedProvider);
    final appearance = persisted.settings.appearance;
    final styleEngine = UiStyleRegistry.resolve(appearance.uiStyle);

    final desktop = ref.read(desktopSystemBridgeProvider);
    if (desktop != null) {
      unawaited(desktop.syncTray(runtime: runtime, state: persisted));
    }

    return styleEngine.buildAppRoot(
      appearance: appearance,
      systemDynamicSeed: systemSeed,
      locale: locale,
      navigatorKey: _navigatorKey,
      isDesktop: isDesktopPlatform,
      builder: (context, child) {
        final content = _BannerBridge(child: child ?? const SizedBox.shrink());
        if (!Platform.isWindows) return content;
        return Column(
          children: [
            WindowsTitleBar(onClose: () => desktop?.requestWindowClose()),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(size: constraints.biggest),
                  child: content,
                ),
              ),
            ),
          ],
        );
      },
      home: isDesktopPlatform
          ? const DesktopHomeShell()
          : const MobileHomeShell(),
    );
  }
}

class _BannerBridge extends ConsumerWidget {
  const _BannerBridge({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<({int id, String text})?>(appBannerMessageProvider, (
      prev,
      next,
    ) {
      if (next == null || next.id == prev?.id) return;
      BannerHost.maybeOf(context)?.show(next.text);
    });
    return child;
  }
}
