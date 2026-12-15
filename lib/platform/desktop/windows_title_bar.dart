import 'package:flutter/widgets.dart';
import 'package:prism_ui/icons/icons.dart';
import 'package:prism_ui/prism_ui.dart';
import 'package:window_manager/window_manager.dart';

import '../../l10n/app_localizations.dart';

class WindowsTitleBar extends StatefulWidget {
  const WindowsTitleBar({super.key, required this.onClose});

  static const double barHeight = 32;
  final VoidCallback onClose;

  @override
  State<WindowsTitleBar> createState() => _WindowsTitleBarState();
}

class _WindowsTitleBarState extends State<WindowsTitleBar> with WindowListener {
  bool _maximized = false;
  bool _pinned = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _sync();
  }

  Future<void> _sync() async {
    final maximized = await windowManager.isMaximized();
    final pinned = await windowManager.isAlwaysOnTop();
    if (!mounted) return;
    setState(() {
      _maximized = maximized;
      _pinned = pinned;
    });
  }

  @override
  void onWindowMaximize() => _sync();
  @override
  void onWindowUnmaximize() => _sync();

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final brightness = Theme.brightnessOf(context);
    final strings = AppLocalizations.of(context);
    return Container(
      height: WindowsTitleBar.barHeight,
      decoration: BoxDecoration(
        color: scheme.chromeSurface,
        border: Border(
          bottom: BorderSide(color: scheme.onSurface.withValues(alpha: .10)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Expanded(child: DragToMoveArea(child: SizedBox.expand())),
          Semantics(
            label: _pinned ? strings.unpinWindow : strings.pinWindow,
            toggled: _pinned,
            child: PressSurface(
              shape: AppShape.none,
              fill: _pinned
                  ? scheme.primary.withValues(alpha: .14)
                  : Colors.transparent,
              onPressed: () async {
                await windowManager.setAlwaysOnTop(!_pinned);
                await _sync();
              },
              child: SizedBox(
                width: 46,
                child: Center(
                  child: GlyphIcon(
                    Glyphs.pin,
                    size: 16,
                    color: _pinned ? scheme.primary : scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
          WindowCaptionButton.minimize(
            brightness: brightness,
            onPressed: windowManager.minimize,
          ),
          if (_maximized)
            WindowCaptionButton.unmaximize(
              brightness: brightness,
              onPressed: windowManager.unmaximize,
            )
          else
            WindowCaptionButton.maximize(
              brightness: brightness,
              onPressed: windowManager.maximize,
            ),
          WindowCaptionButton.close(
            brightness: brightness,
            onPressed: widget.onClose,
          ),
        ],
      ),
    );
  }
}
