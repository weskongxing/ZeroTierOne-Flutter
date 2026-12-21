import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../data/models.dart';
import '../../data/zerotier_validators.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_providers.dart';
import '../../ui/icons/app_glyphs.dart';
import '../../ui/widgets/app_widgets.dart';
import 'networks_page.dart' show liveStatusLabel;

class NetworkDetailPage extends ConsumerWidget {
  const NetworkDetailPage({
    super.key,
    required this.networkIdHex,
    required this.isDesktopPlatform,
  });

  final String networkIdHex;
  final bool isDesktopPlatform;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final record = ref.watch(
      persistedStateProvider.select(
        (s) =>
            s.networks.where((n) => n.networkIdHex == networkIdHex).firstOrNull,
      ),
    );

    return AppPageScaffold(
      title: record?.displayName ?? l10n.networkDetailTitle,
      subtitle: record?.networkIdHex,
      showBack: true,
      actions: [
        if (record != null)
          IconButtonData(
            glyph: AppGlyphs.delete,
            tooltip: l10n.deleteNetwork,
            onPressed: () async {
              final confirmed = await showAppConfirmDialog(
                context: context,
                title: l10n.deleteNetwork,
                message: l10n.deleteNetworkConfirmMsg(record.displayName),
                confirmText: l10n.delete,
                destructive: true,
              );
              if (!confirmed || !context.mounted) return;
              await ref
                  .read(zeroTierControllerProvider)
                  .deleteNetwork(networkIdHex);
              if (context.mounted) {
                showAppBanner(context, l10n.msgNetworkDeleted);
                Navigator.of(context).pop();
              }
            },
          ),
      ],
      body: NetworkDetailContent(
        networkIdHex: networkIdHex,
        isDesktopPlatform: isDesktopPlatform,
        showInlineHeader: false,
        onDeleted: () => Navigator.of(context).pop(),
      ),
    );
  }
}

class NetworkDetailContent extends ConsumerStatefulWidget {
  const NetworkDetailContent({
    super.key,
    required this.networkIdHex,
    required this.isDesktopPlatform,
    required this.showInlineHeader,
    required this.onDeleted,
  });

  final String networkIdHex;
  final bool isDesktopPlatform;
  final bool showInlineHeader;
  final VoidCallback onDeleted;

  @override
  ConsumerState<NetworkDetailContent> createState() =>
      _NetworkDetailContentState();
}

class _NetworkDetailContentState extends ConsumerState<NetworkDetailContent> {
  late bool _routeViaZeroTier;
  late DnsMode _dnsMode;
  late final TextEditingController _v4PrimaryController;
  late final TextEditingController _v4SecondaryController;
  late final TextEditingController _v6PrimaryController;
  late final TextEditingController _v6SecondaryController;
  String? _loadedForId;

  @override
  void initState() {
    super.initState();
    _routeViaZeroTier = false;
    _dnsMode = DnsMode.noDns;
    _v4PrimaryController = TextEditingController();
    _v4SecondaryController = TextEditingController();
    _v6PrimaryController = TextEditingController();
    _v6SecondaryController = TextEditingController();
  }

  @override
  void dispose() {
    _v4PrimaryController.dispose();
    _v4SecondaryController.dispose();
    _v6PrimaryController.dispose();
    _v6SecondaryController.dispose();
    super.dispose();
  }

  void _syncFromRecord(NetworkRecord record) {
    if (_loadedForId == record.networkIdHex) return;
    _loadedForId = record.networkIdHex;
    _routeViaZeroTier = record.routeViaZeroTier;
    _dnsMode = record.dnsMode;
    _v4PrimaryController.text = record.customDnsV4Primary;
    _v4SecondaryController.text = record.customDnsV4Secondary;
    _v6PrimaryController.text = record.customDnsV6Primary;
    _v6SecondaryController.text = record.customDnsV6Secondary;
  }

  void _copy(BuildContext context, String label, String value) {
    final l10n = AppLocalizations.of(context);
    Clipboard.setData(ClipboardData(text: value));
    showAppBanner(context, l10n.copiedLabelValue(label, value));
  }

