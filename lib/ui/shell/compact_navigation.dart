import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/icons/icons.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../providers/app_providers.dart';

/// The same dock and content insets for phones and narrow desktop windows.
class CompactNavigation extends ConsumerWidget {
  const CompactNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.body,
  });

  final List<(Glyph, String)> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget body;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final floating = ref.watch(
      persistedStateProvider.select(
        (s) => s.settings.appearance.floatingNavigationBar,
      ),
    );
    return Surface(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: BottomInsetScope(
                    inset: floating ? NavigationDock.insetOf(context) : 0,
                    child: MediaQuery.removePadding(
                      context: context,
                      removeBottom: true,
                      child: LiquidGlassHost(
                        enabled: LiquidGlassScope.of(context),
                        child: body,
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 0,
                  end: 0,
                  bottom: 0,
                  child: AnimatedVisibility.bottomNavigation(
                    visible: floating,
                    child: BarItemPresence.held(
                      child: MediaQuery.removePadding(
                        context: context,
                        removeTop: true,
                        removeLeft: true,
                        removeRight: true,
                        child: NavigationDock(
                          destinations: [
                            for (final (glyph, label) in destinations)
                              NavigationDockDestination(
                                glyph: glyph,
                                label: label,
                              ),
                          ],
                          selectedIndex: selectedIndex,
                          onSelected: onSelected,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          AnimatedVisibility.bottomNavigation(
            visible: !floating,
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              removeLeft: true,
              removeRight: true,
              child: NavigationBar(
                destinations: [
                  for (var i = 0; i < destinations.length; i++)
                    NavigationDestination(
                      icon: AnimatedGlyph(
                        glyph: destinations[i].$1,
                        filled: i == selectedIndex,
                      ),
                      label: destinations[i].$2,
                    ),
                ],
                selectedIndex: selectedIndex,
                onDestinationSelected: onSelected,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
