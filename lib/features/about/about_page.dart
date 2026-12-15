import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/app_providers.dart';
import '../../ui/widgets/app_widgets.dart';

class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appVersion = ref.watch(appVersionProvider);
    final l10n = AppLocalizations.of(context);
    final runtime = ref.watch(runtimeSnapshotProvider);
    final colorScheme = context.colorScheme;

    return AppPageScaffold(
      title: l10n.about,
      showBack: true,
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.paddingOf(context).top + pageToolbarHeight + 8,
          16,
          MediaQuery.paddingOf(context).bottom + 24,
        ),
        children: [
          AppCard(
            child: Row(
              children: [
                ClipRSuperellipse(
                  borderRadius: const BorderRadius.all(Radius.circular(16)),
                  child: Image.asset(
                    'assets/images/app_icon.png',
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.appName,
                        style: AppTextStyle.title2.of(context, emphasized: true),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${l10n.appVersionLabel(appVersion)} · ${l10n.coreVersionLabel(runtime.coreVersion)}',
                        style: AppTextStyle.subheadline
                            .of(context)
                            .copyWith(color: colorScheme.primary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.aboutAttributionTitle,
                  style: AppTextStyle.subheadline
                      .of(context, emphasized: true)
                      .copyWith(color: colorScheme.primary),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.aboutAttributionBody,
                  style: AppTextStyle.footnote
                      .of(context)
                      .copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppGroupedSection(
            title: l10n.openSourceLicenses,
            children: const [
              AppActionRow(
                title: 'ZeroTierOne (v1.12.2)',
                description: 'BSL 1.1 / Apache-2.0 · ZeroTier, Inc. & kaaass',
              ),
              AppActionRow(
                title: 'prism_ui (FlClash Liquid Glass)',
                description: 'GPL-3.0 · chen08209 / FlClash',
              ),
              AppActionRow(
                title: 'Wintun (v0.14.1)',
                description: 'GPL-2.0 / Prebuilt Signed Driver · WireGuard LLC',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
