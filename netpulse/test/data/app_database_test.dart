import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netpulse/data/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => database.close());

  test(
    'diagnostic history retains only the configured newest sessions',
    () async {
      for (var i = 0; i < 4; i++) {
        await database.saveDiagnostic(
          startedAt: DateTime.utc(2026, 9, 19, 12, i),
          transport: 'wifi',
          summary: 'healthy',
          networkChanged: false,
          retentionDays: 3650,
          sessionLimit: 3,
          checks: [
            DiagnosticChecksCompanion.insert(
              sessionId: 0,
              type: 'latency',
              label: 'Cloudflare TCP latency',
              outcome: 'success',
              latencyMs: const Value(42),
            ),
          ],
        );
      }

      final history = await database.recentDiagnostics();
      expect(history, hasLength(3));
      expect(
        history.first.session.startedAt.toUtc(),
        DateTime.utc(2026, 9, 19, 12, 3),
      );
      expect(history.first.checks.single.latencyMs, 42);
    },
  );

  test('clear deletes sessions and cascade-linked checks', () async {
    await database.saveDiagnostic(
      startedAt: DateTime.now().toUtc(),
      transport: 'cellular',
      summary: 'offline',
      networkChanged: false,
      checks: [
        DiagnosticChecksCompanion.insert(
          sessionId: 0,
          type: 'network',
          label: 'Network interface',
          outcome: 'failure',
        ),
      ],
    );
    await database.clearDiagnostics();
    expect(await database.recentDiagnostics(), isEmpty);
    expect(await database.select(database.diagnosticChecks).get(), isEmpty);
  });

  test('DNS lookup stores explicit hostname results only', () async {
    await database.saveDnsLookup(
      hostname: 'example.com',
      createdAt: DateTime.now().toUtc(),
      durationMs: 12,
      outcome: 'success',
      addresses: const ['93.184.216.34', '2606:2800:220:1:248:1893:25c8:1946'],
    );
    final history = await database.recentDnsLookups();
    expect(history.single.lookup.hostname, 'example.com');
    expect(
      history.single.answers.map((item) => item.family),
      containsAll(['IPv4', 'IPv6']),
    );
  });
}
