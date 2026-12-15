import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:zxing2/qrcode.dart';

import '../data/zerotier_validators.dart';

class QrImageDecoder {
  /// Decodes raw QR text from encoded PNG/JPG/BMP/WebP image bytes.
  static String? decodeImageBytes(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;

    // Limit extreme resolutions to keep decoding fast and memory bounded.
    final image = (decoded.width > 1280 || decoded.height > 1280)
        ? img.copyResize(
            decoded,
            width: decoded.width >= decoded.height ? 1280 : null,
            height: decoded.height > decoded.width ? 1280 : null,
          )
        : decoded;

    final pixels = Int32List(image.width * image.height);
    var idx = 0;
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final p = image.getPixel(x, y);
        final a = p.a.toInt().clamp(0, 255);
        final r = p.r.toInt().clamp(0, 255);
        final g = p.g.toInt().clamp(0, 255);
        final b = p.b.toInt().clamp(0, 255);
        pixels[idx++] = (a << 24) | (r << 16) | (g << 8) | b;
      }
    }

    final source = RGBLuminanceSource(image.width, image.height, pixels);
    final reader = QRCodeReader();

    try {
      final result = reader.decode(BinaryBitmap(HybridBinarizer(source)));
      if (result.text.trim().isNotEmpty) return result.text;
    } catch (_) {}

    try {
      final result =
          reader.decode(BinaryBitmap(GlobalHistogramBinarizer(source)));
      if (result.text.trim().isNotEmpty) return result.text;
    } catch (_) {}

    return null;
  }

  /// Extracts a valid 16-digit ZeroTier Network ID from an encoded image.
  static String? extractNetworkIdFromImageBytes(Uint8List bytes) {
    final raw = decodeImageBytes(bytes);
    return ZeroTierValidators.extractNetworkIdFromQr(raw);
  }
}
