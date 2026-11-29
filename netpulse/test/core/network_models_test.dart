import 'package:flutter_test/flutter_test.dart';
import 'package:netpulse/core/network/network_models.dart';
import 'package:netpulse/core/network/network_probes.dart';

void main() {
  test(
    'snapshot preserves transports and applies deterministic precedence',
    () {
      final snapshot = NetworkSnapshot.fromMap({
        'generation': 4,
        'transports': ['wifi', 'vpn'],
        'localAddresses': ['192.168.1.2'],
        'dnsServers': ['8.8.8.8'],
        'hasInternetCapability': true,
        'isValidated': true,
      });
      expect(snapshot.generation, 4);
      expect(snapshot.transports, {
        NetworkTransport.wifi,
        NetworkTransport.vpn,
      });
      expect(snapshot.primaryTransport, NetworkTransport.vpn);
      expect(snapshot.isOffline, isFalse);
    },
  );

  test('empty transport mapping becomes offline', () {
    final snapshot = NetworkSnapshot.fromMap(const {});
    expect(snapshot.primaryTransport, NetworkTransport.offline);
  });

  test('TCP latency quality thresholds are centralized and bounded', () {
    expect(latencyQuality(const Duration(milliseconds: 79)), 'Low');
    expect(latencyQuality(const Duration(milliseconds: 80)), 'Moderate');
    expect(latencyQuality(const Duration(milliseconds: 179)), 'Moderate');
    expect(latencyQuality(const Duration(milliseconds: 180)), 'High');
  });

  test('diagnostic values copy immutably', () {
    const check = DiagnosticCheck(
      id: 'dns',
      type: CheckType.dns,
      label: 'DNS health',
    );
    final completed = check.copyWith(
      outcome: CheckOutcome.success,
      detail: 'Resolved',
      latency: const Duration(milliseconds: 10),
    );
    expect(check.outcome, CheckOutcome.pending);
    expect(completed.outcome, CheckOutcome.success);
    expect(completed.detail, 'Resolved');

    final state = const DiagnosticState().copyWith(
      isRunning: true,
      checks: [completed],
      summary: HealthSummary.healthy,
    );
    expect(state.isRunning, isTrue);
    expect(state.checks.single.latency?.inMilliseconds, 10);
    expect(state.summary?.label, 'Connection appears healthy');
  });
}
