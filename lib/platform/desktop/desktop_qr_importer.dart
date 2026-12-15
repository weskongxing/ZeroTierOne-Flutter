import 'dart:ffi' as ffi;
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:file_picker/file_picker.dart';

import '../../core/qr_image_decoder.dart';
import '../../data/zerotier_validators.dart';

class QrImportResult {
  const QrImportResult({
    this.networkIdHex,
    this.cancelled = false,
    this.noQrFound = false,
    this.noClipboardImage = false,
  });

  final String? networkIdHex;
  final bool cancelled;
  final bool noQrFound;
  final bool noClipboardImage;
}

/// Desktop QR importer supporting local image files (PNG/JPG/BMP/WebP) and
/// direct Windows clipboard bitmap / PNG images without extra native plugins.
class DesktopQrImporter {
  static Future<QrImportResult> pickAndDecodeQrImage() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (picked == null || picked.files.isEmpty) {
      return const QrImportResult(cancelled: true);
    }
    final file = picked.files.first;
    final bytes =
        file.bytes ?? (file.path != null ? await File(file.path!).readAsBytes() : null);
    if (bytes == null) {
      return const QrImportResult(noQrFound: true);
    }
    return _decodeBytes(bytes);
  }

  static Future<QrImportResult> decodeFromClipboard() async {
    Uint8List? imageBytes;
    if (Platform.isWindows) {
      imageBytes = _readWindowsClipboardImageBytes();
    }
    if (imageBytes == null || imageBytes.isEmpty) {
      return const QrImportResult(noClipboardImage: true);
    }
    return _decodeBytes(imageBytes);
  }

  static QrImportResult _decodeBytes(Uint8List bytes) {
    final raw = QrImageDecoder.decodeImageBytes(bytes);
    if (raw == null) return const QrImportResult(noQrFound: true);
    final id = ZeroTierValidators.extractNetworkIdFromQr(raw);
    if (id == null) return const QrImportResult();
    return QrImportResult(networkIdHex: id);
  }

  static Uint8List? _readWindowsClipboardImageBytes() {
    final user32 = ffi.DynamicLibrary.open('user32.dll');
    final kernel32 = ffi.DynamicLibrary.open('kernel32.dll');

    final openClipboard = user32.lookupFunction<
        ffi.Int32 Function(ffi.IntPtr),
        int Function(int)>('OpenClipboard');
    final closeClipboard =
        user32.lookupFunction<ffi.Int32 Function(), int Function()>(
            'CloseClipboard');
    final getClipboardData = user32.lookupFunction<
        ffi.IntPtr Function(ffi.Uint32),
        int Function(int)>('GetClipboardData');
    final registerClipboardFormatW = user32.lookupFunction<
        ffi.Uint32 Function(ffi.Pointer<Utf16>),
        int Function(ffi.Pointer<Utf16>)>('RegisterClipboardFormatW');
    final globalLock = kernel32.lookupFunction<
        ffi.Pointer<ffi.Uint8> Function(ffi.IntPtr),
        ffi.Pointer<ffi.Uint8> Function(int)>('GlobalLock');
    final globalUnlock = kernel32.lookupFunction<
        ffi.Int32 Function(ffi.IntPtr),
        int Function(int)>('GlobalUnlock');
    final globalSize = kernel32.lookupFunction<
        ffi.IntPtr Function(ffi.IntPtr),
        int Function(int)>('GlobalSize');

    if (openClipboard(0) == 0) return null;
    try {
      // 1. Try PNG format first
      final pngName = 'PNG'.toNativeUtf16();
      int cfPng = 0;
      try {
        cfPng = registerClipboardFormatW(pngName);
      } finally {
        calloc.free(pngName);
      }
      if (cfPng != 0) {
        final handle = getClipboardData(cfPng);
        if (handle != 0) {
          final size = globalSize(handle);
          final ptr = globalLock(handle);
          if (ptr != ffi.nullptr && size > 0) {
            try {
              return Uint8List.fromList(ptr.asTypedList(size));
            } finally {
              globalUnlock(handle);
            }
          }
        }
      }

      // 2. Fallback to CF_DIB (8): wrap with a 14-byte BMP file header
      const cfDib = 8;
      final dibHandle = getClipboardData(cfDib);
      if (dibHandle == 0) return null;
      final dibSize = globalSize(dibHandle);
      final dibPtr = globalLock(dibHandle);
      if (dibPtr == ffi.nullptr || dibSize < 40) return null;
      try {
        final dib = dibPtr.asTypedList(dibSize);
        final dibView = ByteData.sublistView(dib);
        final biSize = dibView.getUint32(0, Endian.little);
        final bitCount = dibView.getUint16(14, Endian.little);
        final clrUsed = dibView.getUint32(32, Endian.little);
        final paletteBytes = bitCount <= 8
            ? ((clrUsed != 0 ? clrUsed : (1 << bitCount)) * 4)
            : 0;
        final pixelOffset = 14 + biSize + paletteBytes;
        final totalSize = 14 + dibSize;
        final bmp = Uint8List(totalSize);
        final hdr = ByteData.sublistView(bmp);
        bmp[0] = 0x42; // 'B'
        bmp[1] = 0x4D; // 'M'
        hdr.setUint32(2, totalSize, Endian.little);
        hdr.setUint32(10, pixelOffset, Endian.little);
        bmp.setRange(14, totalSize, dib);
        return bmp;
      } finally {
        globalUnlock(dibHandle);
      }
    } finally {
      closeClipboard();
    }
  }
}
