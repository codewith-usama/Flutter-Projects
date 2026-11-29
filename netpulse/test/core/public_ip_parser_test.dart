import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:netpulse/core/network/network_probes.dart';

void main() {
  test('public IP parser accepts bounded public IPv4 and IPv6 responses', () {
    expect(parsePublicIpResponse(utf8.encode('8.8.8.8\n')), '8.8.8.8');
    expect(
      parsePublicIpResponse(utf8.encode('2606:4700:4700::1111')),
      '2606:4700:4700::1111',
    );
  });

  test(
    'public IP parser rejects private, malformed, and oversized responses',
    () {
      for (final value in ['192.168.1.1', 'not-an-address']) {
        expect(
          () => parsePublicIpResponse(utf8.encode(value)),
          throwsA(isA<ProbeFailure>()),
        );
      }
      expect(
        () => parsePublicIpResponse(List.filled(129, 65)),
        throwsA(isA<ProbeFailure>()),
      );
    },
  );
}
