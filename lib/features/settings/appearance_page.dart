import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/icons/icons.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_providers.dart';
import '../../ui/icons/app_glyphs.dart';
import '../../ui/style/ui_style_engine.dart';
import '../../ui/widgets/app_widgets.dart';

part 'custom_color_page.dart';

class AppearancePage extends ConsumerWidget {
  const AppearancePage({super.key, required this.isDesktopPlatform});

  final bool isDesktopPlatform;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final appearance = ref.watch(
      persistedStateProvider.select((s) => s.settings.appearance),
    );
    final systemSeed = ref.watch(systemDynamicSeedProvider);
    final controller = ref.read(zeroTierControllerProvider);
    final styleEngine = UiStyleRegistry.resolve(appearance.uiStyle);

    final lightScheme = styleEngine.resolveColorScheme(
      appearance: appearance,
      brightness: Brightness.light,
      systemDynamicSeed: systemSeed,
    );
    final darkScheme = styleEngine.resolveColorScheme(
      appearance: appearance,
      brightness: Brightness.dark,
      systemDynamicSeed: systemSeed,
      pureBlackOverride: false,
    );
    final pureBlackScheme = styleEngine.resolveColorScheme(
      appearance: appearance,
      brightness: Brightness.dark,
      systemDynamicSeed: systemSeed,
      pureBlackOverride: true,
    );
    final currentScheme = context.colorScheme;
    final hasGlass = appearance.liquidGlassMode != LiquidGlassMode.none;

