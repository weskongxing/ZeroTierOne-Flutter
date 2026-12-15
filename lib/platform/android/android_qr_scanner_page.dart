import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../core/qr_image_decoder.dart';
import '../../data/zerotier_validators.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/icons/app_glyphs.dart';
import '../../ui/widgets/app_widgets.dart';

/// Android QR Scanner page supporting both live camera scanning (with flashlight)
/// and gallery image picking (works even on camera-less emulators like MuMu).
class AndroidQrScannerPage extends StatefulWidget {
  const AndroidQrScannerPage({super.key});

  @override
  State<AndroidQrScannerPage> createState() => _AndroidQrScannerPageState();
}

class _AndroidQrScannerPageState extends State<AndroidQrScannerPage> {
  final MobileScannerController _scannerController = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.normal,
  );
  bool _handled = false;
  bool _torchOn = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  void _onBarcodeDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final id = ZeroTierValidators.extractNetworkIdFromQr(barcode.rawValue);
      if (id != null) {
        _handled = true;
        Navigator.of(context).pop(id);
        return;
      }
    }
  }

  Future<void> _pickImageFromGallery() async {
    final l10n = AppLocalizations.of(context);
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result == null || result.files.isEmpty || !mounted) return;
    final file = result.files.first;
    final bytes =
        file.bytes ?? (file.path != null ? await File(file.path!).readAsBytes() : null);
    if (!mounted || bytes == null) return;

    final raw = QrImageDecoder.decodeImageBytes(bytes);
    if (raw == null) {
      showAppBanner(context, l10n.qrNotFoundInImage,
          level: BannerLevel.warning);
      return;
    }
    final id = ZeroTierValidators.extractNetworkIdFromQr(raw);
    if (id == null) {
      showAppBanner(context, l10n.qrInvalidNetworkId,
          level: BannerLevel.warning);
      return;
    }
    _handled = true;
    Navigator.of(context).pop(id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPageScaffold(
      title: l10n.scanQrCode,
      showBack: true,
      actions: [
        IconButtonData(
          glyph: AppGlyphs.flash,
          tooltip: l10n.qrToggleFlash,
          isSelected: _torchOn,
          onPressed: () async {
            await _scannerController.toggleTorch();
            if (mounted) {
              setState(() => _torchOn = !_torchOn);
            }
          },
        ),
        IconButtonData(
          glyph: AppGlyphs.image,
          tooltip: l10n.qrPickFromGallery,
          onPressed: _pickImageFromGallery,
        ),
      ],
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: _onBarcodeDetect,
            errorBuilder: (context, error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppEmptyState(
                      glyph: AppGlyphs.qrScan,
                      message: l10n.qrScanHint,
                    ),
                    const SizedBox(height: 12),
                    AppPrimaryButton(
                      glyph: AppGlyphs.image,
                      label: l10n.qrPickFromGallery,
                      onPressed: _pickImageFromGallery,
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Framing overlay & gallery button at bottom
          IgnorePointer(
            child: Center(
              child: Container(
                width: 240,
                height: 240,
                decoration: ShapeDecoration(
                  shape: AppShape.xl.copyWith(
                    side: BorderSide(
                      color: context.colorScheme.primary,
                      width: 2.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: MediaQuery.paddingOf(context).bottom + 32,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.qrScanHint,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.footnote
                      .of(context, emphasized: true)
                      .copyWith(color: Colors.white),
                ),
                const SizedBox(height: 14),
                AppPrimaryButton(
                  glyph: AppGlyphs.image,
                  label: l10n.qrPickFromGallery,
                  onPressed: _pickImageFromGallery,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
