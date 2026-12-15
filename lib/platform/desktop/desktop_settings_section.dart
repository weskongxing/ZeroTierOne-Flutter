import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/app_providers.dart';
import '../../ui/widgets/app_widgets.dart';

/// Desktop-only Background settings block (Windows / macOS / Linux):
/// - Launch at startup
/// - Silent launch to tray
/// - Minimize to tray on window close
/// - Auto-run on client launch
/// - Default auto-run network (falls back to last connected / first network when unset)
class DesktopBackgroundSection extends ConsumerWidget {
  const DesktopBackgroundSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final persisted = ref.watch(persistedStateProvider);
    final desktop = persisted.settings.desktop;
    final controller = ref.read(zeroTierControllerProvider);

    // '' represents unset (auto fallback to last connected network)
    final networkOptions = <String>[
      '',
      for (final net in persisted.networks) net.networkIdHex,
    ];
    final currentDefault =
        (desktop.defaultAutoRunNetworkIdHex != null &&
                networkOptions.contains(desktop.defaultAutoRunNetworkIdHex))
            ? desktop.defaultAutoRunNetworkIdHex!
            : '';

    return AppGroupedSection(
      title: l10n.sectionBackground,
      children: [
        AppSwitchRow(
          title: l10n.desktopAutostartTitle,
          value: desktop.launchAtStartup,
          onChanged: (enabled) async {
            final ok = await controller.setLaunchAtStartup(enabled);
            if (context.mounted) {
              if (ok) {
                showAppBanner(
                  context,
                  enabled
                      ? l10n.msgAutostartEnabled
                      : l10n.msgAutostartDisabled,
                );
              } else {
                showAppBanner(
                  context,
                  l10n.desktopAutostartTitle,
                  level: BannerLevel.error,
                );
              }
            }
          },
        ),
        AppSwitchRow(
          title: l10n.desktopSilentLaunchTitle,
          value: desktop.silentLaunchToTray,
          onChanged: controller.setSilentLaunchToTray,
        ),
        AppSwitchRow(
          title: l10n.desktopMinimizeToTrayTitle,
          value: desktop.minimizeToTrayOnClose,
          onChanged: controller.setMinimizeToTrayOnClose,
        ),
        AppSwitchRow(
          title: l10n.desktopAutoRunTitle,
          value: desktop.autoRunOnLaunch,
          onChanged: controller.setAutoRunOnLaunch,
        ),
        AppOptionRow<String>(
          title: l10n.desktopDefaultNetworkTitle,
          value: currentDefault,
          options: networkOptions,
          labelBuilder: (hex) {
            if (hex.isEmpty) return l10n.desktopDefaultNetworkAuto;
            final net = persisted.networks
                .where((n) => n.networkIdHex == hex)
                .firstOrNull;
            if (net == null) return hex;
            return net.name.isNotEmpty
                ? '${net.name} (${net.networkIdHex.substring(0, 8)})'
                : net.networkIdHex;
          },
          onChanged: (hex) async {
            await controller.setDefaultAutoRunNetwork(
              hex.isEmpty ? null : hex,
            );
            if (context.mounted) {
              showAppBanner(context, l10n.msgDefaultNetworkUpdated);
            }
          },
        ),
      ],
    );
  }
}
