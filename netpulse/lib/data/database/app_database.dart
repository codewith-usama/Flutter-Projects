import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class DiagnosticSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get startedAt => dateTime()();
  TextColumn get transport => text()();
  TextColumn get summary => text()();
  BoolColumn get networkChanged =>
      boolean().withDefault(const Constant(false))();
}

class DiagnosticChecks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId => integer().references(
    DiagnosticSessions,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get type => text()();
  TextColumn get label => text()();
  TextColumn get outcome => text()();
  IntColumn get latencyMs => integer().nullable()();
  TextColumn get errorCategory => text().nullable()();
}

class DnsLookups extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get hostname => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get durationMs => integer()();
  TextColumn get outcome => text()();
  TextColumn get errorCategory => text().nullable()();
}

class DnsAnswers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get lookupId =>
      integer().references(DnsLookups, #id, onDelete: KeyAction.cascade)();
  TextColumn get address => text()();
  TextColumn get family => text()();
}

class SessionWithChecks {
  const SessionWithChecks(this.session, this.checks);
  final DiagnosticSession session;
  final List<DiagnosticCheck> checks;
}

class LookupWithAnswers {
  const LookupWithAnswers(this.lookup, this.answers);
  final DnsLookup lookup;
  final List<DnsAnswer> answers;
}

@DriftDatabase(
  tables: [DiagnosticSessions, DiagnosticChecks, DnsLookups, DnsAnswers],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'netpulse'));
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  Future<int> saveDiagnostic({
    required DateTime startedAt,
    required String transport,
    required String summary,
    required bool networkChanged,
    required List<DiagnosticChecksCompanion> checks,
    int retentionDays = 30,
    int sessionLimit = 100,
  }) => transaction(() async {
    final sessionId = await into(diagnosticSessions).insert(
      DiagnosticSessionsCompanion.insert(
        startedAt: startedAt.toUtc(),
        transport: transport,
        summary: summary,
        networkChanged: Value(networkChanged),
      ),
    );
    for (final check in checks) {
      await into(
        diagnosticChecks,
      ).insert(check.copyWith(sessionId: Value(sessionId)));
    }
    await _pruneDiagnostics(
      retentionDays: retentionDays,
      sessionLimit: sessionLimit,
    );
    return sessionId;
  });

  Future<List<SessionWithChecks>> recentDiagnostics({int limit = 100}) async {
    final sessions =
        await (select(diagnosticSessions)
              ..orderBy([(row) => OrderingTerm.desc(row.startedAt)])
              ..limit(limit))
            .get();
    final result = <SessionWithChecks>[];
    for (final session in sessions) {
      final checks = await (select(
        diagnosticChecks,
      )..where((row) => row.sessionId.equals(session.id))).get();
      result.add(SessionWithChecks(session, checks));
    }
    return result;
  }

  Future<void> clearDiagnostics() => transaction(() async {
    await delete(diagnosticChecks).go();
    await delete(diagnosticSessions).go();
  });

  Future<void> clearAllHistory() => transaction(() async {
    await delete(diagnosticChecks).go();
    await delete(diagnosticSessions).go();
    await delete(dnsAnswers).go();
    await delete(dnsLookups).go();
  });

  Future<int> saveDnsLookup({
    required String hostname,
    required DateTime createdAt,
    required int durationMs,
    required String outcome,
    String? errorCategory,
    required List<String> addresses,
  }) => transaction(() async {
    final lookupId = await into(dnsLookups).insert(
      DnsLookupsCompanion.insert(
        hostname: hostname,
        createdAt: createdAt.toUtc(),
        durationMs: durationMs,
        outcome: outcome,
        errorCategory: Value(errorCategory),
      ),
    );
    for (final address in addresses) {
      await into(dnsAnswers).insert(
        DnsAnswersCompanion.insert(
          lookupId: lookupId,
          address: address,
          family: address.contains(':') ? 'IPv6' : 'IPv4',
        ),
      );
    }
    await _pruneDns();
    return lookupId;
  });

  Future<List<LookupWithAnswers>> recentDnsLookups({int limit = 20}) async {
    final lookups =
        await (select(dnsLookups)
              ..orderBy([(row) => OrderingTerm.desc(row.createdAt)])
              ..limit(limit))
            .get();
    final result = <LookupWithAnswers>[];
    for (final lookup in lookups) {
      final answers = await (select(
        dnsAnswers,
      )..where((row) => row.lookupId.equals(lookup.id))).get();
      result.add(LookupWithAnswers(lookup, answers));
    }
    return result;
  }

  Future<void> _pruneDiagnostics({
    required int retentionDays,
    required int sessionLimit,
  }) async {
    final cutoff = DateTime.now().toUtc().subtract(
      Duration(days: retentionDays),
    );
    await (delete(
      diagnosticSessions,
    )..where((row) => row.startedAt.isSmallerThanValue(cutoff))).go();
    final keep =
        await (selectOnly(diagnosticSessions)
              ..addColumns([diagnosticSessions.id])
              ..orderBy([OrderingTerm.desc(diagnosticSessions.startedAt)])
              ..limit(sessionLimit))
            .map((row) => row.read(diagnosticSessions.id)!)
            .get();
    if (keep.isNotEmpty) {
      await (delete(
        diagnosticSessions,
      )..where((row) => row.id.isNotIn(keep))).go();
    }
  }

  Future<void> _pruneDns() async {
    final cutoff = DateTime.now().toUtc().subtract(const Duration(days: 30));
    await (delete(
      dnsLookups,
    )..where((row) => row.createdAt.isSmallerThanValue(cutoff))).go();
    final keep =
        await (selectOnly(dnsLookups)
              ..addColumns([dnsLookups.id])
              ..orderBy([OrderingTerm.desc(dnsLookups.createdAt)])
              ..limit(20))
            .map((row) => row.read(dnsLookups.id)!)
            .get();
    if (keep.isNotEmpty) {
      await (delete(dnsLookups)..where((row) => row.id.isNotIn(keep))).go();
    }
  }
}