  Future<void> _saveConfig() async {
    final l10n = AppLocalizations.of(context);
    if (_dnsMode == DnsMode.customDns) {
      final v4 = [
        _v4PrimaryController.text,
        _v4SecondaryController.text,
      ].map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      final v6 = [
        _v6PrimaryController.text,
        _v6SecondaryController.text,
      ].map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      if (v4.isEmpty && v6.isEmpty) {
        showAppBanner(context, l10n.msgDnsEmpty, level: BannerLevel.error);
        return;
      }
      if (v4.any((e) => !ZeroTierValidators.isValidIpv4(e))) {
        showAppBanner(
          context,
          l10n.msgInvalidIpv4Dns,
          level: BannerLevel.error,
        );
        return;
      }
      if (v6.any((e) => !ZeroTierValidators.isValidIpv6(e))) {
        showAppBanner(
          context,
          l10n.msgInvalidIpv6Dns,
          level: BannerLevel.error,
        );
        return;
      }
    }

    final reapplied = await ref
        .read(zeroTierControllerProvider)
        .updateNetworkConfig(
          networkIdHex: widget.networkIdHex,
          routeViaZeroTier: _routeViaZeroTier,
          dnsMode: _dnsMode,
          dnsV4Primary: _v4PrimaryController.text,
          dnsV4Secondary: _v4SecondaryController.text,
          dnsV6Primary: _v6PrimaryController.text,
          dnsV6Secondary: _v6SecondaryController.text,
        );
    if (!mounted) return;
    showAppBanner(
      context,
      reapplied ? l10n.msgConfigReapplied : l10n.msgConfigSaved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = context.colorScheme;
    final persisted = ref.watch(persistedStateProvider);
    final runtime = ref.watch(runtimeSnapshotProvider);
    final controller = ref.read(zeroTierControllerProvider);

    final record = persisted.networks
        .where((n) => n.networkIdHex == widget.networkIdHex)
        .firstOrNull;
    if (record == null) {
      return Center(child: AppEmptyState(message: l10n.networkNotExist));
    }
    _syncFromRecord(record);

    final isThisActive =
        runtime.activeNetworkIdHex == record.networkIdHex &&
        (runtime.connectionState == VpnConnectionState.connected ||
            runtime.connectionState == VpnConnectionState.connecting);
    final isOtherActive =
        runtime.activeNetworkIdHex != null &&
        runtime.activeNetworkIdHex != record.networkIdHex &&
        (runtime.connectionState == VpnConnectionState.connected ||
            runtime.connectionState == VpnConnectionState.connecting);
    final liveDetail =
        runtime.liveNetworkDetail?.networkIdHex == record.networkIdHex
        ? runtime.liveNetworkDetail
        : null;
    final liveStatusText = liveDetail != null
        ? liveStatusLabel(l10n, liveDetail.status)
        : null;
    final boundTile = persisted.tileSlots
        .where((t) => t.networkIdHex == record.networkIdHex)
        .firstOrNull;
    final isDefaultAutoRun =
        persisted.settings.desktop.defaultAutoRunNetworkIdHex ==
        record.networkIdHex;

    final statusSummary = switch ((
      isThisActive,
      runtime.connectionState == VpnConnectionState.connected,
      liveStatusText,
      isOtherActive,
    )) {
      (true, true, final s?, _) => l10n.detailStatusConnected(s),
      (true, _, final s?, _) => s,
      (true, _, _, _) => l10n.detailStatusConnecting,
      (false, _, _, true) => l10n.detailStatusOtherActive,
      _ => l10n.detailStatusDisconnected,
    };

    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 8,
        16,
        MediaQuery.paddingOf(context).bottom + 32,
      ),
      children: [
        AppCard(
          highlightBorder: isThisActive,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.showInlineHeader)
                Text(
                  record.displayName,
                  style: AppTextStyle.title2.of(context, emphasized: true),
                ),
              if (!widget.showInlineHeader || record.name.isNotEmpty) ...[
                if (widget.showInlineHeader) const SizedBox(height: 4),
                GestureDetector(
                  onTap: () =>
                      _copy(context, 'Network ID', record.networkIdHex),
                  child: Text(
                    record.networkIdHex,
                    style: AppTextStyle.headline
                        .of(context)
                        .copyWith(color: colorScheme.primary),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                statusSummary,
                style: AppTextStyle.footnote
                    .of(context)
                    .copyWith(color: colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: isThisActive
                        ? AppSecondaryButton(
                            label: l10n.disconnect,
                            onPressed: controller.disconnect,
                          )
                        : AppPrimaryButton(
                            label: isOtherActive
                                ? l10n.switchToNetwork
                                : l10n.connectNetwork,
                            onPressed: () =>
                                controller.connectNetwork(record.networkIdHex),
                          ),
                  ),
                  if (widget.showInlineHeader) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppSecondaryButton(
                        label: l10n.deleteNetwork,
                        danger: true,
                        onPressed: () async {
                          final confirmed = await showAppConfirmDialog(
                            context: context,
                            title: l10n.deleteNetwork,
                            message: l10n.deleteNetworkConfirmMsg(
                              record.displayName,
                            ),
                            confirmText: l10n.delete,
                            destructive: true,
                          );
                          if (!confirmed || !context.mounted) return;
                          await controller.deleteNetwork(record.networkIdHex);
                          if (context.mounted) {
                            showAppBanner(context, l10n.msgNetworkDeleted);
                            widget.onDeleted();
                          }
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (liveDetail != null && liveStatusText != null) ...[
          const SizedBox(height: 16),
          AppGroupedSection(
            title: l10n.sectionTelemetry,
            children: [
              AppActionRow(
                title: l10n.telemetryStatus,
                description: liveStatusText,
                onTap: () =>
                    _copy(context, l10n.telemetryStatus, liveStatusText),
              ),
              AppActionRow(
                title: l10n.telemetryType,
                description: liveDetail.type,
                onTap: () =>
                    _copy(context, l10n.telemetryType, liveDetail.type),
              ),
              AppActionRow(
                title: l10n.telemetryMac,
                description: liveDetail.macAddress,
                onTap: () => _copy(context, 'MAC', liveDetail.macAddress),
              ),
              AppActionRow(
                title: l10n.telemetryMtuFlags,
                description: l10n.telemetryMtuSummary(
                  liveDetail.mtu,
                  liveDetail.broadcastEnabled ? l10n.enabled : l10n.disabled,
                  liveDetail.bridgeEnabled ? l10n.enabled : l10n.disabled,
                ),
                onTap: () => _copy(context, 'MTU', '${liveDetail.mtu}'),
              ),
              AppActionRow(
                title: l10n.telemetryAssignedIp,
                description: liveDetail.assignedAddresses.isEmpty
                    ? l10n.waitingControllerIp
                    : liveDetail.assignedAddresses.join('\n'),
                onTap: liveDetail.assignedAddresses.isEmpty
                    ? null
                    : () => _copy(
                        context,
                        'IP',
                        liveDetail.assignedAddresses.join(', '),
                      ),
              ),
              AppActionRow(
                title: l10n.telemetryRoutes(liveDetail.managedRoutes.length),
                description: liveDetail.managedRoutes.isEmpty
                    ? l10n.noManagedRoutes
                    : liveDetail.managedRoutes.join('\n'),
                onTap: liveDetail.managedRoutes.isEmpty
                    ? null
                    : () => _copy(
                        context,
                        l10n.telemetryRoutes(liveDetail.managedRoutes.length),
                        liveDetail.managedRoutes.join(', '),
                      ),
              ),
              if (liveDetail.dnsDomain.isNotEmpty ||
                  liveDetail.dnsServers.isNotEmpty)
                AppActionRow(
                  title: l10n.telemetryNetworkDns,
                  description: [
                    if (liveDetail.dnsDomain.isNotEmpty)
                      l10n.dnsSearchDomain(liveDetail.dnsDomain),
                    if (liveDetail.dnsServers.isNotEmpty)
                      liveDetail.dnsServers.join(', '),
                  ].join('\n'),
                  onTap: () =>
                      _copy(context, 'DNS', liveDetail.dnsServers.join(', ')),
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        AppGroupedSection(
          title: l10n.sectionNetworkConfig,
          children: [
            AppSwitchRow(
              title: l10n.defaultRouteTitle,
              description: l10n.defaultRouteDetailDesc,
              value: _routeViaZeroTier,
              onChanged: (v) => setState(() => _routeViaZeroTier = v),
            ),
            AppOptionRow<DnsMode>(
              title: l10n.dnsResolveMode,
              description: defaultTargetPlatform == TargetPlatform.macOS &&
                      _dnsMode == DnsMode.networkDns &&
                      liveDetail != null &&
                      liveDetail.dnsServers.isEmpty
                  ? l10n.networkDnsUnavailable
                  : null,
              value: _dnsMode,
              options: DnsMode.values,
              labelBuilder: (mode) => switch (mode) {
                DnsMode.noDns => l10n.dnsModeNone,
                DnsMode.networkDns => l10n.dnsModeNetwork,
                DnsMode.customDns => l10n.dnsModeCustom,
              },
              onChanged: (mode) => setState(() => _dnsMode = mode),
            ),
          ],
        ),
        if (_dnsMode == DnsMode.customDns) ...[
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.customDnsTitle,
                  style: AppTextStyle.subheadline
                      .of(context, emphasized: true)
                      .copyWith(color: colorScheme.primary),
                ),
                const SizedBox(height: 10),
                AppInputField(
                  controller: _v4PrimaryController,
                  label: l10n.dnsV4Primary,
                  hintText: '1.1.1.1',
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 10),
                AppInputField(
                  controller: _v4SecondaryController,
                  label: l10n.dnsV4SecondaryOpt,
                  hintText: '8.8.8.8',
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 10),
                AppInputField(
                  controller: _v6PrimaryController,
                  label: l10n.dnsV6PrimaryOpt,
                  hintText: '2606:4700:4700::1111',
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 10),
                AppInputField(
                  controller: _v6SecondaryController,
                  label: l10n.dnsV6SecondaryOpt,
                  hintText: '2001:4860:4860::8888',
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        AppPrimaryButton(
          label: l10n.saveNetworkConfig,
          onPressed: _saveConfig,
        ),
        const SizedBox(height: 16),
        if (widget.isDesktopPlatform)
          AppGroupedSection(
            title: l10n.sectionBackground,
            children: [
              AppSwitchRow(
                title: l10n.desktopSetAsDefaultNetwork,
                description: l10n.desktopSetAsDefaultNetworkDesc,
                value: isDefaultAutoRun,
                onChanged: (enabled) async {
                  await controller.setDefaultAutoRunNetwork(
                    enabled ? record.networkIdHex : null,
                  );
                  if (context.mounted) {
                    showAppBanner(context, l10n.msgDefaultNetworkUpdated);
                  }
                },
              ),
            ],
          )
        else
          AppGroupedSection(
            title: l10n.quickTilesTitle,
            children: [
              if (boundTile != null)
                AppActionRow(
                  title: l10n.tileBoundSlot(boundTile.slotIndex),
                  description: l10n.tileBoundDesc,
                  onTap: () async {
                    final msg = await controller.requestAddExistingTile(
                      boundTile,
                    );
                    if (context.mounted && msg != null && msg.isNotEmpty) {
                      showAppBanner(context, msg);
                    }
                  },
                )
              else
                AppActionRow(
                  title: l10n.tileCreateTitle,
                  description: l10n.tileCreateDesc,
                  onTap: () async {
                    try {
                      final msg = await controller.bindQuickTile(
                        networkIdHex: record.networkIdHex,
                        customLabel: record.name,
                        requestSystemAdd: true,
                      );
                      if (context.mounted && msg != null && msg.isNotEmpty) {
                        showAppBanner(context, msg);
                      }
                    } catch (e) {
                      if (context.mounted) {
                        showAppBanner(
                          context,
                          e.toString(),
                          level: BannerLevel.error,
                        );
                      }
                    }
                  },
                ),
            ],
          ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
          child: Text(
            l10n.sectionQrCode,
            style: AppTextStyle.subheadline
                .of(context, emphasized: true)
                .copyWith(color: colorScheme.primary),
          ),
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            children: [
              AppQrCodeBox(
                data: record.networkIdHex,
                onTap: () => _copy(context, 'Network ID', record.networkIdHex),
              ),
              const SizedBox(height: 12),
              Text(
                record.networkIdHex,
                textAlign: TextAlign.center,
                style: AppTextStyle.subheadline.of(context, emphasized: true),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.qrCodeDesc,
                textAlign: TextAlign.center,
                style: AppTextStyle.footnote
                    .of(context)
                    .copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
