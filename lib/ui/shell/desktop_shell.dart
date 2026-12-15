import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../features/networks/networks_page.dart';
import '../../features/peers/peers_topology_page.dart';
import '../../features/settings/settings_page.dart';
import '../../l10n/app_localizations.dart';
import '../icons/app_glyphs.dart';
import 'compact_navigation.dart';

/// Desktop (Windows / macOS / Linux) shell with persistent collapsible
/// [NavigationSidebar] and master-detail split layout on the Networks tab.
class DesktopHomeShell extends ConsumerStatefulWidget {
  const DesktopHomeShell({super.key});

  @override
  ConsumerState<DesktopHomeShell> createState() => _DesktopHomeShellState();
}

class _DesktopHomeShellState extends ConsumerState<DesktopHomeShell> {
  int _selectedIndex = 0;
  bool _sidebarExpanded = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final canExpandInline = width >= 760;
    final destinations = <SidebarDestination>[
      SidebarDestination(glyph: AppGlyphs.networks, label: l10n.tabNetworks),
      SidebarDestination(glyph: AppGlyphs.peers, label: l10n.tabPeers),
      SidebarDestination(glyph: AppGlyphs.settings, label: l10n.tabSettings),
    ];

    final pages = const <Widget>[
      NetworksPage(isDesktopLayout: true, isDesktopPlatform: true),
      PeersTopologyPage(),
      SettingsPage(isDesktopPlatform: true),
    ];

    final content = IndexedStack(index: _selectedIndex, children: pages);
    void select(int i) => setState(() => _selectedIndex = i);
    if (width < 600) {
      return CompactNavigation(
        destinations: [
          for (final item in destinations) (item.glyph, item.label),
        ],
        selectedIndex: _selectedIndex,
        onSelected: select,
        body: content,
      );
    }
    return Surface(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: Row(
        children: [
          NavigationSidebar(
            destinations: destinations,
            selectedIndex: _selectedIndex,
            expanded: canExpandInline && _sidebarExpanded,
            onSelected: select,
            onToggle: canExpandInline
                ? () => setState(() => _sidebarExpanded = !_sidebarExpanded)
                : null,
          ),
          ColoredBox(
            color: context.colorScheme.onSurface.withValues(alpha: .12),
            child: const SizedBox(width: 1, height: double.infinity),
          ),
          Expanded(
            child: LiquidGlassHost(
              enabled: LiquidGlassScope.of(context),
              child: content,
            ),
          ),
        ],
      ),
    );
  }
}
