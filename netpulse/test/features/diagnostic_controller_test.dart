import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netpulse/core/network/network_models.dart';
import 'package:netpulse/core/network/network_platform_gateway.dart';
import 'package:netpulse/core/network/network_probes.dart';
import 'package:netpulse/data/database/app_database.dart';
import 'package:netpulse/data/providers.dart';
import 'package:netpulse/features/diagnostic/diagnostic_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const online = NetworkSnapshot(
    generation: 7,
    transports: {NetworkTransport.wifi},
    localAddresses: ['192.168.1.10'],
    dnsServers: ['8.8.8.8'],
    hasInternetCapability: true,
    isValidated: true,
  );

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'healthy run updates every row and persists non-sensitive facts',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final probes = _FakeProbes();
      final container = _container(database, probes, _FakeGateway(online));
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container.read(diagnosticControllerProvider.notifier).run();
      final state = container.read(diagnosticControllerProvider);
      expect(state.summary, HealthSummary.healthy);
      expect(state.isRunning, isFalse);
      expect(state.checks, hasLength(7));
      expect(
        state.checks.where((check) => check.outcome == CheckOutcome.success),
        hasLength(7),
      );
      expect(probes.maximumActive, lessThanOrEqualTo(3));

      final history = await database.recentDiagnostics();
      expect(history, hasLength(1));
      expect(history.single.session.summary, 'healthy');
      expect(
        history.single.checks.map((check) => check.label),
        isNot(contains('8.8.8.8')),
      );
    },
  );

  test('offline run stops without starting external probes', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final probes = _FakeProbes();
    final offline = NetworkSnapshot.offline(generation: 2);
    final container = _container(database, probes, _FakeGateway(offline));
    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    await container.read(diagnosticControllerProvider.notifier).run();
    final state = container.read(diagnosticControllerProvider);
    expect(state.summary, HealthSummary.offline);
    expect(probes.totalStarted, 0);
    expect(
      (await database.recentDiagnostics()).single.session.summary,
      'offline',
    );
  });

  test('summary prioritizes unreachable over independent failures', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final probes = _FakeProbes(reachabilityFailure: true, dnsFailure: true);
    final container = _container(database, probes, _FakeGateway(online));
    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    await container.read(diagnosticControllerProvider.notifier).run();
    expect(
      container.read(diagnosticControllerProvider).summary,
      HealthSummary.unreachable,
    );
  });

  test('network generation change makes unfinished results stale', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final gate = Completer<void>();
    final probes = _FakeProbes(gate: gate);
    final gateway = _FakeGateway(online);
    final changes = StreamController<NetworkSnapshot>.broadcast();
    final container = _container(
      database,
      probes,
      gateway,
      stream: changes.stream,
    );
    final networkSubscription = container.listen(
      networkSnapshotsProvider,
      (_, _) {},
      fireImmediately: true,
    );
    addTearDown(() async {
      networkSubscription.close();
      container.dispose();
      await changes.close();
      await database.close();
    });

    container.read(diagnosticControllerProvider);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    changes.add(online);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    final run = container.read(diagnosticControllerProvider.notifier).run();
    while (probes.totalStarted == 0) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    changes.add(
      const NetworkSnapshot(
        generation: 8,
        transports: {NetworkTransport.cellular},
        localAddresses: [],
        dnsServers: [],
        hasInternetCapability: true,
        isValidated: true,
      ),
    );
    for (var attempt = 0; attempt < 100; attempt++) {
      if (container.read(networkSnapshotsProvider).value?.generation == 8) {
        break;
      }
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    expect(container.read(networkSnapshotsProvider).value?.generation, 8);
    for (var attempt = 0; attempt < 100; attempt++) {
      if (container.read(diagnosticControllerProvider).summary ==
          HealthSummary.networkChanged) {
        break;
      }
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    gate.complete();
    await run;

    final state = container.read(diagnosticControllerProvider);
    expect(state.summary, HealthSummary.networkChanged);
    expect(
      state.checks.any((check) => check.outcome == CheckOutcome.stale),
      isTrue,
    );
    expect(
      (await database.recentDiagnostics()).single.session.networkChanged,
      isTrue,
    );
  });
}

ProviderContainer _container(
  AppDatabase database,
  NetworkProbes probes,
  NetworkPlatformGateway gateway, {
  Stream<NetworkSnapshot>? stream,
}) => ProviderContainer(
  overrides: [
    databaseProvider.overrideWithValue(database),
    networkProbesProvider.overrideWithValue(probes),
    networkGatewayProvider.overrideWithValue(gateway),
    if (stream != null)
      networkSnapshotsProvider.overrideWith((ref) => stream)
    else
      networkSnapshotsProvider.overrideWith((ref) => gateway.watch()),
  ],
);

class _FakeGateway implements NetworkPlatformGateway {
  _FakeGateway(this.snapshot);
  final NetworkSnapshot snapshot;

  @override
  Future<NetworkSnapshot> current() async => snapshot;

  @override
  Stream<NetworkSnapshot> watch() => Stream.value(snapshot);
}

class _FakeProbes extends NetworkProbes {
  _FakeProbes({
    this.reachabilityFailure = false,
    this.dnsFailure = false,
    this.gate,
  });

  final bool reachabilityFailure;
  final bool dnsFailure;
  final Completer<void>? gate;
  int active = 0;
  int maximumActive = 0;
  int totalStarted = 0;

  Future<T> _tracked<T>(T Function() result) async {
    active++;
    totalStarted++;
    if (active > maximumActive) maximumActive = active;
    try {
      if (gate != null) {
        await gate!.future;
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }
      return result();
    } finally {
      active--;
    }
  }

  @override
  Future<Duration> checkReachability() => _tracked(() {
    if (reachabilityFailure) {
      throw const ProbeFailure('offline', 'Not reachable.');
    }
    return const Duration(milliseconds: 20);
  });

  @override
  Future<String> publicIp({int? generation}) => _tracked(() => '8.8.8.8');

  @override
  Future<DnsProbeResult> resolve(String hostname) => _tracked(() {
    if (dnsFailure) throw const ProbeFailure('dns', 'DNS failed.');
    return DnsProbeResult([
      InternetAddress('93.184.216.34'),
    ], const Duration(milliseconds: 12));
  });

  @override
  Future<Duration> tcpLatency(String hostname, {int port = 443}) =>
      _tracked(() => const Duration(milliseconds: 40));

  @override
  void close() {}
}
