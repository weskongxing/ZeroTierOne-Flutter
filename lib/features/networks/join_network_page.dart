import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/icons/icons.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../data/models.dart';
import '../../data/zerotier_validators.dart';
import '../../l10n/app_localizations.dart';
import '../../platform/android/android_qr_scanner_page.dart';
import '../../providers/app_providers.dart';
import '../../ui/icons/app_glyphs.dart';
import '../../ui/widgets/app_widgets.dart';

class JoinNetworkPage extends ConsumerStatefulWidget {
  const JoinNetworkPage({super.key, required this.isDesktopPlatform});

  final bool isDesktopPlatform;

  @override
  ConsumerState<JoinNetworkPage> createState() => _JoinNetworkPageState();
}

class _JoinNetworkPageState extends ConsumerState<JoinNetworkPage> {
  final _networkIdController = TextEditingController();
  final _v4PrimaryController = TextEditingController();
  final _v4SecondaryController = TextEditingController();
  final _v6PrimaryController = TextEditingController();
  final _v6SecondaryController = TextEditingController();

  bool _connectImmediately = true;
  bool _routeViaZeroTier = false;
  DnsMode _dnsMode = DnsMode.noDns;

  @override
  void dispose() {
    _networkIdController.dispose();
    _v4PrimaryController.dispose();
    _v4SecondaryController.dispose();
    _v6PrimaryController.dispose();
    _v6SecondaryController.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final l10n = AppLocalizations.of(context);
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final hex = ZeroTierValidators.filterHex(data?.text ?? '', 16);
    if (!mounted) return;
    if (hex.isNotEmpty) {
      setState(() => _networkIdController.text = hex);
    } else {
      showAppBanner(context, l10n.clipboardNoHex, level: BannerLevel.warning);
    }
  }

