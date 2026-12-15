import 'dart:io';

class ZeroTierValidators {
  static final RegExp _hex16 = RegExp(r'^[0-9a-fA-F]{16}$');
  static final RegExp _hex10 = RegExp(r'^[0-9a-fA-F]{10}$');
  static final RegExp _embeddedHex16 =
      RegExp(r'(?<![0-9a-fA-F])([0-9a-fA-F]{16})(?![0-9a-fA-F])');

  static bool isValidNetworkId(String input) {
    final cleaned = input.trim();
    if (!_hex16.hasMatch(cleaned)) return false;
    return cleaned.toLowerCase() != '0000000000000000';
  }

  static String? normalizeNetworkId(String input) {
    final cleaned = input.replaceAll(RegExp(r'[\s\-]+'), '').toLowerCase();
    return isValidNetworkId(cleaned) ? cleaned : null;
  }

  static bool isValidNodeOrMoonId(String input) {
    final cleaned = input.trim();
    if (!_hex10.hasMatch(cleaned)) return false;
    return cleaned.toLowerCase() != '0000000000';
  }

  static String? normalizeNodeOrMoonId(String input) {
    final cleaned = input.replaceAll(RegExp(r'[\s\-]+'), '').toLowerCase();
    return isValidNodeOrMoonId(cleaned) ? cleaned : null;
  }

  static bool isValidIpv4(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return false;
    final addr = InternetAddress.tryParse(trimmed);
    return addr != null && addr.type == InternetAddressType.IPv4;
  }

  static bool isValidIpv6(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return false;
    final addr = InternetAddress.tryParse(trimmed);
    return addr != null && addr.type == InternetAddressType.IPv6;
  }

  /// Extracts a valid 16-digit hexadecimal ZeroTier Network ID from QR content
  /// (supports raw IDs, hyphen/whitespace-separated IDs, or URLs containing IDs).
  static String? extractNetworkIdFromQr(String? rawText) {
    final text = rawText?.trim() ?? '';
    if (text.isEmpty) return null;
    final compact = text.replaceAll(RegExp(r'[\s\-]+'), '');
    if (isValidNetworkId(compact)) {
      return compact.toLowerCase();
    }
    final match = _embeddedHex16.firstMatch(text)?.group(1);
    if (match != null && isValidNetworkId(match)) {
      return match.toLowerCase();
    }
    return null;
  }

  static String filterHex(String raw, int maxLength) {
    final buf = StringBuffer();
    for (final code in raw.codeUnits) {
      if (buf.length >= maxLength) break;
      final isDigit = code >= 0x30 && code <= 0x39;
      final isUpper = code >= 0x41 && code <= 0x46;
      final isLower = code >= 0x61 && code <= 0x66;
      if (isDigit || isUpper || isLower) {
        buf.writeCharCode(isUpper ? code + 32 : code);
      }
    }
    return buf.toString();
  }
}
