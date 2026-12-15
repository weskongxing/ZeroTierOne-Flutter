part of 'appearance_page.dart';

String _hex(int color) =>
    '#${(color & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}';

// Lives across the side/bottom sheet transition, without sharing controllers
// between the incoming and outgoing sheets.
class _ColorDraft {
  _ColorDraft(int initial) : color = Color(initial), text = _hex(initial);
  Color color;
  String text;
  late HSVColor hsv = HSVColor.fromColor(color);
  int tab = 0;
  bool valid = true;
}

class _CustomColorSheet extends StatefulWidget {
  const _CustomColorSheet({
    required this.draft,
    required this.appearance,
    required this.scroll,
  });
  final _ColorDraft draft;
  final AppearanceSettings appearance;
  final ScrollController? scroll;

  @override
  State<_CustomColorSheet> createState() => _CustomColorSheetState();
}

class _CustomColorSheetState extends State<_CustomColorSheet> {
  _ColorDraft get draft => widget.draft;
  late final _text = TextEditingController(text: draft.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _select(Color color, {HSVColor? hsv, bool typed = false}) {
    setState(() {
      draft.color = color;
      draft.hsv = hsv ?? HSVColor.fromColor(color);
      draft.valid = true;
      if (!typed) _text.text = draft.text = _hex(color.toARGB32());
    });
  }

  void _changeHex(String value) {
    draft.text = value;
    final hex = value.trim();
    if (!RegExp(r'^#?[0-9a-fA-F]{6}$').hasMatch(hex)) {
      setState(() => draft.valid = false);
      return;
    }
    _select(
      Color(0xff000000 | int.parse(hex.replaceFirst('#', ''), radix: 16)),
      typed: true,
    );
  }

  Widget _preview(Brightness brightness) {
    final appearance = widget.appearance;
    final scheme = UiStyleRegistry.resolve(appearance.uiStyle)
        .resolveColorScheme(
          appearance: appearance.copyWith(primaryColor: draft.color.toARGB32()),
          brightness: brightness,
          systemDynamicSeed: null,
        );
    return ClipRRect(
      borderRadius: AppRadius.md,
      child: SizedBox(
        width: 64,
        height: 86,
        child: _MiniScreen(
          colorScheme: scheme,
          floatingBar: appearance.floatingNavigationBar,
          liquidGlass: appearance.liquidGlassMode != LiquidGlassMode.none,
        ),
      ),
    );
  }

  Widget _spectrum() {
    final hue = HSVColor.fromAHSV(1, draft.hsv.hue, 1, 1).toColor();
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1.45,
          child: LayoutBuilder(
            builder: (context, c) {
              void pick(Offset pos) {
                final hsv = draft.hsv
                    .withSaturation((pos.dx / c.maxWidth).clamp(0.0, 1.0))
                    .withValue(1 - (pos.dy / c.maxHeight).clamp(0.0, 1.0));
                _select(hsv.toColor(), hsv: hsv);
              }

              return GestureDetector(
                onTapDown: (d) => pick(d.localPosition),
                onPanUpdate: (d) => pick(d.localPosition),
                child: ClipRRect(
                  borderRadius: AppRadius.md,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [Colors.white, hue]),
                        ),
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x00000000), Color(0xff000000)],
                          ),
                        ),
                      ),
                      Positioned(
                        left: (draft.hsv.saturation * c.maxWidth - 9).clamp(
                          0.0,
                          c.maxWidth - 18,
                        ),
                        top: ((1 - draft.hsv.value) * c.maxHeight - 9).clamp(
                          0.0,
                          c.maxHeight - 18,
                        ),
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: draft.color,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: const [
                              BoxShadow(color: Colors.black, blurRadius: 2),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 12,
          decoration: BoxDecoration(
            borderRadius: AppRadius.sm,
            gradient: LinearGradient(
              colors: [
                for (var i = 0; i <= 6; i++)
                  HSVColor.fromAHSV(1, i * 60.0, 1, 1).toColor(),
              ],
            ),
          ),
        ),
        Slider(
          value: draft.hsv.hue,
          max: 360,
          onChanged: (v) {
            final hsv = draft.hsv.withHue(v);
            _select(hsv.toColor(), hsv: hsv);
          },
        ),
      ],
    );
  }

  Widget _sliders() {
    final strings = AppLocalizations.of(context);
    final hsv = draft.hsv;
    final scheme = context.colorScheme;
    Widget channel(
      String label,
      double fraction,
      String display,
      List<Color> colors,
      HSVColor Function(double) update,
    ) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyle.callout
                      .of(context, emphasized: true)
                      .copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
              Text(
                display,
                style: AppTextStyle.subheadline
                    .of(context)
                    .copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          Slider(
            value: fraction,
            shape: _ColorTrack(colors),
            onChanged: (v) {
              final next = update(v);
              _select(next.toColor(), hsv: next);
            },
          ),
        ],
      );
    }

    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 8),
      child: Column(
        children: [
          channel(strings.colorHue, hsv.hue / 360, '${hsv.hue.round()}°', [
            for (var i = 0; i <= 6; i++)
              HSVColor.fromAHSV(1, i * 60.0, 1, 1).toColor(),
          ], (v) => hsv.withHue(v * 360)),
          const SizedBox(height: 12),
          channel(
            strings.colorSaturation,
            hsv.saturation,
            '${(hsv.saturation * 100).round()}%',
            [hsv.withSaturation(0).toColor(), hsv.withSaturation(1).toColor()],
            hsv.withSaturation,
          ),
          const SizedBox(height: 12),
          channel(
            strings.colorBrightness,
            hsv.value,
            '${(hsv.value * 100).round()}%',
            [Colors.black, hsv.withValue(1).toColor()],
            hsv.withValue,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bottom = widget.scroll != null;
    final scheme = context.colorScheme;
    Widget action(
      String key,
      Glyph glyph,
      String label,
      VoidCallback? handler,
    ) => Semantics(
      label: label,
      button: true,
      child: PressSurface(
        key: ValueKey(key),
        fill: scheme.onSurface.withValues(alpha: .08),
        shape: AppShape.circle,
        onPressed: handler,
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: GlyphIcon(
              glyph,
              size: 20,
              color: handler == null
                  ? scheme.onSurface.withValues(alpha: .35)
                  : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
    return Column(
      children: [
        if (bottom) const SheetDragHandle(),
        Padding(
          padding: EdgeInsets.fromLTRB(14, bottom ? 2 : 14, 14, 12),
          child: Row(
            children: [
              action(
                'cancel-color',
                Glyphs.close,
                l.cancel,
                () => Navigator.pop(context),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l.customColorTitle,
                  textAlign: bottom ? TextAlign.center : TextAlign.start,
                  style: (bottom ? AppTextStyle.headline : AppTextStyle.title2)
                      .of(context, emphasized: true),
                ),
              ),
              const SizedBox(width: 12),
              action(
                'save-color',
                Glyphs.check,
                l.add,
                draft.valid
                    ? () => Navigator.pop(context, draft.color.toARGB32())
                    : null,
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            controller: widget.scroll,
            padding: EdgeInsets.fromLTRB(
              14,
              0,
              14,
              24 +
                  MediaQuery.viewInsetsOf(context).bottom +
                  MediaQuery.paddingOf(context).bottom,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 532),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          _preview(Brightness.light),
                          const SizedBox(width: 6),
                          _preview(Brightness.dark),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledInputTheme(
                              child: AppInputField(
                                controller: _text,
                                hintText: '#RRGGBB',
                                onChanged: _changeHex,
                                errorText: draft.valid ? null : '#RRGGBB',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SegmentedControl<int>(
                      segments: [
                        (0, l.colorGrid),
                        (1, l.colorSpectrum),
                        (2, l.colorSliders),
                      ],
                      value: draft.tab,
                      onChanged: (v) => setState(() => draft.tab = v),
                    ),
                    const SizedBox(height: 16),
                    if (draft.tab == 0)
                      ClipRRect(
                        borderRadius: AppRadius.sm,
                        child: GridView.count(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          primary: false,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 12,
                          children: [
                            for (final color in _swatches)
                              Semantics(
                                label: _hex(color.toARGB32()),
                                button: true,
                                selected: color == draft.color,
                                child: GestureDetector(
                                  onTap: () => _select(color),
                                  child: ColoredBox(
                                    color: color,
                                    child: color == draft.color
                                        ? Center(
                                            child: GlyphIcon(
                                              Glyphs.check,
                                              size: 18,
                                              color:
                                                  color.computeLuminance() > .4
                                                  ? Colors.black
                                                  : Colors.white,
                                            ),
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      )
                    else if (draft.tab == 1)
                      _spectrum()
                    else
                      _sliders(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static final _swatches = [
    for (var i = 0; i < 12; i++)
      Color.lerp(Colors.white, Colors.black, i / 11)!,
    for (final lightness in [.13, .20, .28, .36, .44, .52, .63, .75, .86])
      for (final hue in [193, 217, 250, 282, 316, 350, 15, 35, 49, 63, 90, 135])
        HSLColor.fromAHSL(1, hue.toDouble(), .94, lightness).toColor(),
  ];
}

class _ColorTrack extends SliderShape {
  const _ColorTrack(this.colors);
  final List<Color> colors;

  @override
  double get height => 46;
  @override
  double get thumbInset => 14;

  @override
  void paint(
    Canvas canvas,
    Size size, {
    required double value,
    required double activation,
    required bool enabled,
    required int? divisions,
    required TextDirection textDirection,
  }) {
    final rtl = textDirection == TextDirection.rtl;
    final y = size.height / 2;
    final track = Rect.fromLTWH(0, y - 10, size.width, 20);
    final gradient = LinearGradient(
      colors: rtl ? colors.reversed.toList() : colors,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(track, const Radius.circular(10)),
      Paint()..shader = gradient.createShader(track),
    );
    final center = Offset(
      thumbInset + (size.width - 2 * thumbInset) * (rtl ? 1 - value : value),
      y,
    );
    final radius = 14 + activation;
    canvas.drawShadow(
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
      Colors.black,
      3,
      false,
    );
    canvas.drawCircle(center, radius, Paint()..color = Colors.white);
    final index = value * (colors.length - 1);
    final fill = Color.lerp(
      colors[index.floor()],
      colors[index.ceil()],
      index - index.floor(),
    )!;
    canvas.drawCircle(center, radius - 3, Paint()..color = fill);
  }
}
