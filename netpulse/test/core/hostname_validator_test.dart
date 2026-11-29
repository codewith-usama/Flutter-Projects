import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:netpulse/core/network/hostname_validator.dart';

void main() {
  const validator = HostnameValidator();

  group('HostnameValidator', () {
    test('accepts public ASCII and punycode hostnames', () {
      expect(validator.validate('example.com'), isNull);
      expect(validator.validate('xn--bcher-kva.example'), isNull);
      expect(validator.validate('api.example.co.uk'), isNull);
    });

    test('rejects URLs, raw IPs, ports, dotless and local names', () {
      for (final value in [
        'https://example.com',
        'example.com/path',
        'example.com:443',
        '192.0.2.1',
        'localhost',
        'printer.local',
        ' example.com',
      ]) {
        expect(validator.validate(value), isNotNull, reason: value);
      }
    });

    test('rejects malformed labels', () {
      expect(validator.validate('-bad.example'), isNotNull);
      expect(validator.validate('bad-.example'), isNotNull);
      expect(validator.validate('bad_name.example'), isNotNull);
    });
  });

  group('isPublicAddress', () {
    test('accepts public IPv4 and IPv6 addresses', () {
      expect(isPublicAddress(InternetAddress('8.8.8.8')), isTrue);
      expect(isPublicAddress(InternetAddress('2606:4700:4700::1111')), isTrue);
    });

    test('rejects private, reserved, local and documentation addresses', () {
      for (final value in [
        '10.0.0.1',
        '100.64.0.1',
        '127.0.0.1',
        '169.254.1.1',
        '172.16.0.1',
        '192.168.1.1',
        '224.0.0.1',
        '::1',
        'fe80::1',
        'fc00::1',
        '2001:db8::1',
      ]) {
        expect(isPublicAddress(InternetAddress(value)), isFalse, reason: value);
      }
    });
  });
}
