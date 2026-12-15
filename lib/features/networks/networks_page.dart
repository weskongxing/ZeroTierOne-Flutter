import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_providers.dart';
import '../../ui/icons/app_glyphs.dart';
import '../../ui/widgets/app_widgets.dart';
import 'join_network_page.dart';
import 'network_detail_page.dart';

class NetworksPage extends ConsumerStatefulWidget {
  const NetworksPage({
    super.key,
    required this.isDesktopLayout,
    required this.isDesktopPlatform,
  });

  /// True on PC desktop OR wide Android tablets (>= 600dp) for two-pane layout.
  final bool isDesktopLayout;

  /// True ONLY on PC desktop (Windows/macOS/Linux); false on Android phones & tablets.
  final bool isDesktopPlatform;

  @override
  ConsumerState<NetworksPage> createState() => _NetworksPageState();
}

class _NetworksPageState extends ConsumerState<NetworksPage> {
  String? _selectedNetworkIdHex;

  void _openJoinNetwork(BuildContext context) {
    Navigator.of(context).push(
      CardPageRoute<void>(
        builder: (_) => JoinNetworkPage(
          isDesktopPlatform: widget.isDesktopPlatform,
        ),
      ),
    );
  }

  void _openNetworkDetail(BuildContext context, String networkIdHex) {
    if (widget.isDesktopLayout && MediaQuery.sizeOf(context).width >= 840) {
      setState(() => _selectedNetworkIdHex = networkIdHex);
      return;
    }
    Navigator.of(context).push(
      CardPageRoute<void>(
        builder: (_) => NetworkDetailPage(
          networkIdHex: networkIdHex,
          isDesktopPlatform: widget.isDesktopPlatform,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final persisted = ref.watch(persistedStateProvider);
    final runtime = ref.watch(runtimeSnapshotProvider);
    final controller = ref.read(zeroTierControllerProvider);

    final useTwoPane =
        widget.isDesktopLayout && MediaQuery.sizeOf(context).width >= 840;

    // Keep selected network valid for split-pane mode.
    final ids = persisted.networks.map((n) => n.networkIdHex).toSet();
    if (_selectedNetworkIdHex == null || !ids.contains(_selectedNetworkIdHex)) {
      _selectedNetworkIdHex =
          (runtime.activeNetworkIdHex != null &&
                  ids.contains(runtime.activeNetworkIdHex))
              ? runtime.activeNetworkIdHex
              : persisted.networks.firstOrNull?.networkIdHex;
    }

    final rawNodeId = runtime.nodeIdHex.isNotEmpty
        ? runtime.nodeIdHex
        : persisted.settings.nodeIdHex;
    final nodePrefix = rawNodeId.isNotEmpty
        ? l10n.nodePrefix(rawNodeId)
        : l10n.nodeInitializing;
    final stateText = switch (runtime.connectionState) {
      VpnConnectionState.connected => l10n.stateOnline,
      VpnConnectionState.connecting => l10n.stateConnecting,
      VpnConnectionState.error => l10n.stateError,
      VpnConnectionState.disconnected =>
        runtime.nodeOnline ? l10n.stateReady : l10n.stateOffline,
    };

    Widget buildListPane() {
      final bottomInset = BottomInsetScope.of(context);
      return ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.paddingOf(context).top + pageToolbarHeight + 8,
          16,
          bottomInset + 24,
        ),
        children: [
          _NodeStatusHeroCard(
            runtime: runtime,
            fallbackNodeId: persisted.settings.nodeIdHex,
            useCustomPlanet: persisted.settings.useCustomPlanet,
            onCopyNodeId: (id) {
              Clipboard.setData(ClipboardData(text: id));
              showAppBanner(context, l10n.copiedNodeId(id));
            },
            onJoinNetwork: () => _openJoinNetwork(context),
            onDisconnect: () => controller.disconnect(),
          ),
          const SizedBox(height: 16),
          if (persisted.networks.isEmpty)
            AppEmptyState(
              glyph: AppGlyphs.networks,
              message: l10n.networksEmptyMsg,
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Text(
                l10n.joinedNetworksHeader(persisted.networks.length),
                style: AppTextStyle.subheadline
                    .of(context, emphasized: true)
                    .copyWith(color: context.colorScheme.primary),
              ),
            ),
            for (final net in persisted.networks) ...[
              _NetworkRowCard(
                network: net,
                isActive: runtime.activeNetworkIdHex == net.networkIdHex &&
                    (runtime.connectionState == VpnConnectionState.connected ||
                        runtime.connectionState ==
                            VpnConnectionState.connecting),
                isConnecting: runtime.activeNetworkIdHex == net.networkIdHex &&
                    runtime.connectionState == VpnConnectionState.connecting,
                liveStatus:
                    runtime.liveNetworkDetail?.networkIdHex == net.networkIdHex
                        ? runtime.liveNetworkDetail?.status
                        : null,
                assignedIp:
                    runtime.liveNetworkDetail?.networkIdHex == net.networkIdHex
                        ? runtime.liveNetworkDetail?.assignedAddresses.firstOrNull
                        : null,
                tileSlotIndex: !widget.isDesktopPlatform
                    ? persisted.tileSlots
                        .where((s) => s.networkIdHex == net.networkIdHex)
                        .firstOrNull
                        ?.slotIndex
                    : null,
                isDefaultAutoRun: widget.isDesktopPlatform &&
                    persisted.settings.desktop.defaultAutoRunNetworkIdHex ==
                        net.networkIdHex,
                highlighted:
                    useTwoPane && _selectedNetworkIdHex == net.networkIdHex,
                onOpenDetail: () =>
                    _openNetworkDetail(context, net.networkIdHex),
                onToggleConnect: (checked) {
                  if (checked) {
                    controller.connectNetwork(net.networkIdHex);
                  } else if (runtime.activeNetworkIdHex == net.networkIdHex) {
                    controller.disconnect();
                  }
                },
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      );
    }

    return AppPageScaffold(
      title: l10n.tabNetworks,
      subtitle: '$nodePrefix · $stateText',
      body: useTwoPane
          ? Row(
              children: [
                Expanded(flex: 42, child: buildListPane()),
                Expanded(
                  flex: 58,
                  child: _selectedNetworkIdHex != null
                      ? NetworkDetailContent(
                          key: ValueKey(_selectedNetworkIdHex),
                          networkIdHex: _selectedNetworkIdHex!,
                          isDesktopPlatform: widget.isDesktopPlatform,
                          showInlineHeader: true,
                          onDeleted: () =>
                              setState(() => _selectedNetworkIdHex = null),
                        )
                      : Padding(
                          padding: EdgeInsets.fromLTRB(
                            20,
                            MediaQuery.paddingOf(context).top + pageToolbarHeight + 8,
                            20,
                            24,
                          ),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: AppCard(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.detailPlaceholderTitle,
                                    style: AppTextStyle.headline
                                        .of(context, emphasized: true),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.detailPlaceholderDesc,
                                    style: AppTextStyle.subheadline
                                        .of(context)
                                        .copyWith(
                                          color: context
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            )
          : buildListPane(),
    );
  }
}

class _NodeStatusHeroCard extends StatelessWidget {
  const _NodeStatusHeroCard({
    required this.runtime,
    required this.fallbackNodeId,
    required this.useCustomPlanet,
    required this.onCopyNodeId,
    required this.onJoinNetwork,
    required this.onDisconnect,
  });

  final ZeroTierRuntimeSnapshot runtime;
  final String fallbackNodeId;
  final bool useCustomPlanet;
  final ValueChanged<String> onCopyNodeId;
  final VoidCallback onJoinNetwork;
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = context.colorScheme;
    final rawId =
        runtime.nodeIdHex.isNotEmpty ? runtime.nodeIdHex : fallbackNodeId;
    final nodeId = rawId.isNotEmpty ? rawId : l10n.waitingGenerate;
    final liveStatus =
        runtime.liveNetworkDetail?.networkIdHex == runtime.activeNetworkIdHex
            ? runtime.liveNetworkDetail?.status
            : null;
    final statusText = switch (runtime.connectionState) {
      VpnConnectionState.connected => l10n.heroConnected,
      VpnConnectionState.connecting => switch (liveStatus) {
          LiveNetworkStatus.accessDenied ||
          LiveNetworkStatus.notFound ||
          LiveNetworkStatus.authenticationRequired ||
          LiveNetworkStatus.portError ||
          LiveNetworkStatus.clientTooOld =>
            liveStatusLabel(l10n, liveStatus!),
          _ => l10n.heroConnecting,
        },
      VpnConnectionState.error => l10n.heroError,
      VpnConnectionState.disconnected => l10n.heroDisconnected,
    };
    final dotColor = switch (runtime.connectionState) {
      VpnConnectionState.connected => colorScheme.primary,
      VpnConnectionState.connecting => colorScheme.warning,
      VpnConnectionState.error => colorScheme.error,
      VpnConnectionState.disconnected => colorScheme.outline,
    };

    final metaParts = <String>[
      l10n.peersCountMeta(runtime.peers.length),
      useCustomPlanet ? l10n.planetCustom : l10n.planetOfficial,
      if (runtime.liveNetworkDetail?.assignedAddresses.firstOrNull
          case final ip?)
        'IP $ip',
    ];

    final isRunning =
        runtime.connectionState == VpnConnectionState.connected ||
            runtime.connectionState == VpnConnectionState.connecting;

    return AppCard(
      highlightBorder: runtime.connectionState == VpnConnectionState.connected,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  statusText,
                  style: AppTextStyle.headline.of(context, emphasized: true),
                ),
              ),
              Text(
                'Core v${runtime.coreVersion}',
                style: AppTextStyle.caption1
                    .of(context)
                    .copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.localNodeId,
                      style: AppTextStyle.caption1
                          .of(context)
                          .copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      nodeId,
                      style: AppTextStyle.title2
                          .of(context, emphasized: true)
                          .copyWith(
                            color: colorScheme.primary,
                          ),
                    ),
                  ],
                ),
              ),
              if (rawId.isNotEmpty)
                AppActionChip(
                  label: l10n.copyId,
                  onPressed: () => onCopyNodeId(rawId),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            metaParts.join(' · '),
            style: AppTextStyle.footnote
                .of(context)
                .copyWith(color: colorScheme.onSurfaceVariant),
          ),
          if (runtime.lastError != null &&
              runtime.lastError!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              runtime.lastError!,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: colorScheme.error),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppPrimaryButton(
                  label: l10n.joinNetwork,
                  onPressed: onJoinNetwork,
                ),
              ),
              if (isRunning) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: AppSecondaryButton(
                    label: l10n.disconnect,
                    onPressed: onDisconnect,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _NetworkRowCard extends StatelessWidget {
  const _NetworkRowCard({
    required this.network,
    required this.isActive,
    required this.isConnecting,
    required this.liveStatus,
    required this.assignedIp,
    required this.tileSlotIndex,
    required this.isDefaultAutoRun,
    required this.highlighted,
    required this.onOpenDetail,
    required this.onToggleConnect,
  });

  final NetworkRecord network;
  final bool isActive;
  final bool isConnecting;
  final LiveNetworkStatus? liveStatus;
  final String? assignedIp;
  final int? tileSlotIndex;
  final bool isDefaultAutoRun;
  final bool highlighted;
  final VoidCallback onOpenDetail;
  final ValueChanged<bool> onToggleConnect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = context.colorScheme;

    final stateTag = switch ((isActive, isConnecting, liveStatus)) {
      (true, _, final s?) when s != LiveNetworkStatus.ok =>
        liveStatusLabel(l10n, s),
      (_, true, _) => l10n.connectingEllipsis,
      (_, _, final s?) => liveStatusLabel(l10n, s),
      (true, _, _) => l10n.connected,
      _ => l10n.disconnected,
    };

    final tags = <String>[
      stateTag,
      ?assignedIp,
      if (network.routeViaZeroTier) l10n.tagDefaultRoute,
      if (network.dnsMode == DnsMode.networkDns) l10n.tagNetworkDns,
      if (network.dnsMode == DnsMode.customDns) l10n.tagCustomDns,
      if (tileSlotIndex != null) l10n.tagQuickTile(tileSlotIndex!),
      if (isDefaultAutoRun) l10n.tagDefaultAutoRun,
    ];

    return AppCard(
      onPressed: onOpenDetail,
      highlightBorder: highlighted || isActive,
      borderColor: highlighted
          ? colorScheme.primary
          : colorScheme.primary.withValues(alpha: 0.45),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isConnecting
                            ? colorScheme.warning
                            : isActive
                                ? colorScheme.primary
                                : colorScheme.outlineVariant,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        network.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.headline
                            .of(context, emphasized: true),
                      ),
                    ),
                  ],
                ),
                if (network.name.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    network.networkIdHex,
                    style: AppTextStyle.footnote.of(context).copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  tags.join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.caption1.of(context).copyWith(
                        color: isActive
                            ? colorScheme.primary
                            : colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Switch(value: isActive, onChanged: onToggleConnect),
        ],
      ),
    );
  }
}

String liveStatusLabel(AppLocalizations l10n, LiveNetworkStatus status) =>
    switch (status) {
      LiveNetworkStatus.ok => l10n.statusOk,
      LiveNetworkStatus.requestingConfiguration => l10n.statusRequestingConfig,
      LiveNetworkStatus.accessDenied => l10n.statusAccessDenied,
      LiveNetworkStatus.notFound => l10n.statusNotFound,
      LiveNetworkStatus.portError => l10n.statusPortError,
      LiveNetworkStatus.clientTooOld => l10n.statusClientTooOld,
      LiveNetworkStatus.authenticationRequired => l10n.statusAuthRequired,
      LiveNetworkStatus.unknown => l10n.statusUnknown,
    };
