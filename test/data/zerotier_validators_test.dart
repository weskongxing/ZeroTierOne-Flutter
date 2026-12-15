import 'package:flutter_test/flutter_test.dart';
import 'package:zerotier_one_flutter/data/zerotier_validators.dart';

void main() {
  group('ZeroTierValidators', () {
    test('normalizeNetworkId accepts 16 hex chars with formatting', () {
      expect(
        ZeroTierValidators.normalizeNetworkId(' 8056C2E2-1C00-0001 '),
        '8056c2e21c000001',
      );
      expect(ZeroTierValidators.normalizeNetworkId('8056c2e21c00000'), isNull);
      expect(ZeroTierValidators.normalizeNetworkId('8056c2e21c00000g'), isNull);
    });

    test('normalizeNodeOrMoonId accepts 10 hex chars', () {
      expect(
        ZeroTierValidators.normalizeNodeOrMoonId('AABB-CCDD-11'),
        'aabbccdd11',
      );
      expect(ZeroTierValidators.normalizeNodeOrMoonId('12345'), isNull);
    });

    test('extractNetworkIdFromQr handles raw ID and URL payloads', () {
      expect(
        ZeroTierValidators.extractNetworkIdFromQr('8056c2e21c000001'),
        '8056c2e21c000001',
      );
      expect(
        ZeroTierValidators.extractNetworkIdFromQr(
          'https://my.zerotier.com/network/8056C2E21C000001?foo=bar',
        ),
        '8056c2e21c000001',
      );
      expect(
        ZeroTierValidators.extractNetworkIdFromQr('not a zerotier qr'),
        isNull,
      );
    });

    test('IPv4 and IPv6 validation', () {
      expect(ZeroTierValidators.isValidIpv4('1.1.1.1'), isTrue);
      expect(ZeroTierValidators.isValidIpv4('256.1.1.1'), isFalse);
      expect(ZeroTierValidators.isValidIpv6('2606:4700:4700::1111'), isTrue);
      expect(ZeroTierValidators.isValidIpv6('1.1.1.1'), isFalse);
    });
  });
}
