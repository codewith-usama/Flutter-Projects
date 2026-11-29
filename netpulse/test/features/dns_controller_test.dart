import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netpulse/core/network/network_probes.dart';
import 'package:netpulse/data/database/app_database.dart';
import 'package:netpulse/data/providers.dart';
import 'package:netpulse/features/diagnostic/diagnostic_controller.dart';
import 'package:netpulse/features/dns/dns_controller.dart';

void main() {
  test('invalid input is rejected before a probe starts', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final probes = _DnsProbes();
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        networkProbesProvider.overrideWithValue(probes),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    await container
        .read(dnsControllerProvider.notifier)
        .lookup('https://example.com');
    expect(container.read(dnsControllerProvider).validationError, isNotNull);
    expect(probes.calls, 0);
  });

  test(
    'successful lookup groups a result state and saves explicit history',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final probes = _DnsProbes();
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(database),
          networkProbesProvider.overrideWithValue(probes),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container
          .read(dnsControllerProvider.notifier)
          .lookup('example.com');
      final state = container.read(dnsControllerProvider);
      expect(state.failure, isNull);
      expect(state.addresses, hasLength(2));
      expect(state.duration, const Duration(milliseconds: 9));
      expect((await database.recentDnsLookups()).single.answers, hasLength(2));
    },
  );

  test('typed probe failure is presented without raw exception text', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final probes = _DnsProbes(fail: true);
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        networkProbesProvider.overrideWithValue(probes),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    await container
        .read(dnsControllerProvider.notifier)
        .lookup('missing.example');
    expect(container.read(dnsControllerProvider).failure, 'DNS lookup failed.');
    final saved = (await database.recentDnsLookups()).single.lookup;
    expect(saved.errorCategory, 'dns');
    expect(saved.outcome, 'failure');
  });
}

class _DnsProbes extends NetworkProbes {
  _DnsProbes({this.fail = false});
  final bool fail;
  int calls = 0;

  @override
  Future<DnsProbeResult> resolve(String hostname) async {
    calls++;
    if (fail) throw const ProbeFailure('dns', 'DNS lookup failed.');
    return DnsProbeResult([
      InternetAddress('93.184.216.34'),
      InternetAddress('2606:2800:220:1:248:1893:25c8:1946'),
    ], const Duration(milliseconds: 9));
  }

  @override
  void close() {}
}
