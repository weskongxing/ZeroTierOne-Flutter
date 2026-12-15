import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/app_providers.dart';
import '../../ui/widgets/app_widgets.dart';

/// Android-only Background settings block:
/// - Hide from Recents card (`setExcludeFromRecents`)
/// - Background Keep-Alive / Battery Optimization status & jump
class AndroidBackgroundSection extends ConsumerStatefulWidget {
  const AndroidBackgroundSection({super.key});

  @override
  ConsumerState<AndroidBackgroundSection> createState() =>
      _AndroidBackgroundSectionState();
}

class _AndroidBackgroundSectionState
    extends ConsumerState<AndroidBackgroundSection>
    with WidgetsBindingObserver {
  bool _ignoringBatteryOpt = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshBatteryState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshBatteryState();
    }
  }

  Future<void> _refreshBatteryState() async {
    final bridge = ref.read(androidSystemBridgeProvider);
    if (bridge == null) return;
    final ignoring = await bridge.isIgnoringBatteryOptimizations();
    if (mounted && ignoring != _ignoringBatteryOpt) {
      setState(() => _ignoringBatteryOpt = ignoring);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final androidSettings = ref.watch(
      persistedStateProvider.select((s) => s.settings.android),
    );
    final controller = ref.read(zeroTierControllerProvider);
    final bridge = ref.read(androidSystemBridgeProvider);

    return AppGroupedSection(
      title: l10n.sectionBackground,
      children: [
        AppSwitchRow(
          title: l10n.hideRecentsTitle,
          description: l10n.hideRecentsDesc,
          value: androidSettings.hideFromRecents,
          onChanged: (enabled) async {
            await controller.setHideFromRecents(enabled);
            if (context.mounted) {
              showAppBanner(
                context,
                enabled ? l10n.msgRecentsHidden : l10n.msgRecentsShown,
              );
            }
          },
        ),
        AppActionRow(
          title: l10n.keepAliveTitle,
          description: _ignoringBatteryOpt
              ? l10n.keepAliveDescIgnoring
              : l10n.keepAliveDescDefault,
          showChevron: true,
          onTap: () async {
            await bridge?.openKeepAliveSettings();
          },
        ),
      ],
    );
  }
}
