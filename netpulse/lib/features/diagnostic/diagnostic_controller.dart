import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/network_models.dart';
import '../../core/network/network_platform_gateway.dart';
import '../../core/network/network_probes.dart';
import '../../data/database/app_database.dart' as db;
import '../../data/providers.dart';
import '../settings/settings_controller.dart';

final networkProbesProvider = Provider<NetworkProbes>((ref) {
  final probes = NetworkProbes();
  ref.onDispose(probes.close);
  return probes;
});

class DiagnosticController extends Notifier<DiagnosticState> {
  late NetworkProbes _probes;
  late NetworkPlatformGateway _gateway;
  late db.AppDatabase _database;
  int _latestGeneration = 0;
  final _limiter = _ConcurrencyLimiter(3);

  @override
  DiagnosticState build() {
    _probes = ref.watch(networkProbesProvider);
    _gateway = ref.watch(networkGatewayProvider);
    _database = ref.watch(databaseProvider);
    ref.listen(networkSnapshotsProvider, (previous, next) {
      next.whenData((snapshot) {
        _latestGeneration = snapshot.generation;
        if (state.isRunning && state.generation != snapshot.generation) {
          _markStale();
        }
      });
    });
    return const DiagnosticState();
  }

  Future<void> run() async {
    if (state.isRunning) return;
    final snapshot = await _gateway.current();
    _latestGeneration = snapshot.generation;
    final runId = DateTime.now().microsecondsSinceEpoch.toString();
    final targets = ref
        .read(settingsControllerProvider.notifier)
        .enabledTargets;
    final checks = <DiagnosticCheck>[
      const DiagnosticCheck(
        id: 'network',
        type: CheckType.network,
        label: 'Network interface',
      ),
      const DiagnosticCheck(
        id: 'reachability',
        type: CheckType.reachability,
        label: 'Internet reachability',
      ),
      const DiagnosticCheck(
        id: 'dns',
        type: CheckType.dns,
        label: 'DNS health',
      ),
      const DiagnosticCheck(
        id: 'publicIp',
        type: CheckType.publicIp,
        label: 'Public IP (live only)',
      ),
      for (final target in targets)
        DiagnosticCheck(
          id: 'latency-${target.id}',
          type: CheckType.latency,
          label: '${target.label} TCP latency',
        ),
    ];
    state = DiagnosticState(
      isRunning: true,
      runId: runId,
      generation: snapshot.generation,
      startedAt: DateTime.now().toUtc(),
      checks: checks,
    );

    _update(
      runId,
      'network',
      outcome: snapshot.isOffline ? CheckOutcome.failure : CheckOutcome.success,
      detail: snapshot.isOffline
          ? 'No active network interface'
          : snapshot.transports.map((e) => e.name).join(', '),
      errorCategory: snapshot.isOffline ? 'offline' : null,
    );
    if (snapshot.isOffline) {
      state = state.copyWith(isRunning: false, summary: HealthSummary.offline);
      await _persist(snapshot);
      return;
    }

    await Future.wait<void>([
      _perform(runId, snapshot.generation, 'reachability', () async {
        final duration = await _probes.checkReachability();
        return ('Reachable in ${duration.inMilliseconds} ms', duration);
      }),
      _perform(runId, snapshot.generation, 'dns', () async {
        final result = await _probes.resolve('example.com');
        return (
          'Resolved ${result.addresses.length} public address${result.addresses.length == 1 ? '' : 'es'}',
          result.duration,
        );
      }),
      _perform(runId, snapshot.generation, 'publicIp', () async {
        final address = await _probes.publicIp(generation: snapshot.generation);
        return (address, null);
      }),
      for (final target in targets)
        _perform(runId, snapshot.generation, 'latency-${target.id}', () async {
          final duration = await _probes.tcpLatency(target.hostname);
          return (
            '${duration.inMilliseconds} ms · ${latencyQuality(duration)}',
            duration,
          );
        }),
    ]).timeout(
      const Duration(seconds: 15),
      onTimeout: () {
        for (final check in state.checks.where(
          (item) => item.outcome == CheckOutcome.running,
        )) {
          _update(
            runId,
            check.id,
            outcome: CheckOutcome.failure,
            detail: 'Overall diagnostic timeout',
            errorCategory: 'timeout',
          );
        }
        return <void>[];
      },
    );

    if (state.runId != runId) {
      return;
    }
    if (state.summary == HealthSummary.networkChanged) {
      await _persist(snapshot);
      return;
    }
    final summary = _summarize(state.checks);
    state = state.copyWith(isRunning: false, summary: summary);
    await _persist(snapshot);
  }

