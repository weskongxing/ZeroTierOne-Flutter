import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/icons/icons.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../data/models.dart';
import '../../data/zerotier_store.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_providers.dart';
import '../../ui/icons/app_glyphs.dart';
import '../../ui/widgets/app_widgets.dart';
import '../networks/join_network_page.dart';

class QuickTilesPage extends ConsumerStatefulWidget {
  const QuickTilesPage({super.key});

  @override
  ConsumerState<QuickTilesPage> createState() => _QuickTilesPageState();
}

class _QuickTilesPageState extends ConsumerState<QuickTilesPage> {
  Future<void> _openBindDialog(List<NetworkRecord> unbound) async {
    final l10n = AppLocalizations.of(context);
    var selectedHex = unbound.first.networkIdHex;
    final labelCtrl = TextEditingController(text: unbound.first.name);

    final ok = await showFloatingDialog<bool>(
      context: context,
      onDisposed: labelCtrl.dispose,
      child: StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: l10n.tilesBindDialogTitle,
          hasFields: true,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.tilesBindConfirm),
            ),
          ],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.tilesSelectNetwork,
                style: AppTextStyle.footnote
                    .of(context)
                    .copyWith(color: context.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final net in unbound)
                    AppActionChip(
                      label:
                          '${net.displayName} (${net.networkIdHex.substring(0, 8)})',
                      selected: selectedHex == net.networkIdHex,
                      onPressed: () {
                        setModalState(() {
                          selectedHex = net.networkIdHex;
                          labelCtrl.text = net.name;
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              AppInputField(
                controller: labelCtrl,
                label: l10n.tilesLabelOptional,
                hintText: l10n.tilesLabelHint,
              ),
            ],
          ),
        ),
      ),
    );

    if (ok == true && mounted) {
      try {
        final msg = await ref
            .read(zeroTierControllerProvider)
            .bindQuickTile(
              networkIdHex: selectedHex,
              customLabel: labelCtrl.text,
              requestSystemAdd: true,
            );
        if (mounted && msg != null && msg.isNotEmpty) {
          showAppBanner(context, msg);
        }
      } catch (e) {
        if (mounted) {
          showAppBanner(context, e.toString(), level: BannerLevel.error);
        }
      }
    }
  }

  Future<void> _openRenameDialog(QuickTileSlot slot) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: slot.customLabel);
    final label = await showFloatingDialog<String>(
      context: context,
      onDisposed: ctrl.dispose,
      child: AlertDialog(
        title: l10n.tilesRenameTitle,
        hasFields: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(ctrl.text),
            child: Text(l10n.save),
          ),
        ],
        child: AppInputField(
          controller: ctrl,
          label: l10n.tilesRenameLabel,
          hintText: l10n.tilesRenameHint,
        ),
      ),
    );
    if (label != null && mounted) {
      await ref
          .read(zeroTierControllerProvider)
          .updateQuickTileLabel(slot.slotIndex, label);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final persisted = ref.watch(persistedStateProvider);
    final runtime = ref.watch(runtimeSnapshotProvider);
    final controller = ref.read(zeroTierControllerProvider);

    final boundHexes = persisted.tileSlots.map((s) => s.networkIdHex).toSet();
    final unbound = persisted.networks
        .where((n) => !boundHexes.contains(n.networkIdHex))
        .toList();

    return AppPageScaffold(
      title: l10n.quickTilesTitle,
      subtitle: l10n.tilesSubtitle(
        persisted.tileSlots.length,
        ZeroTierStore.maxTileSlots,
      ),
      showBack: true,
      actions: [
        if (unbound.isNotEmpty &&
            persisted.tileSlots.length < ZeroTierStore.maxTileSlots)
          IconButtonData(
            glyph: AppGlyphs.add,
            tooltip: l10n.tilesCreateNew,
            onPressed: () => _openBindDialog(unbound),
          ),
      ],
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.paddingOf(context).top + pageToolbarHeight + 8,
          16,
          MediaQuery.paddingOf(context).bottom + 24,
        ),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.tilesIntroTitle,
                  style: AppTextStyle.headline.of(context, emphasized: true),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.tilesIntroDesc(ZeroTierStore.maxTileSlots),
                  style: AppTextStyle.footnote
                      .of(context)
                      .copyWith(color: context.colorScheme.onSurfaceVariant),
                ),
                if (persisted.tileSlots.isEmpty) ...[
                  const SizedBox(height: 12),
                  if (persisted.networks.isEmpty)
                    AppPrimaryButton(
                      label: l10n.tilesGoJoin,
                      onPressed: () => Navigator.of(context).push(
                        CardPageRoute<void>(
                          builder: (_) =>
                              const JoinNetworkPage(isDesktopPlatform: false),
                        ),
                      ),
                    )
                  else if (unbound.isNotEmpty)
                    AppPrimaryButton(
                      label: l10n.tilesCreateNew,
                      onPressed: () => _openBindDialog(unbound),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (persisted.tileSlots.isEmpty)
            AppEmptyState(
              glyph: AppGlyphs.tiles,
              message: persisted.networks.isEmpty
                  ? l10n.tilesEmptyNoNet
                  : l10n.tilesEmptyNone,
            )
          else
            for (final slot in persisted.tileSlots) ...[
              Builder(
                builder: (context) {
                  final net = persisted.networks
                      .where((n) => n.networkIdHex == slot.networkIdHex)
                      .firstOrNull;
                  final label = slot.customLabel.isNotEmpty
                      ? slot.customLabel
                      : (net?.displayName ??
                            slot.networkIdHex.substring(0, 10));
                  final active =
                      runtime.activeNetworkIdHex == slot.networkIdHex &&
                      (runtime.connectionState ==
                              VpnConnectionState.connected ||
                          runtime.connectionState ==
                              VpnConnectionState.connecting);
                  return AppCard(
                    highlightBorder: active,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.tilesSlotHeader(slot.slotIndex, label),
                                    style: AppTextStyle.headline.of(
                                      context,
                                      emphasized: true,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    slot.networkIdHex,
                                    style: AppTextStyle.footnote
                                        .of(context)
                                        .copyWith(
                                          color: context
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    active
                                        ? l10n.tilesSlotActive
                                        : l10n.tilesSlotStandby,
                                    style: AppTextStyle.caption1
                                        .of(context)
                                        .copyWith(
                                          color: active
                                              ? context.colorScheme.primary
                                              : context
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.edit,
                              onPressed: () => _openRenameDialog(slot),
                              icon: const GlyphIcon(AppGlyphs.edit, size: 19),
                            ),
                            IconButton(
                              tooltip: l10n.delete,
                              onPressed: () async {
                                final ok = await showAppConfirmDialog(
                                  context: context,
                                  title: l10n.tilesRemoveTitle,
                                  message: l10n.tilesRemoveMsg(slot.slotIndex),
                                  confirmText: l10n.remove,
                                  destructive: true,
                                );
                                if (ok) {
                                  await controller.removeQuickTile(slot);
                                }
                              },
                              icon: const GlyphIcon(AppGlyphs.delete, size: 19),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        AppSecondaryButton(
                          label: l10n.tilesAddToQs,
                          onPressed: () async {
                            final msg = await controller.requestAddExistingTile(
                              slot,
                            );
                            if (context.mounted &&
                                msg != null &&
                                msg.isNotEmpty) {
                              showAppBanner(context, msg);
                            }
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