    return AppPageScaffold(
      title: l10n.appearance,
      showBack: true,
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.paddingOf(context).top + pageToolbarHeight + 8,
          16,
          MediaQuery.paddingOf(context).bottom + 32,
        ),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: SizedBox(
                width: 140,
                height: 264,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: _MiniScreen(
                    colorScheme: currentScheme,
                    floatingBar: appearance.floatingNavigationBar,
                    liquidGlass: hasGlass,
                    ultraRim:
                        appearance.liquidGlassMode == LiquidGlassMode.ultra,
                    desktop:
                        isDesktopPlatform && !ViewScope.isMobileOf(context),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Extensible UI Style Selector (currently Material You, ready for future styles)
          AppGroupedSection(
            title: l10n.uiStyleTitle,
            titleGlyph: AppGlyphs.style,
            children: [
              AppOptionRow<UiStyleId>(
                title: l10n.uiStyleTitle,
                value: appearance.uiStyle,
                options: UiStyleRegistry.availableStyles
                    .map((e) => e.id)
                    .toList(growable: false),
                labelBuilder: (id) =>
                    UiStyleRegistry.resolve(id).displayName(l10n),
                onChanged: (id) =>
                    controller.updateAppearance((a) => a.copyWith(uiStyle: id)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _PreviewChoiceSection<ThemeMode>(
            title: l10n.themeMode,
            glyph: AppGlyphs.sun,
            value: appearance.themeMode,
            choices: [
              _PreviewOption(
                value: ThemeMode.system,
                label: l10n.themeAuto,
                preview: _MiniSplitScreen(
                  light: _MiniScreen(
                    colorScheme: lightScheme,
                    floatingBar: appearance.floatingNavigationBar,
                    liquidGlass: hasGlass,
                  ),
                  dark: _MiniScreen(
                    colorScheme: appearance.pureBlack
                        ? pureBlackScheme
                        : darkScheme,
                    floatingBar: appearance.floatingNavigationBar,
                    liquidGlass: hasGlass,
                  ),
                ),
              ),
              _PreviewOption(
                value: ThemeMode.light,
                label: l10n.themeLight,
                preview: _MiniScreen(
                  colorScheme: lightScheme,
                  floatingBar: appearance.floatingNavigationBar,
                  liquidGlass: hasGlass,
                ),
              ),
              _PreviewOption(
                value: ThemeMode.dark,
                label: l10n.themeDark,
                preview: _MiniScreen(
                  colorScheme: appearance.pureBlack
                      ? pureBlackScheme
                      : darkScheme,
                  floatingBar: appearance.floatingNavigationBar,
                  liquidGlass: hasGlass,
                ),
              ),
            ],
            onChanged: (mode) =>
                controller.updateAppearance((a) => a.copyWith(themeMode: mode)),
          ),
          const SizedBox(height: 16),
          _PreviewChoiceSection<bool>(
            title: l10n.pureBlackMode,
            glyph: AppGlyphs.pureBlack,
            value: appearance.pureBlack,
            choices: [
              _PreviewOption(
                value: false,
                label: l10n.standard,
                preview: _MiniScreen(
                  colorScheme: darkScheme,
                  floatingBar: appearance.floatingNavigationBar,
                  liquidGlass: hasGlass,
                ),
              ),
              _PreviewOption(
                value: true,
                label: l10n.pureBlack,
                preview: _MiniScreen(
                  colorScheme: pureBlackScheme,
                  floatingBar: appearance.floatingNavigationBar,
                  liquidGlass: hasGlass,
                ),
              ),
            ],
            onChanged: (pure) =>
                controller.updateAppearance((a) => a.copyWith(pureBlack: pure)),
          ),
          const SizedBox(height: 16),
          _ThemeColorSection(
            appearance: appearance,
            systemSeed: systemSeed ?? kFallbackMaterialSeed,
            onSelectColor: (color) => controller.updateAppearance(
              (a) => a.copyWith(primaryColor: color),
            ),
            onAddColor: (color) => controller.updateAppearance(
              (a) => a.copyWith(
                primaryColors: a.primaryColors.contains(color)
                    ? a.primaryColors
                    : [...a.primaryColors, color],
                primaryColor: color,
              ),
            ),
            onSelectColorStyle: (style) => controller.updateAppearance(
              (a) => a.copyWith(colorStyle: style),
            ),
            onReset: () => controller.updateAppearance(
              (a) => a.copyWith(
                primaryColor: null,
                primaryColors: kDefaultSeedColors,
                colorStyle: ColorStyle.vivid,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _PreviewChoiceSection<bool>(
            title: l10n.navigationBarStyle,
            glyph: AppGlyphs.layers,
            value: appearance.floatingNavigationBar,
            choices: [
              _PreviewOption(
                value: true,
                label: l10n.floating,
                preview: _MiniScreen(
                  colorScheme: currentScheme,
                  floatingBar: true,
                  liquidGlass: hasGlass,
                ),
              ),
              _PreviewOption(
                value: false,
                label: l10n.docked,
                preview: _MiniScreen(
                  colorScheme: currentScheme,
                  floatingBar: false,
                  liquidGlass: false,
                ),
              ),
            ],
            onChanged: (floating) => controller.updateAppearance(
              (a) => a.copyWith(floatingNavigationBar: floating),
            ),
          ),
          if (!isDesktopPlatform &&
              defaultTargetPlatform == TargetPlatform.android) ...[
            const SizedBox(height: 16),
            AppCard(
              padding: EdgeInsets.zero,
              child: AppSwitchRow(
                title: l10n.predictiveBack,
                value: appearance.predictiveBack,
                onChanged: (enabled) => controller.updateAppearance(
                  (a) => a.copyWith(predictiveBack: enabled),
                ),
              ),
            ),
          ],
          if (!isDesktopPlatform) ...[
            const SizedBox(height: 16),
            _PreviewChoiceSection<TabSwitchAnimation>(
              title: l10n.tabAnimation,
              glyph: AppGlyphs.motion,
              value: appearance.tabAnimation,
              choices: [
                _PreviewOption(
                  value: TabSwitchAnimation.slide,
                  label: l10n.slide,
                  preview: _MiniScreen(
                    colorScheme: currentScheme,
                    floatingBar: appearance.floatingNavigationBar,
                    liquidGlass: hasGlass,
                    selectedTab: 1,
                  ),
                ),
                _PreviewOption(
                  value: TabSwitchAnimation.fade,
                  label: l10n.fade,
                  preview: _MiniScreen(
                    colorScheme: currentScheme,
                    floatingBar: appearance.floatingNavigationBar,
                    liquidGlass: hasGlass,
                    selectedTab: 2,
                  ),
                ),
              ],
              onChanged: (anim) => controller.updateAppearance(
                (a) => a.copyWith(tabAnimation: anim),
              ),
            ),
          ],
          const SizedBox(height: 16),
          _PreviewChoiceSection<LiquidGlassMode>(
            title: l10n.liquidGlass,
            glyph: AppGlyphs.liquidGlass,
            value: appearance.liquidGlassMode,
            choices: [
              _PreviewOption(
                value: LiquidGlassMode.none,
                label: l10n.none,
                preview: _MiniScreen(
                  colorScheme: currentScheme,
                  floatingBar: true,
                  liquidGlass: false,
                  selectedTab: 1,
                ),
              ),
              _PreviewOption(
                value: LiquidGlassMode.standard,
                label: l10n.standard,
                preview: _MiniScreen(
                  colorScheme: currentScheme,
                  floatingBar: true,
                  liquidGlass: true,
                  selectedTab: 1,
                ),
              ),
              _PreviewOption(
                value: LiquidGlassMode.ultra,
                label: l10n.ultra,
                preview: _MiniScreen(
                  colorScheme: currentScheme,
                  floatingBar: true,
                  liquidGlass: true,
                  ultraRim: true,
                  selectedTab: 1,
                ),
              ),
            ],
            onChanged: (mode) => controller.updateAppearance(
              (a) => a.copyWith(liquidGlassMode: mode),
            ),
          ),
          const SizedBox(height: 16),
          AppGroupedSection(
            title: l10n.fontScale,
            titleGlyph: AppGlyphs.textScale,
            children: [
              AppSwitchRow(
                title: l10n.fontScaleFollowSystem,
                value: appearance.fontScale == null,
                onChanged: (follow) => controller.updateAppearance(
                  (a) => a.copyWith(fontScale: follow ? null : 1.0),
                ),
              ),
              if (appearance.fontScale != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '80%',
                            style: AppTextStyle.caption1
                                .of(context)
                                .copyWith(
                                  color: currentScheme.onSurfaceVariant,
                                ),
                          ),
                          Text(
                            '${(appearance.fontScale! * 100).round()}%',
                            style: AppTextStyle.subheadline
                                .of(context, emphasized: true)
                                .copyWith(color: currentScheme.primary),
                          ),
                          Text(
                            '140%',
                            style: AppTextStyle.caption1
                                .of(context)
                                .copyWith(
                                  color: currentScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                      Slider(
                        value: appearance.fontScale!.clamp(0.8, 1.4),
                        min: 0.8,
                        max: 1.4,
                        divisions: 12,
                        onChanged: (v) => controller.updateAppearance(
                          (a) => a.copyWith(fontScale: v),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewOption<T> {
  const _PreviewOption({
    required this.value,
    required this.label,
    required this.preview,
  });

  final T value;
  final String label;
  final Widget preview;
}

class _PreviewChoiceSection<T> extends StatelessWidget {
  const _PreviewChoiceSection({
    required this.title,
    required this.glyph,
    required this.value,
    required this.choices,
    required this.onChanged,
  });

  final String title;
  final Glyph glyph;
  final T value;
  final List<_PreviewOption<T>> choices;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 8, 2, 16),
          child: Row(
            children: [
              GlyphIcon(glyph, size: 18, color: scheme.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyle.subheadline
                      .of(context, emphasized: true)
                      .copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
        ClipRSuperellipse(
          borderRadius: AppRadius.lg,
          child: AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final choice in choices) ...[
                  if (choice != choices.first)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 60,
                        end: 12,
                      ),
                      child: ColoredBox(
                        color: scheme.onSurface.withValues(alpha: 0.10),
                        child: const SizedBox(height: 0.75),
                      ),
                    ),
                  Semantics(
                    checked: choice.value == value,
                    inMutuallyExclusiveGroup: true,
                    child: PressSurface(
                      fill: Colors.transparent,
                      shape: AppShape.none,
                      rippleOnDown: true,
                      onPressed: () => onChanged(choice.value),
                      child: ListRow(
                        minHeight: 48,
                        minVerticalPadding: 8,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        horizontalTitleGap: 10,
                        leading: ClipRRect(
                          borderRadius: AppRadius.sm,
                          child: SizedBox(
                            width: 36,
                            height: 26,
                            child: choice.preview,
                          ),
                        ),
                        title: Text(choice.label),
                        trailing: choice.value == value
                            ? GlyphIcon(
                                Glyphs.check,
                                size: 20,
                                color: scheme.primary,
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniScreen extends StatelessWidget {
  const _MiniScreen({
    required this.colorScheme,
    required this.floatingBar,
    required this.liquidGlass,
    this.ultraRim = false,
    this.selectedTab = 0,
    this.desktop = false,
  });

  final ColorScheme colorScheme;
  final bool floatingBar;
  final bool liquidGlass;
  final bool ultraRim;
  final int selectedTab;

  final bool desktop;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _ScreenPainter(this));
}

/// The full preview and the compact swatches use the same palette and controls.
/// Coordinates are in a 140-wide design space, with fewer cards in a swatch.
class _ScreenPainter extends CustomPainter {
  const _ScreenPainter(this.screen);
  final _MiniScreen screen;

  @override
  void paint(Canvas canvas, Size size) {
    final scheme = screen.colorScheme;
    final page = SurfaceLevel.page.colorOf(scheme);
    final card = SurfaceLevel.card.colorOf(scheme);
    final block = SurfaceLevel.block.colorOf(scheme);
    final ink = scheme.onSurface.withValues(alpha: .72);
    final muted = scheme.onSurface.withValues(alpha: .32);
    final accent = scheme.primary;
    final compact = size.height < size.width;
    final h = compact ? 100.0 : 264.0;
    canvas.scale(size.width / 140, size.height / h);
    final paint = Paint();
    void box(
      double x,
      double y,
      double w,
      double height,
      Color color, [
      double radius = 8,
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, height),
          Radius.circular(radius),
        ),
        paint..color = color,
      );
    }

    void dot(double x, double y, double r, Color color) =>
        canvas.drawCircle(Offset(x, y), r, paint..color = color);

    box(0, 0, 140, h, page, 0);
    if (screen.desktop) {
      box(0, 0, 26, h, scheme.chromeSurface, 0);
      for (var i = 0; i < 4; i++) {
        dot(13, 24 + 24.0 * i, 4, i == 0 ? accent : muted);
      }
      canvas.translate(26, 0);
      canvas.scale(114 / 140, 1);
    }
    if (!compact) {
      box(10, 14, 49, 8, ink);
      dot(122, 17, 7, card);
      dot(122, 17, 2, muted);
      box(10, 30, 120, 44, card);
      box(17, 36, 21, 5, muted);
      dot(23, 51, 6, block);
      box(35, 46, 35, 6, ink);
      box(35, 55, 17, 4, muted);
      box(17, 64, 17, 5, muted);
      box(42, 64, 25, 5, muted);
      dot(108, 52, 13, accent);
      for (final x in [103.0, 110.0]) {
        box(x, 48, 2.5, 8, scheme.onPrimary);
      }
    }
    final y = compact ? 4.0 : 78.0;
    box(10, y, 120, 41, card);
    box(17, y + 6, 32, 5, muted);
    for (final x in [17.0, 72.0]) {
      box(x, y + 15, 51, 20, block);
      box(x + 4, y + 19, 17, 5, muted);
      final wave = Path()..moveTo(x, y + 29);
      for (var i = 0; i < 3; i++) {
        wave.relativeCubicTo(6, 8, 11, -8, 17, 0);
      }
      canvas.drawPath(
        wave,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = accent,
      );
    }
    box(10, y + 45, 120, 31, card);
    box(17, y + 51, 28, 5, muted);
    for (var i = 0; i < 3; i++) {
      final x = 17 + 36.0 * i;
      box(x, y + 60, 34, 11, i == 0 ? accent : block);
      dot(x + 17, y + 65.5, 2, i == 0 ? scheme.onPrimary : muted);
    }
    if (!compact) {
      box(10, 158, 120, 21, card);
      dot(23, 168, 6, accent);
      box(34, 165, 17, 6, muted);
      box(105, 163, 18, 10, accent);
      dot(118, 168, 4, scheme.onPrimary);
      for (final top in [183.0, 219.0, 255.0]) {
        box(10, top, 120, 32, card);
        box(17, top + 6, 26, 5, muted);
      }
    }
    if (screen.desktop) return;
    final floating = screen.floatingBar;
    final bar = Rect.fromLTWH(
      floating ? 10 : 0,
      h - (floating ? 32 : 22),
      floating ? 120 : 140,
      22,
    );
    final shape = RRect.fromRectAndRadius(
      bar,
      Radius.circular(floating ? 12 : 0),
    );
    final fill = SurfaceLevel.floatingOf(scheme).colorOf(scheme);
    canvas.drawRRect(
      shape,
      paint
        ..color = screen.liquidGlass
            ? fill.withValues(alpha: screen.ultraRim ? .52 : .8)
            : fill,
    );
    if (screen.liquidGlass) {
      canvas.drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = screen.ultraRim ? 2 : .8
          ..color = muted,
      );
    }
    for (var i = 0; i < 4; i++) {
      final x = bar.left + bar.width * (i + .5) / 4;
      final selected = i == screen.selectedTab;
      if (selected) box(x - 14, bar.top + 1, 28, 20, block, 12);
      dot(x, bar.top + 8, 3, selected ? accent : ink);
      box(x - 6, bar.top + 15, 12, 2.5, selected ? accent : muted);
    }
  }

  @override
  bool shouldRepaint(_ScreenPainter old) => old.screen != screen;
}

class _MiniSplitScreen extends StatelessWidget {
  const _MiniSplitScreen({required this.light, required this.dark});

  final Widget light;
  final Widget dark;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      dark,
      ClipPath(clipper: const _LightHalf(), child: light),
    ],
  );
}

class _LightHalf extends CustomClipper<Path> {
  const _LightHalf();
  @override
  Path getClip(Size size) => Path()
    ..lineTo(size.width * .6, 0)
    ..lineTo(size.width * .4, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(_LightHalf oldClipper) => false;
}

class _ThemeColorSection extends StatelessWidget {
  const _ThemeColorSection({
    required this.appearance,
    required this.systemSeed,
    required this.onSelectColor,
    required this.onAddColor,
    required this.onSelectColorStyle,
    required this.onReset,
  });

  final AppearanceSettings appearance;
  final Color systemSeed;
  final ValueChanged<int?> onSelectColor;
  final ValueChanged<int> onAddColor;
  final ValueChanged<ColorStyle> onSelectColorStyle;
  final VoidCallback onReset;

  Future<void> _showAddColorDialog(BuildContext context) async {
    final draft = _ColorDraft(appearance.primaryColor ?? systemSeed.toARGB32());
    final color = await showSnapSheet<int>(
      context,
      detents: const [0.9],
      builder: (_, scroll) => _CustomColorSheet(
        appearance: appearance,
        draft: draft,
        scroll: scroll,
      ),
    );
    if (context.mounted && color != null) onAddColor(color);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = context.colorScheme;
    final swatches = <int?>[null, ...appearance.primaryColors];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
          child: Row(
            children: [
              GlyphIcon(
                AppGlyphs.palette,
                size: 18,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.themeColor,
                  style: AppTextStyle.subheadline
                      .of(context, emphasized: true)
                      .copyWith(color: colorScheme.primary),
                ),
              ),
              if (appearance.primaryColor != null ||
                  appearance.colorStyle != ColorStyle.vivid)
                AppActionChip(label: l10n.reset, onPressed: onReset),
            ],
          ),
        ),
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final color in swatches)
                Semantics(
                  label: color == null ? l10n.systemAccent : _hex(color),
                  selected: appearance.primaryColor == color,
                  child: _ColorDot(
                    color: color == null ? systemSeed : Color(color),
                    isSystem: color == null,
                    selected: appearance.primaryColor == color,
                    onTap: () => onSelectColor(color),
                  ),
                ),
              PressSurface(
                key: const ValueKey("add-color"),
                fill: context.raisedSurfaceLevel.colorOf(colorScheme),
                shape: AppShape.circle,
                onPressed: () => _showAddColorDialog(context),
                child: SizedBox.square(
                  dimension: 40,
                  child: Center(
                    child: GlyphIcon(
                      AppGlyphs.add,
                      size: 18,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        AppGroupedSection(
          children: [
            AppOptionRow<ColorStyle>(
              title: l10n.colorStyle,
              value: appearance.colorStyle,
              options: ColorStyle.values,
              labelBuilder: (style) => switch (style) {
                ColorStyle.vivid => l10n.colorStyleVivid,
                ColorStyle.tinted => l10n.colorStyleTinted,
                ColorStyle.soft => l10n.colorStyleSoft,
                ColorStyle.monochrome => l10n.colorStyleMonochrome,
              },
              onChanged: onSelectColorStyle,
            ),
          ],
        ),
      ],
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.isSystem,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool isSystem;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final checkColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return PressSurface(
      fill: Colors.transparent,
      shape: AppShape.circle,
      onPressed: onTap,
      child: SizedBox.square(
        dimension: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (selected)
              Container(
                decoration: ShapeDecoration(
                  shape: AppShape.circle.copyWith(
                    side: BorderSide(color: color, width: 2.5),
                  ),
                ),
              ),
            Container(
              width: 30,
              height: 30,
              decoration: ShapeDecoration(color: color, shape: AppShape.circle),
              alignment: Alignment.center,
              child: selected
                  ? GlyphIcon(Glyphs.check, size: 16, color: checkColor)
                  : null,
            ),
            if (isSystem)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: ShapeDecoration(
                    color: SurfaceLevel.card.colorOf(context.colorScheme),
                    shape: AppShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: GlyphIcon(
                    AppGlyphs.eyedropper,
                    size: 11,
                    color: context.colorScheme.onSurface,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
