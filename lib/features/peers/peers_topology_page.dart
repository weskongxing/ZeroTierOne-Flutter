import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/icons/icons.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../data/models.dart';
import '../../data/zerotier_validators.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_providers.dart';
import '../../ui/icons/app_glyphs.dart';
import '../../ui/widgets/app_widgets.dart';

class PeersTopologyPage extends ConsumerStatefulWidget {
  const PeersTopologyPage({super.key});

  @override
  ConsumerState<PeersTopologyPage> createState() => _PeersTopologyPageState();
}

class _PeersTopologyPageState extends ConsumerState<PeersTopologyPage> {
  int _subTabIndex = 0; // 0: Online Peers, 1: Moon, 2: Planet
  String _roleFilter = 'ALL';

  Future<void> _showOrbitMoonDialog() async {
    final l10n = AppLocalizations.of(context);
    final worldCtrl = TextEditingController();
    final seedCtrl = TextEditingController();
    final labelCtrl = TextEditingController();
    final result = await showFloatingDialog<bool>(
      context: context,
      child: StatefulBuilder(
        builder: (context, setModalState) {
          final valid =
              ZeroTierValidators.isValidNodeOrMoonId(worldCtrl.text.trim());
          return AlertDialog(
            title: l10n.moonDialogTitle,
            hasFields: true,
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed:
                    valid ? () => Navigator.of(context).pop(true) : null,
                child: Text(l10n.add),
              ),
            ],
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppInputField(
                  controller: worldCtrl,
                  label: l10n.moonWorldIdLabel,
                  hintText: l10n.moonWorldIdHint,
                  onChanged: (raw) {
                    final clean = ZeroTierValidators.filterHex(raw, 10);
                    if (clean != raw) {
                      worldCtrl.value = TextEditingValue(
                        text: clean,
                        selection: TextSelection.collapsed(offset: clean.length),
                      );
                    }
                    setModalState(() {});
                  },
                ),
                const SizedBox(height: 10),
                AppInputField(
                  controller: seedCtrl,
                  label: l10n.moonSeedLabel,
                  hintText: l10n.moonSeedHint,
                  onChanged: (raw) {
                    final clean = ZeroTierValidators.filterHex(raw, 10);
                    if (clean != raw) {
                      seedCtrl.value = TextEditingValue(
                        text: clean,
                        selection: TextSelection.collapsed(offset: clean.length),
                      );
                    }
                  },
                ),
                const SizedBox(height: 10),
                AppInputField(
                  controller: labelCtrl,
                  label: l10n.moonRemarkLabel,
                  hintText: l10n.moonRemarkHint,
                ),
              ],
            ),
          );
        },
      ),
    );

    if (result == true && mounted) {
      final moon = await ref.read(zeroTierControllerProvider).orbitMoonManual(
            worldIdRaw: worldCtrl.text,
            seedRaw: seedCtrl.text,
            label: labelCtrl.text,
          );
      if (mounted) {
        if (moon != null) {
          showAppBanner(context, l10n.msgMoonAdded(moon.worldIdHex));
        } else {
          showAppBanner(context, l10n.msgInvalidMoonId,
              level: BannerLevel.error);
        }
      }
    }
    worldCtrl.dispose();
    seedCtrl.dispose();
    labelCtrl.dispose();
  }

  Future<void> _importMoonFile() async {
    final l10n = AppLocalizations.of(context);
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.any,
      withData: true,
    );
    if (picked == null || picked.files.isEmpty || !mounted) return;
    final file = picked.files.first;
    try {
      final bytes =
          file.bytes ?? (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null) throw const FormatException('Unable to read file');
      final moon = await ref
          .read(zeroTierControllerProvider)
          .importMoonBytes(file.name, bytes);
      if (mounted) {
        showAppBanner(context, l10n.msgMoonImported(moon.worldIdHex));
      }
    } catch (e) {
      if (mounted) {
        showAppBanner(context, e.toString(), level: BannerLevel.error);
      }
    }
  }

  Future<void> _importPlanetFile() async {
    final l10n = AppLocalizations.of(context);
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.any,
      withData: true,
    );
    if (picked == null || picked.files.isEmpty || !mounted) return;
    final file = picked.files.first;
    try {
      final bytes =
          file.bytes ?? (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null) throw const FormatException('Unable to read file');
      await ref
          .read(zeroTierControllerProvider)
          .importPlanetBytes(bytes, file.name);
      if (mounted) {
        showAppBanner(context, l10n.msgPlanetImported);
      }
    } catch (e) {
      if (mounted) {
        showAppBanner(context, e.toString(), level: BannerLevel.error);
      }
    }
  }

  Future<void> _showPlanetUrlDialog() async {
    final l10n = AppLocalizations.of(context);
    final urlCtrl = TextEditingController();
    final ok = await showFloatingDialog<bool>(
      context: context,
      child: StatefulBuilder(
        builder: (context, setModalState) {
          final text = urlCtrl.text.trim();
          final valid =
              text.startsWith('http://') || text.startsWith('https://');
          return AlertDialog(
            title: l10n.planetUrlDialogTitle,
            hasFields: true,
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: valid ? () => Navigator.of(context).pop(true) : null,
                child: Text(l10n.downloadAndEnable),
              ),
            ],
            child: AppInputField(
              controller: urlCtrl,
              label: l10n.planetUrlLabel,
              hintText: 'https://example.com/planet',
              onChanged: (_) => setModalState(() {}),
            ),
          );
        },
      ),
    );
    if (ok == true && mounted) {
      try {
        await ref
            .read(zeroTierControllerProvider)
            .downloadPlanet(urlCtrl.text.trim());
        if (mounted) {
          showAppBanner(context, l10n.msgPlanetDownloaded);
        }
      } catch (e) {
        if (mounted) {
          showAppBanner(context, e.toString(), level: BannerLevel.error);
        }
      }
    }
    urlCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final persisted = ref.watch(persistedStateProvider);
    final runtime = ref.watch(runtimeSnapshotProvider);
    final controller = ref.read(zeroTierControllerProvider);
    final bottomInset = BottomInsetScope.of(context);

    final subTabHeader = Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        segmentedControlOverhangY,
        16,
        segmentedControlOverhangY,
      ),
      child: SegmentedControl<int>(
        value: _subTabIndex,
        segments: [
          (0, l10n.peersSubtabOnline),
          (1, 'Moon'),
          (2, 'Planet'),
        ],
        onChanged: (idx) => setState(() => _subTabIndex = idx),
      ),
    );

    final filteredPeers = runtime.peers.where((p) {
      if (_roleFilter == 'ALL') return true;
      return p.role.wireValue == _roleFilter;
    }).toList();

    return AppPageScaffold(
      title: l10n.tabPeers,
      subtitle: 'Peers ${runtime.peers.length} · Moon ${persisted.moons.length}',
      header: subTabHeader,
      actions: [
        IconButtonData(
          glyph: AppGlyphs.refresh,
          tooltip: l10n.refreshPeers,
          onPressed: () {
            controller.refreshPeers();
            showAppBanner(context, l10n.msgRefreshingPeers);
          },
        ),
      ],
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 4, 16, bottomInset + 24),
        children: [
          if (_subTabIndex == 0) ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: segmentedControlOverhangY,
              ),
              child: SegmentedControl<String>(
                value: _roleFilter,
                segments: [
                  ('ALL', l10n.filterAll),
                  ('PLANET', 'PLANET'),
                  ('MOON', 'MOON'),
                  ('LEAF', 'LEAF'),
                ],
                onChanged: (role) => setState(() => _roleFilter = role),
              ),
            ),
            const SizedBox(height: 6),
            if (filteredPeers.isEmpty)
              AppEmptyState(
                glyph: AppGlyphs.peers,
                message: runtime.peers.isEmpty
                    ? l10n.peersEmptyNoActive
                    : l10n.peersEmptyFiltered,
              )
            else
              for (final peer in filteredPeers) ...[
                _PeerCard(
                  peer: peer,
                  onCopy: () {
                    Clipboard.setData(ClipboardData(text: peer.addressHex));
                    showAppBanner(context, l10n.copiedPeerAddr(peer.addressHex));
                  },
                ),
                const SizedBox(height: 10),
              ],
          ] else if (_subTabIndex == 1) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.moonRelayTitle,
                    style: AppTextStyle.headline.of(context, emphasized: true),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.moonRelayDesc,
                    style: AppTextStyle.footnote.of(context).copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AppPrimaryButton(
                          label: l10n.moonAddManual,
                          onPressed: _showOrbitMoonDialog,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppSecondaryButton(
                          label: l10n.moonImportFile,
                          onPressed: _importMoonFile,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (persisted.moons.isEmpty)
              AppEmptyState(message: l10n.moonEmpty)
            else
              for (final moon in persisted.moons) ...[
                AppCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              moon.label.isNotEmpty
                                  ? moon.label
                                  : 'Moon ${moon.worldIdHex}',
                              style: AppTextStyle.headline
                                  .of(context, emphasized: true),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'World ID: ${moon.worldIdHex} · Seed: ${moon.seedHex}',
                              style: AppTextStyle.footnote.of(context).copyWith(
                                    color: context.colorScheme.onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              moon.fromFile
                                  ? l10n.moonSourceFile
                                  : l10n.moonSourceManual,
                              style: AppTextStyle.caption1.of(context).copyWith(
                                    color: context.colorScheme.primary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.remove,
                        onPressed: () async {
                          final ok = await showAppConfirmDialog(
                            context: context,
                            title: l10n.moonRemoveTitle,
                            message: l10n.moonRemoveMsg(moon.worldIdHex),
                            confirmText: l10n.remove,
                            destructive: true,
                          );
                          if (ok && context.mounted) {
                            await controller.removeMoon(moon);
                            if (context.mounted) {
                              showAppBanner(
                                context,
                                l10n.msgMoonRemoved(moon.worldIdHex),
                              );
                            }
                          }
                        },
                        icon: const GlyphIcon(AppGlyphs.delete, size: 20),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
          ] else ...[
            AppGroupedSection(
              title: l10n.planetConfigSection,
              children: [
                AppSwitchRow(
                  title: l10n.planetUseCustom,
                  description: persisted.settings.useCustomPlanet
                      ? (persisted.settings.customPlanetSource.isNotEmpty
                          ? persisted.settings.customPlanetSource
                          : l10n.planetCustomEnabledFallback)
                      : l10n.planetOfficialDesc,
                  value: persisted.settings.useCustomPlanet,
                  onChanged: (enabled) async {
                    final ok = await controller.setUseCustomPlanet(enabled);
                    if (!context.mounted) return;
                    if (!ok) {
                      showAppBanner(context, l10n.msgPlanetMissing,
                          level: BannerLevel.warning);
                    } else {
                      showAppBanner(
                        context,
                        enabled
                            ? l10n.msgPlanetSwitchedCustom
                            : l10n.msgPlanetSwitchedOfficial,
                      );
                    }
                  },
                ),
                AppActionRow(
                  title: l10n.planetImportLocal,
                  description: l10n.planetImportLocalDesc,
                  onTap: _importPlanetFile,
                  showChevron: true,
                ),
                AppActionRow(
                  title: l10n.planetDownloadUrl,
                  description: l10n.planetDownloadUrlDesc,
                  onTap: _showPlanetUrlDialog,
                  showChevron: true,
                ),
              ],
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.planetTipTitle,
                    style: AppTextStyle.subheadline
                        .of(context, emphasized: true)
                        .copyWith(color: context.colorScheme.primary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.planetTipDesc,
                    style: AppTextStyle.footnote.of(context).copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PeerCard extends StatelessWidget {
  const _PeerCard({required this.peer, required this.onCopy});

  final LivePeerInfo peer;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = context.colorScheme;
    final latency =
        peer.latencyMs >= 0 ? '${peer.latencyMs} ms' : l10n.latencyMeasuring;
    final pathType = peer.isDirect ? l10n.pathDirect : l10n.pathRelay;
    final meta = [
      '$pathType ${l10n.pathCount(peer.pathCount)}',
      if (peer.version.isNotEmpty && peer.version != '-') 'v${peer.version}',
    ].join(' · ');

    return AppCard(
      onPressed: onCopy,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  peer.addressHex,
                  style: AppTextStyle.headline
                      .of(context, emphasized: true),
                ),
              ),
              Text(
                '${peer.role.wireValue} · $latency',
                style: AppTextStyle.footnote
                    .of(context, emphasized: true)
                    .copyWith(color: colorScheme.primary),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            meta,
            style: AppTextStyle.footnote
                .of(context)
                .copyWith(color: colorScheme.onSurfaceVariant),
          ),
          if (peer.activePath.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              peer.activePath,
              style: AppTextStyle.caption1.of(context).copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}
