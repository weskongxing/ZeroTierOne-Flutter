import 'package:flutter/widgets.dart';
import 'package:prism_ui/icons/icons.dart';
import 'package:prism_ui/prism_ui.dart';
import 'package:qr/qr.dart';

import '../../l10n/app_localizations.dart';

/// Shows an iOS / FlClash style Liquid Glass notification banner.
void showAppBanner(
  BuildContext context,
  String text, {
  BannerLevel level = BannerLevel.info,
}) {
  BannerHost.maybeOf(context)?.show(text, level: level);
}

/// Page scaffold powered by prism_ui's [PrismScaffold] and [ScaffoldBar],
/// automatically applying Liquid Glass styling to app bar action buttons
/// whenever [LiquidGlassScope] is enabled.
class AppPageScaffold extends StatelessWidget {
  const AppPageScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.showBack = false,
    this.onBack,
    this.header,
    required this.body,
  });

  final String title;
  final String? subtitle;
  final List<IconButtonData> actions;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? header;
  final Widget body;

  static final _noChange = Listenable.merge(const []);
  static final _notLoading = ValueNotifier<bool>(false);

  Widget _buildLeading(BuildContext context) {
    final handler = onBack ?? () => Navigator.maybePop(context);
    return Center(
      child: BarItemPresence(
        child: ElasticPress(
          child: AppBarActionButton(
            data: IconButtonData(
              glyph: Glyphs.backFor(Theme.of(context).platform),
              tooltip: UiLocalizations.of(context).back,
              onPressed: handler,
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildActionWidgets() {
    if (actions.isEmpty) return const [];
    if (actions.length == 1) {
      return genActions([
        ElasticPress(child: AppBarActionButton(data: actions.first)),
      ], edge: AppBarActionEdge.container);
    }
    return genActions([
      TonalButtonGroup(
        children: [for (final data in actions) AppBarActionButton(data: data)],
      ),
    ], edge: AppBarActionEdge.container);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final hasBack =
        showBack ||
        onBack != null ||
        (ModalRoute.of(context)?.impliesAppBarDismissal == true);
    final isCompact = ViewScope.isMobileOf(context);
    final sub = subtitle;
    final bar = ScaffoldBar(
      isCompact: false,
      listenable: _noChange,
      loading: _notLoading,
      builder: (context) => TonalButtonTheme(
        glass: LiquidGlassScope.of(context),
        child: AppBar(
          leading: hasBack ? _buildLeading(context) : null,
          title: BarItemPresence.title(
            child: sub == null || sub.isEmpty
                ? Text(title, maxLines: 1, overflow: TextOverflow.ellipsis)
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.caption1
                            .of(context)
                            .copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
          ),
          actions: _buildActionWidgets(),
          titleSpacing: hasBack ? 4 : appBarActionInset(context, isCompact),
        ),
      ),
    );

    return PrismScaffold(
      bar: bar,
      headerBuilder: header == null ? null : (_) => header,
      body: body,
    );
  }
}

/// Surface-aware rounded card following FlClash's [SurfaceLevel] hierarchy.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onPressed,
    this.padding = const EdgeInsets.all(16),
    this.highlightBorder = false,
    this.borderColor,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final EdgeInsetsGeometry padding;
  final bool highlightBorder;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final level = context.raisedSurfaceLevel;
    final border = highlightBorder
        ? BorderSide(
            color: borderColor ?? colorScheme.primary.withValues(alpha: 0.55),
            width: 1.5,
          )
        : BorderSide.none;

    Widget inner = SurfaceScope(
      level: level,
      child: Padding(padding: padding, child: child),
    );

    if (onPressed != null) {
      return DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(shape: AppShape.xl.copyWith(side: border)),
        child: PressSurface(
          fill: level.colorOf(colorScheme),
          shape: AppShape.xl,
          onPressed: onPressed,
          child: inner,
        ),
      );
    }

    return Container(
      decoration: ShapeDecoration(
        color: level.colorOf(colorScheme),
        shape: AppShape.xl.copyWith(side: border),
      ),
      child: inner,
    );
  }
}

/// Grouped section matching ZeroTierOne-MD3E's `SplicedColumnGroup` and
/// FlClash's grouped inset cards with hairline row separators.
class AppGroupedSection extends StatelessWidget {
  const AppGroupedSection({
    super.key,
    this.title,
    this.titleGlyph,
    this.trailing,
    required this.children,
  });

  final String? title;
  final Glyph? titleGlyph;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final level = context.raisedSurfaceLevel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null && title!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
            child: Row(
              children: [
                if (titleGlyph != null) ...[
                  GlyphIcon(titleGlyph!, size: 18, color: colorScheme.primary),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    title!,
                    style: AppTextStyle.subheadline
                        .of(context, emphasized: true)
                        .copyWith(color: colorScheme.primary),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ClipRSuperellipse(
          borderRadius: const BorderRadius.all(Radius.circular(AppCorner.xl)),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: level.colorOf(colorScheme),
              shape: AppShape.xl,
            ),
            child: SurfaceScope(
              level: level,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          height: 0.75,
                          color: colorScheme.onSurface.withValues(alpha: 0.10),
                        ),
                      ),
                    children[i],
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class AppSwitchRow extends StatelessWidget {
  const AppSwitchRow({
    super.key,
    required this.title,
    this.description,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String? description;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return PressSurface(
      fill: Colors.transparent,
      shape: AppShape.none,
      rippleOnDown: true,
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      child: ListRow(
        title: Text(title),
        subtitle: description == null ? null : Text(description!),
        trailing: Switch(value: value, onChanged: onChanged),
      ),
    );
  }
}

class AppActionRow extends StatelessWidget {
  const AppActionRow({
    super.key,
    required this.title,
    this.description,
    this.trailing,
    this.onTap,
    this.showChevron = false,
    this.danger = false,
  });

  final String title;
  final String? description;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return PressSurface(
      fill: Colors.transparent,
      shape: AppShape.none,
      rippleOnDown: true,
      onPressed: onTap,
      child: ListRow(
        title: Text(
          title,
          style: danger ? TextStyle(color: colorScheme.destructive) : null,
        ),
        subtitle: description == null ? null : Text(description!),
        trailing:
            trailing ??
            (showChevron
                ? const GlyphIcon(Glyphs.chevronForward, size: 18)
                : null),
      ),
    );
  }
}

/// Option picker row that opens a Liquid Glass [PopupMenu] anchored to the value.
class AppOptionRow<T> extends StatelessWidget {
  const AppOptionRow({
    super.key,
    required this.title,
    this.description,
    required this.value,
    required this.options,
    required this.labelBuilder,
    required this.onChanged,
  });

  final String title;
  final String? description;
  final T value;
  final List<T> options;
  final String Function(T value) labelBuilder;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return PopupAnchor(
      placement: PopupPlacement.overAnchorEnd,
      bare: true,
      triggerBuilder: (open, target) => PressSurface(
        fill: Colors.transparent,
        shape: AppShape.none,
        rippleOnDown: true,
        onPressed: open,
        child: ListRow(
          title: Text(title),
          subtitle: description == null ? null : Text(description!),
          padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
          trailing: target,
        ),
      ),
      targetBuilder: (_) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: ShapeDecoration(
          color: colorScheme.onSurface.withValues(alpha: 0.055),
          shape: AppShape.full,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: Text(
                  labelBuilder(value),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.subheadline
                      .of(context)
                      .copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ),
            ),
            const SizedBox(width: 4),
            GlyphIcon(
              Glyphs.picker,
              size: 16,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
      popupBuilder: (_) => PopupMenu(
        items: [
          for (final opt in options)
            PopupMenuItem(
              label: labelBuilder(opt),
              checked: opt == value,
              onPressed: () => onChanged(opt),
            ),
        ],
      ),
    );
  }
}

class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.glyph,
  });

  final String label;
  final VoidCallback? onPressed;
  final Glyph? glyph;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: ButtonStyle.from(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: AppShape.full,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (glyph != null) ...[
            GlyphIcon(glyph!, size: 18),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.glyph,
    this.danger = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Glyph? glyph;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final fill = danger
        ? colorScheme.errorContainer
        : context.raisedSurfaceLevel.colorOf(colorScheme);
    final fg = danger ? colorScheme.onErrorContainer : colorScheme.onSurface;
    return FilledButton(
      onPressed: onPressed,
      style: ButtonStyle.from(
        backgroundColor: fill,
        foregroundColor: fg,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: AppShape.full,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (glyph != null) ...[
            GlyphIcon(glyph!, size: 18, color: fg),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

class AppActionChip extends StatelessWidget {
  const AppActionChip({
    super.key,
    required this.label,
    required this.onPressed,
    this.glyph,
    this.selected = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Glyph? glyph;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final bg = selected
        ? colorScheme.primary
        : context.raisedSurfaceLevel.colorOf(colorScheme);
    final fg = selected ? colorScheme.onPrimary : colorScheme.onSurface;
    return PressSurface(
      fill: bg,
      shape: AppShape.full,
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (glyph != null) ...[
              GlyphIcon(glyph!, size: 15, color: fg),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: AppTextStyle.footnote
                  .of(context, emphasized: true)
                  .copyWith(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}

class AppInputField extends StatelessWidget {
  const AppInputField({
    super.key,
    required this.controller,
    this.label,
    this.hintText,
    this.errorText,
    this.onChanged,
    this.suffixIcon,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String? label;
  final String? hintText;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final fill = context.raisedSurfaceLevel.colorOf(colorScheme);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null && label!.isNotEmpty) ...[
          Text(
            label!,
            style: AppTextStyle.footnote
                .of(context, emphasized: true)
                .copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
        ],
        TextField(
          controller: controller,
          onChanged: onChanged,
          keyboardType: keyboardType,
          maxLines: 1,
          decoration: InputDecoration(
            hintText: hintText,
            errorText: errorText,
            filled: true,
            fillColor: fill,
            suffixIcon: suffixIcon,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({super.key, required this.message, this.glyph});

  final String message;
  final Glyph? glyph;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (glyph != null) ...[
            GlyphIcon(
              glyph!,
              size: 40,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyle.subheadline
                .of(context)
                .copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Shows a Liquid Glass confirmation [AlertDialog].
Future<bool> showAppConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmText,
  bool destructive = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final res = await showFloatingDialog<bool>(
    context: context,
    child: AlertDialog(
      title: title,
      destructive: destructive,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmText),
        ),
      ],
      child: Text(
        message,
        style: AppTextStyle.subheadline
            .of(context)
            .copyWith(color: context.colorScheme.onSurfaceVariant),
      ),
    ),
  );
  return res == true;
}

/// Seamless vector QR code renderer matching ZeroTierOne-MD3E's NetworkQrCodeCard.
class AppQrCodeBox extends StatelessWidget {
  const AppQrCodeBox({
    super.key,
    required this.data,
    this.size = 188,
    this.onTap,
  });

  final String data;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final qrCode = QrCode.fromData(
      data: data,
      errorCorrectLevel: QrErrorCorrectLevel.M,
    );
    final qrImage = QrImage(qrCode);
    final box = Container(
      padding: const EdgeInsets.all(16),
      decoration: const ShapeDecoration(
        color: Color(0xFFFFFFFF),
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _SeamlessQrPainter(qrImage)),
      ),
    );
    if (onTap == null) return box;
    return GestureDetector(onTap: onTap, child: box);
  }
}

class _SeamlessQrPainter extends CustomPainter {
  _SeamlessQrPainter(this.qrImage);

  final QrImage qrImage;

  @override
  void paint(Canvas canvas, Size size) {
    final count = qrImage.moduleCount;
    if (count <= 0) return;
    final cellW = size.width / count;
    final cellH = size.height / count;
    final paint = Paint()..color = const Color(0xFF000000);
    for (var y = 0; y < count; y++) {
      for (var x = 0; x < count; x++) {
        if (qrImage.isDark(y, x)) {
          canvas.drawRect(
            Rect.fromLTWH(x * cellW, y * cellH, cellW + 0.5, cellH + 0.5),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SeamlessQrPainter oldDelegate) =>
      oldDelegate.qrImage != qrImage;
}
