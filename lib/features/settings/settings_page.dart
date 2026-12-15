import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../data/models.dart';
import '../../data/zerotier_store.dart';
import '../../l10n/app_localizations.dart';
import '../../platform/android/android_settings_section.dart';
import '../../platform/desktop/desktop_settings_section.dart';
import '../../providers/app_providers.dart';
import '../../ui/widgets/app_widgets.dart';
import '../about/about_page.dart';
import '../tiles/quick_tiles_page.dart';
import 'appearance_page.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key, required this.isDesktopPlatform});

  final bool isDesktopPlatform;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appVersion = ref.watch(appVersionProvider);
    final l10n = AppLocalizations.of(context);
    final persisted = ref.watch(persistedStateProvider);
    final runtime = ref.watch(runtimeSnapshotProvider);
    final controller = ref.read(zeroTierControllerProvider);
    final colorScheme = context.colorScheme;
    final bottomInset = BottomInsetScope.of(context);

    final nodeId = runtime.nodeIdHex.isNotEmpty
        ? runtime.nodeIdHex
        : persisted.settings.nodeIdHex;
    final vpnStateLabel = switch (runtime.connectionState) {
      VpnConnectionState.connected => l10n.vpnConnected,
      VpnConnectionState.connecting => l10n.vpnConnecting,
      VpnConnectionState.error => l10n.vpnError,
      VpnConnectionState.disconnected => l10n.vpnDisconnected,
    };

    return AppPageScaffold(
      title: l10n.tabSettings,
      subtitle: 'ZeroTier One v$appVersion',
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.paddingOf(context).top + pageToolbarHeight + 8,
          16,
          bottomInset + 24,
        ),
        children: [
          AppCard(
            onPressed: nodeId.isEmpty
                ? null
                : () {
                    Clipboard.setData(ClipboardData(text: nodeId));
                    showAppBanner(context, l10n.copiedNodeId(nodeId));
                  },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.localNodeLabel,
                  style: AppTextStyle.footnote
                      .of(context)
                      .copyWith(color: colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Text(
                  nodeId.isNotEmpty ? nodeId : l10n.waitingGenerate,
                  style: AppTextStyle.title2
                      .of(context, emphasized: true)
                      .copyWith(
                        color: colorScheme.primary,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.settingsNodeMeta(
                    runtime.coreVersion,
                    vpnStateLabel,
                    persisted.networks.length,
                  ),
                  style: AppTextStyle.footnote
                      .of(context)
                      .copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppGroupedSection(
            title: l10n.sectionApp,
            children: [
              AppActionRow(
                title: l10n.appearance,
                showChevron: true,
                onTap: () => Navigator.of(context).push(
                  CardPageRoute<void>(
                    builder: (_) =>
                        AppearancePage(isDesktopPlatform: isDesktopPlatform),
                  ),
                ),
              ),
              AppOptionRow<String>(
                title: l10n.languageTitle,
                value: persisted.settings.languageTag,
                options: const ['', 'zh-CN', 'zh-TW', 'en'],
                labelBuilder: (tag) => switch (tag) {
                  'zh-CN' => '简体中文',
                  'zh-TW' => '繁體中文',
                  'en' => 'English',
                  _ => l10n.languageSystem,
                },
                onChanged: controller.setLanguageTag,
              ),
              if (!isDesktopPlatform)
                AppActionRow(
                  title: l10n.quickTilesTitle,
                  description: l10n.quickTilesSummary(
                    persisted.tileSlots.length,
                    ZeroTierStore.maxTileSlots,
                  ),
                  showChevron: true,
                  onTap: () => Navigator.of(context).push(
                    CardPageRoute<void>(
                      builder: (_) => const QuickTilesPage(),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          AppGroupedSection(
            title: l10n.sectionNetworkSettings,
            children: [
              if (!isDesktopPlatform)
                AppSwitchRow(
                  title: l10n.useCellularTitle,
                  description: l10n.useCellularDesc,
                  value: persisted.settings.android.useCellularData,
                  onChanged: (v) async {
                    await controller.setUseCellularData(v);
                    if (context.mounted) {
                      showAppBanner(
                        context,
                        v ? l10n.msgCellularEnabled : l10n.msgCellularDisabled,
                      );
                    }
                  },
                ),
              AppSwitchRow(
                title: l10n.disableIpv6Title,
                value: persisted.settings.disableIpv6,
                onChanged: (v) async {
                  await controller.setDisableIpv6(v);
                  if (context.mounted) {
                    showAppBanner(
                      context,
                      v ? l10n.msgIpv6Disabled : l10n.msgIpv6Enabled,
                    );
                  }
                },
              ),
              AppSwitchRow(
                title: l10n.disableConnCheckTitle,
                value: persisted.settings.disableConnectivityCheck,
                onChanged: (v) async {
                  await controller.setDisableConnectivityCheck(v);
                  if (context.mounted) {
                    showAppBanner(
                      context,
                      v ? l10n.msgConnCheckDisabled : l10n.msgConnCheckEnabled,
                    );
                  }
                },
              ),
              AppActionRow(
                title: l10n.resetIdentityTitle,
                danger: true,
                onTap: () async {
                  final ok = await showAppConfirmDialog(
                    context: context,
                    title: l10n.resetIdentityTitle,
                    message: l10n.resetIdentityDialogMsg,
                    confirmText: l10n.resetIdentityConfirm,
                    destructive: true,
                  );
                  if (ok && context.mounted) {
                    await controller.resetNodeIdentity();
                    if (context.mounted) {
                      showAppBanner(context, l10n.msgIdentityReset);
                    }
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Strictly separated platform background sections:
          if (isDesktopPlatform)
            const DesktopBackgroundSection()
          else
            const AndroidBackgroundSection(),
          const SizedBox(height: 16),
          AppGroupedSection(
            title: l10n.sectionOther,
            children: [
              AppActionRow(
                title: l10n.about,
                description: l10n.aboutRowDesc(appVersion),
                showChevron: true,
                onTap: () => Navigator.of(context).push(
                  CardPageRoute<void>(builder: (_) => const AboutPage()),
                ),
              ),
              AppActionRow(
                title: l10n.exit,
                danger: true,
                onTap: () async {
                  if (isDesktopPlatform) {
                    await controller.requestDesktopExit();
                  } else {
                    await controller.disconnect();
                    await SystemNavigator.pop();
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
