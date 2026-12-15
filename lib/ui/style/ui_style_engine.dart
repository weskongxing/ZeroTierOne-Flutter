import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../data/models.dart';
import '../../platform/desktop/windows_title_bar.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/app_ui_localizations.dart';

const Color kFallbackMaterialSeed = Color(0xFF386A20);

/// Abstract UI style engine contract.
///
/// Mirrors ZeroTierOne-MD3E's multi-engine architecture (`ComposeEngine`) while
/// currently shipping only [MaterialYouUiStyleEngine]. Adding a new UI style in
/// the future only requires adding an enum value to [UiStyleId], implementing
/// [UiStyleEngine], and registering it in [UiStyleRegistry].
abstract class UiStyleEngine {
  UiStyleId get id;

  String displayName(AppLocalizations l10n);

  ColorScheme resolveColorScheme({
    required AppearanceSettings appearance,
    required Brightness brightness,
    required Color? systemDynamicSeed,
    bool? pureBlackOverride,
  });

  ThemeData buildThemeData({
    required AppearanceSettings appearance,
    required Brightness brightness,
    required Color? systemDynamicSeed,
  });

  Widget buildAppRoot({
    required AppearanceSettings appearance,
    required Color? systemDynamicSeed,
    required Locale? locale,
    required GlobalKey<NavigatorState> navigatorKey,
    required bool isDesktop,
    required TransitionBuilder builder,
    required Widget home,
  });
}

class UiStyleRegistry {
  static final Map<UiStyleId, UiStyleEngine> _engines = {
    UiStyleId.materialYou: const MaterialYouUiStyleEngine(),
  };

  static List<UiStyleEngine> get availableStyles =>
      _engines.values.toList(growable: false);

  static UiStyleEngine resolve(UiStyleId id) =>
      _engines[id] ?? _engines[UiStyleId.materialYou]!;

  /// Hook for registering additional UI style engines at startup.
  static void register(UiStyleEngine engine) {
    _engines[engine.id] = engine;
  }
}

class UiStyleScope extends InheritedWidget {
  const UiStyleScope({super.key, required this.engine, required super.child});

  final UiStyleEngine engine;

  static UiStyleEngine of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UiStyleScope>()?.engine ??
      UiStyleRegistry.resolve(UiStyleId.materialYou);

  @override
  bool updateShouldNotify(UiStyleScope oldWidget) =>
      engine.id != oldWidget.engine.id;
}

/// Default Material You style engine integrated with FlClash's `prism_ui`
/// Liquid Glass shaders, floating NavigationDock, LensGlass Switch/Slider,
/// glass top-bar buttons, menus, dialogs, and notification banners.
class MaterialYouUiStyleEngine implements UiStyleEngine {
  const MaterialYouUiStyleEngine();

  @override
  UiStyleId get id => UiStyleId.materialYou;

  @override
  String displayName(AppLocalizations l10n) => l10n.uiStyleMaterialYou;

  @override
  ColorScheme resolveColorScheme({
    required AppearanceSettings appearance,
    required Brightness brightness,
    required Color? systemDynamicSeed,
    bool? pureBlackOverride,
  }) {
    final seed = appearance.primaryColor != null
        ? Color(appearance.primaryColor!)
        : (systemDynamicSeed ?? kFallbackMaterialSeed);
    final base = seededColorScheme(
      seedColor: seed,
      brightness: brightness,
      style: appearance.colorStyle,
    );
    final pureBlack = pureBlackOverride ?? appearance.pureBlack;
    return base.toPureBlack(pureBlack);
  }

  @override
  ThemeData buildThemeData({
    required AppearanceSettings appearance,
    required Brightness brightness,
    required Color? systemDynamicSeed,
  }) {
    final scheme = resolveColorScheme(
      appearance: appearance,
      brightness: brightness,
      systemDynamicSeed: systemDynamicSeed,
    );
    return ThemeData(
      colorScheme: scheme,
      platform: defaultTargetPlatform,
      fontFamilyFallback: defaultTargetPlatform == TargetPlatform.windows
          ? const [
              'Microsoft YaHei UI',
              'Microsoft JhengHei UI',
              'Segoe UI Emoji',
            ]
          : null,
      elevatedColorScheme: brightness == Brightness.dark
          ? scheme.elevated
          : null,
    );
  }

  @override
  Widget buildAppRoot({
    required AppearanceSettings appearance,
    required Color? systemDynamicSeed,
    required Locale? locale,
    required GlobalKey<NavigatorState> navigatorKey,
    required bool isDesktop,
    required TransitionBuilder builder,
    required Widget home,
  }) {
    final lightTheme = buildThemeData(
      appearance: appearance,
      brightness: Brightness.light,
      systemDynamicSeed: systemDynamicSeed,
    );
    final darkTheme = buildThemeData(
      appearance: appearance,
      brightness: Brightness.dark,
      systemDynamicSeed: systemDynamicSeed,
    );
    final glassQuality = switch (appearance.liquidGlassMode) {
      LiquidGlassMode.none => null,
      LiquidGlassMode.standard => LiquidGlassQuality.standard,
      LiquidGlassMode.ultra => LiquidGlassQuality.ultra,
    };

    return UiStyleScope(
      engine: this,
      child: PrismApp(
        debugShowCheckedModeBanner: false,
        navigatorKey: navigatorKey,
        title: 'ZeroTier One',
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          AppUiLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        themeMode: appearance.themeMode,
        theme: lightTheme,
        darkTheme: darkTheme,
        textScale: appearance.fontScale,
        minTextScale: 0.8,
        maxTextScale: 1.4,
        liquidGlass: glassQuality,
        stackedBanners: isDesktop,
        bannerTopInset: defaultTargetPlatform == TargetPlatform.windows
            ? WindowsTitleBar.barHeight + 8
            : 8,
        predictiveBack:
            defaultTargetPlatform == TargetPlatform.android &&
            appearance.predictiveBack,
        builder: (context, child) {
          final size = MediaQuery.sizeOf(context);
          final isMobile = size.width < 600;
          final brightness = Theme.brightnessOf(context);
          final iconBrightness = brightness == Brightness.light
              ? Brightness.dark
              : Brightness.light;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: iconBrightness,
              systemNavigationBarColor: Colors.transparent,
              systemNavigationBarDividerColor: Colors.transparent,
              systemNavigationBarIconBrightness: iconBrightness,
            ),
            sized: false,
            child: ViewScope(
              size: size,
              isMobile: isMobile,
              child: builder(context, child),
            ),
          );
        },
        home: home,
      ),
    );
  }
}