  Future<void> _handleScanQr() async {
    final l10n = AppLocalizations.of(context);
    final scannedId = await Navigator.of(context).push<String>(
      CardPageRoute<String>(builder: (_) => const AndroidQrScannerPage()),
    );
    if (!mounted || scannedId == null) return;
    if (!ZeroTierValidators.isValidNetworkId(scannedId)) {
      showAppBanner(
        context,
        l10n.qrInvalidNetworkId,
        level: BannerLevel.warning,
      );
      return;
    }

    setState(() => _networkIdController.text = scannedId);
    final canAutoJoin =
        _dnsMode != DnsMode.customDns ||
        [
          _v4PrimaryController.text,
          _v4SecondaryController.text,
          _v6PrimaryController.text,
          _v6SecondaryController.text,
        ].any((s) => s.trim().isNotEmpty);
    if (canAutoJoin) {
      await _submit();
    } else {
      showAppBanner(context, l10n.qrScannedId(scannedId));
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final idRaw = _networkIdController.text.trim();
    if (!ZeroTierValidators.isValidNetworkId(idRaw)) {
      showAppBanner(
        context,
        l10n.msgInvalidNetworkId,
        level: BannerLevel.error,
      );
      return;
    }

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

    final controller = ref.read(zeroTierControllerProvider);
    final savedId = await controller.saveNetwork(
      networkIdRaw: idRaw,
      routeViaZeroTier: _routeViaZeroTier,
      dnsMode: _dnsMode,
      dnsV4Primary: _v4PrimaryController.text,
      dnsV4Secondary: _v4SecondaryController.text,
      dnsV6Primary: _v6PrimaryController.text,
      dnsV6Secondary: _v6SecondaryController.text,
    );
    if (!mounted || savedId == null) return;
    showAppBanner(context, l10n.msgNetworkSaved(savedId));
    if (_connectImmediately) {
      await controller.connectNetwork(savedId);
    }
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final trimmed = _networkIdController.text.trim();
    final idValid = ZeroTierValidators.isValidNetworkId(trimmed);

    return AppPageScaffold(
      title: l10n.joinNetwork,
      showBack: true,
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.paddingOf(context).top + pageToolbarHeight + 8,
          16,
          MediaQuery.paddingOf(context).bottom + 32,
        ),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Network ID',
                        style: AppTextStyle.subheadline
                            .of(context, emphasized: true)
                            .copyWith(color: context.colorScheme.primary),
                      ),
                    ),
                    if (!widget.isDesktopPlatform)
                      AppActionChip(
                        glyph: AppGlyphs.qrScan,
                        label: l10n.scanQrShort,
                        onPressed: _handleScanQr,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                AppInputField(
                  controller: _networkIdController,
                  hintText: l10n.networkIdHint,
                  errorText: trimmed.isNotEmpty && !idValid
                      ? l10n.msgInvalidNetworkId
                      : null,
                  onChanged: (raw) {
                    final cleaned = ZeroTierValidators.filterHex(raw, 16);
                    if (cleaned != raw) {
                      _networkIdController.value = TextEditingValue(
                        text: cleaned,
                        selection: TextSelection.collapsed(
                          offset: cleaned.length,
                        ),
                      );
                    }
                    setState(() {});
                  },
                  suffixIcon: IconButton(
                    tooltip: l10n.pasteFromClipboard,
                    onPressed: _pasteFromClipboard,
                    icon: const GlyphIcon(Glyphs.paste, size: 18),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppGroupedSection(
            title: l10n.sectionConnectRoute,
            children: [
              AppSwitchRow(
                title: l10n.connectImmediatelyTitle,
                description: l10n.connectImmediatelyDesc,
                value: _connectImmediately,
                onChanged: (v) => setState(() => _connectImmediately = v),
              ),
              if (!Platform.isMacOS)
                AppSwitchRow(
                  title: l10n.defaultRouteTitle,
                  description: l10n.defaultRouteDesc,
                  value: _routeViaZeroTier,
                  onChanged: (v) => setState(() => _routeViaZeroTier = v),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (!Platform.isMacOS)
            AppGroupedSection(
              title: l10n.sectionDns,
              children: [
                AppOptionRow<DnsMode>(
                  title: l10n.dnsModeTitle,
                  description: l10n.dnsModeDesc,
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
                        .copyWith(color: context.colorScheme.primary),
                  ),
                  const SizedBox(height: 10),
                  AppInputField(
                    controller: _v4PrimaryController,
                    label: l10n.dnsV4Primary,
                    hintText: '1.1.1.1',
                    onChanged: (_) => setState(() {}),
                    errorText:
                        _v4PrimaryController.text.trim().isNotEmpty &&
                            !ZeroTierValidators.isValidIpv4(
                              _v4PrimaryController.text,
                            )
                        ? l10n.msgInvalidIpv4Dns
                        : null,
                  ),
                  const SizedBox(height: 10),
                  AppInputField(
                    controller: _v4SecondaryController,
                    label: l10n.dnsV4SecondaryOpt,
                    hintText: '8.8.8.8',
                    onChanged: (_) => setState(() {}),
                    errorText:
                        _v4SecondaryController.text.trim().isNotEmpty &&
                            !ZeroTierValidators.isValidIpv4(
                              _v4SecondaryController.text,
                            )
                        ? l10n.msgInvalidIpv4Dns
                        : null,
                  ),
                  const SizedBox(height: 10),
                  AppInputField(
                    controller: _v6PrimaryController,
                    label: l10n.dnsV6PrimaryOpt,
                    hintText: '2606:4700:4700::1111',
                    onChanged: (_) => setState(() {}),
                    errorText:
                        _v6PrimaryController.text.trim().isNotEmpty &&
                            !ZeroTierValidators.isValidIpv6(
                              _v6PrimaryController.text,
                            )
                        ? l10n.msgInvalidIpv6Dns
                        : null,
                  ),
                  const SizedBox(height: 10),
                  AppInputField(
                    controller: _v6SecondaryController,
                    label: l10n.dnsV6SecondaryOpt,
                    hintText: '2001:4860:4860::8888',
                    onChanged: (_) => setState(() {}),
                    errorText:
                        _v6SecondaryController.text.trim().isNotEmpty &&
                            !ZeroTierValidators.isValidIpv6(
                              _v6SecondaryController.text,
                            )
                        ? l10n.msgInvalidIpv6Dns
                        : null,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: AppSecondaryButton(
                  label: l10n.cancel,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppPrimaryButton(
                  label: _connectImmediately
                      ? l10n.joinAndConnect
                      : l10n.saveNetwork,
                  onPressed: idValid ? _submit : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