  Future<void> _perform(
    String runId,
    int generation,
    String checkId,
    Future<(String, Duration?)> Function() operation,
  ) async {
    _update(runId, checkId, outcome: CheckOutcome.running, detail: 'Checking…');
    try {
      final result = await _limiter.run(operation);
      if (!_isCurrent(runId, generation)) return;
      final warning =
          checkId.startsWith('latency-') &&
          result.$2 != null &&
          result.$2!.inMilliseconds >= 180;
      _update(
        runId,
        checkId,
        outcome: warning ? CheckOutcome.warning : CheckOutcome.success,
        detail: result.$1,
        latency: result.$2,
      );
    } on ProbeFailure catch (failure) {
      if (!_isCurrent(runId, generation)) return;
      _update(
        runId,
        checkId,
        outcome: CheckOutcome.failure,
        detail: failure.message,
        errorCategory: failure.category,
      );
    } catch (_) {
      if (!_isCurrent(runId, generation)) return;
      _update(
        runId,
        checkId,
        outcome: CheckOutcome.failure,
        detail: 'The check could not be completed.',
        errorCategory: 'unknown',
      );
    }
  }

  bool _isCurrent(String runId, int generation) {
    if (state.runId != runId ||
        !state.isRunning ||
        _latestGeneration != generation) {
      _markStale();
      return false;
    }
    return true;
  }

  void _markStale() {
    if (!state.isRunning) return;
    state = state.copyWith(
      isRunning: false,
      summary: HealthSummary.networkChanged,
      checks: [
        for (final check in state.checks)
          if (check.outcome == CheckOutcome.pending ||
              check.outcome == CheckOutcome.running)
            check.copyWith(
              outcome: CheckOutcome.stale,
              detail: 'Discarded after the active network changed',
            )
          else
            check,
      ],
    );
  }

  void _update(
    String runId,
    String id, {
    required CheckOutcome outcome,
    String? detail,
    Duration? latency,
    String? errorCategory,
  }) {
    if (state.runId != runId) return;
    state = state.copyWith(
      checks: [
        for (final check in state.checks)
          if (check.id == id)
            check.copyWith(
              outcome: outcome,
              detail: detail,
              latency: latency,
              errorCategory: errorCategory,
            )
          else
            check,
      ],
    );
  }

  HealthSummary _summarize(List<DiagnosticCheck> checks) {
    DiagnosticCheck byId(String id) =>
        checks.firstWhere((check) => check.id == id);
    if (byId('network').outcome == CheckOutcome.failure) {
      return HealthSummary.offline;
    }
    if (byId('reachability').outcome == CheckOutcome.failure) {
      return HealthSummary.unreachable;
    }
    if (byId('dns').outcome == CheckOutcome.failure) {
      return HealthSummary.dnsIssue;
    }
    if (checks
        .where((check) => check.type == CheckType.latency)
        .any((check) => check.outcome == CheckOutcome.warning)) {
      return HealthSummary.highLatency;
    }
    if (checks.any((check) => check.outcome == CheckOutcome.failure)) {
      return HealthSummary.partialFailures;
    }
    return HealthSummary.healthy;
  }

  Future<void> _persist(NetworkSnapshot snapshot) async {
    final startedAt = state.startedAt;
    final summary = state.summary;
    if (startedAt == null || summary == null) return;
    final settings = ref.read(settingsControllerProvider);
    await _database.saveDiagnostic(
      startedAt: startedAt,
      transport: snapshot.primaryTransport.name,
      summary: summary.name,
      networkChanged: summary == HealthSummary.networkChanged,
      retentionDays: settings.retentionDays,
      sessionLimit: settings.maxSessions,
      checks: [
        for (final check in state.checks)
          db.DiagnosticChecksCompanion.insert(
            sessionId: 0,
            type: check.type.name,
            label: check.label,
            outcome: check.outcome.name,
            latencyMs: Value(check.latency?.inMilliseconds),
            errorCategory: Value(check.errorCategory),
          ),
      ],
    );
  }
}

final diagnosticControllerProvider =
    NotifierProvider<DiagnosticController, DiagnosticState>(
      DiagnosticController.new,
    );

class _ConcurrencyLimiter {
  _ConcurrencyLimiter(this.maximum);
  final int maximum;
  int _active = 0;
  final List<Completer<void>> _waiting = [];

  Future<T> run<T>(Future<T> Function() operation) async {
    if (_active >= maximum) {
      final ready = Completer<void>();
      _waiting.add(ready);
      await ready.future;
    }
    _active++;
    try {
      return await operation();
    } finally {
      _active--;
      if (_waiting.isNotEmpty) {
        _waiting.removeAt(0).complete();
      }
    }
  }
}
