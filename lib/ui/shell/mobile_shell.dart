import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/icons/icons.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../data/models.dart';
import '../../features/networks/networks_page.dart';
import '../../features/peers/peers_topology_page.dart';
import '../../features/settings/settings_page.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_providers.dart';
import '../icons/app_glyphs.dart';
import 'compact_navigation.dart';

/// Mobile (Android) shell featuring FlClash's Liquid Glass floating
/// [NavigationDock] and docked [NavigationBar] toggle, plus Slide/Fade tab
/// transitions and automatic wide-tablet sidebar adaptation.
class MobileHomeShell extends ConsumerStatefulWidget {
  const MobileHomeShell({super.key});

  @override
  ConsumerState<MobileHomeShell> createState() => _MobileHomeShellState();
}

class _MobileHomeShellState extends ConsumerState<MobileHomeShell> {
  int _selectedIndex = 0;
  bool _tabletRailExpanded = true;
  late final PageController _pageController = PageController(
    initialPage: _selectedIndex,
  );

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectTab(int index, TabSwitchAnimation animation) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    if (!_pageController.hasClients) return;
    if (animation == TabSwitchAnimation.fade) {
      _pageController.jumpToPage(index);
    } else {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final appearance = ref.watch(
      persistedStateProvider.select((s) => s.settings.appearance),
    );
    final isWideTablet = MediaQuery.sizeOf(context).width >= 600;
    final destinations = <(Glyph, String)>[
      (AppGlyphs.networks, l10n.tabNetworks),
      (AppGlyphs.peers, l10n.tabPeers),
      (AppGlyphs.settings, l10n.tabSettings),
    ];

    final pages = <Widget>[
      NetworksPage(isDesktopLayout: isWideTablet, isDesktopPlatform: false),
      const PeersTopologyPage(),
      const SettingsPage(isDesktopPlatform: false),
    ];

    Widget buildBody() {
      if (appearance.tabAnimation == TabSwitchAnimation.fade) {
        return IndexedStack(index: _selectedIndex, children: pages);
      }
      return PageView(
        controller: _pageController,
        onPageChanged: (index) {
          if (index != _selectedIndex) {
            setState(() => _selectedIndex = index);
          }
        },
        children: pages,
      );
    }

    if (isWideTablet) {
      return Surface(
        color: SurfaceLevel.page.colorOf(context.colorScheme),
        child: Row(
          children: [
            NavigationSidebar(
              destinations: [
                for (final (glyph, label) in destinations)
                  SidebarDestination(glyph: glyph, label: label),
              ],
              selectedIndex: _selectedIndex,
              expanded: _tabletRailExpanded,
              onSelected: (i) => _selectTab(i, appearance.tabAnimation),
              onToggle: () =>
                  setState(() => _tabletRailExpanded = !_tabletRailExpanded),
            ),
            Expanded(child: buildBody()),
          ],
        ),
      );
    }

    return CompactNavigation(
      destinations: destinations,
      selectedIndex: _selectedIndex,
      onSelected: (i) => _selectTab(i, appearance.tabAnimation),
      body: buildBody(),
    );
  }
}
