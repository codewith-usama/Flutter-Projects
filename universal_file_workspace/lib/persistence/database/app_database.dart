import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class RecentFileRows extends Table {
  TextColumn get id => text()();
  TextColumn get uri => text()();
  TextColumn get displayName => text()();
  TextColumn get reportedMimeType => text().nullable()();
  TextColumn get detectedKind => text()();
  IntColumn get sizeBytes => integer().nullable()();
  IntColumn get modifiedAtMillis => integer().nullable()();
  BoolColumn get persistedRead =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get persistedWrite =>
      boolean().withDefault(const Constant(false))();
  TextColumn get sourceKind => text()();
  TextColumn get providerLabel => text().nullable()();
  BoolColumn get accessExpired =>
      boolean().withDefault(const Constant(false))();
  IntColumn get lastOpenedMillis => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class OperationRecordRows extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  IntColumn get startedAtMillis => integer()();
  IntColumn get completedAtMillis => integer().nullable()();
  TextColumn get status => text()();
  IntColumn get inputCount => integer()();
  IntColumn get outputCount => integer().withDefault(const Constant(0))();
  TextColumn get formatSummary => text().nullable()();
  IntColumn get durationMillis => integer().nullable()();
  TextColumn get errorCategory => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class OperationOutputRows extends Table {
  TextColumn get id => text()();
  TextColumn get operationId => text().references(OperationRecordRows, #id)();
  TextColumn get displayName => text()();
  TextColumn get mimeType => text()();
  TextColumn get managedPath => text().nullable()();
  TextColumn get destinationUri => text().nullable()();
  IntColumn get createdAtMillis => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [RecentFileRows, OperationRecordRows, OperationOutputRows],
)
final class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.defaults() : super(driftDatabase(name: 'fileworkbench'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      // Schema v1 is intentionally explicit so future upgrades have a stable
      // migration origin rather than recreating or dropping user history.
      if (from < 1) await migrator.createAll();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Stream<List<RecentFileRow>> watchRecentFiles({int limit = 40}) =>
      (select(recentFileRows)
            ..orderBy([(row) => OrderingTerm.desc(row.lastOpenedMillis)])
            ..limit(limit))
          .watch();

  Future<void> upsertRecent(RecentFileRowsCompanion entry) =>
      into(recentFileRows).insertOnConflictUpdate(entry);

  Future<void> markRecentExpired(String id, bool expired) =>
      (update(recentFileRows)..where((row) => row.id.equals(id))).write(
        RecentFileRowsCompanion(accessExpired: Value(expired)),
      );

  Future<void> removeRecent(String id) =>
      (delete(recentFileRows)..where((row) => row.id.equals(id))).go();

  Future<void> clearRecents() => delete(recentFileRows).go();

  Stream<List<OperationRecordRow>> watchOperations({int limit = 100}) =>
      (select(operationRecordRows)
            ..orderBy([(row) => OrderingTerm.desc(row.startedAtMillis)])
            ..limit(limit))
          .watch();

  Future<void> startOperation(OperationRecordRowsCompanion row) =>
      into(operationRecordRows).insert(row);

  Future<void> finishOperation(
    String id, {
    required String status,
    required int outputCount,
    required int durationMillis,
    String? errorCategory,
  }) => (update(operationRecordRows)..where((row) => row.id.equals(id))).write(
    OperationRecordRowsCompanion(
      completedAtMillis: Value(DateTime.now().millisecondsSinceEpoch),
      status: Value(status),
      outputCount: Value(outputCount),
      durationMillis: Value(durationMillis),
      errorCategory: Value(errorCategory),
    ),
  );

  Future<void> addOutput(OperationOutputRowsCompanion row) =>
      into(operationOutputRows).insert(row);

  Future<int> recoverInterruptedOperations() =>
      (update(
        operationRecordRows,
      )..where((row) => row.status.isIn(const ['queued', 'running']))).write(
        OperationRecordRowsCompanion(
          status: const Value('interrupted'),
          completedAtMillis: Value(DateTime.now().millisecondsSinceEpoch),
        ),
      );

  Future<void> scrubOperationOutputReferences() =>
      update(operationOutputRows).write(
        const OperationOutputRowsCompanion(
          managedPath: Value(null),
          destinationUri: Value(null),
        ),
      );

  Future<void> pruneHistory(Duration retention) async {
    final cutoff = DateTime.now().subtract(retention).millisecondsSinceEpoch;
    final expired = await (select(
      operationRecordRows,
    )..where((row) => row.startedAtMillis.isSmallerThanValue(cutoff))).get();
    if (expired.isEmpty) return;
    await batch((batch) {
      for (final row in expired) {
        batch.deleteWhere(
          operationOutputRows,
          (output) => output.operationId.equals(row.id),
        );
        batch.deleteWhere(
          operationRecordRows,
          (operation) => operation.id.equals(row.id),
        );
      }
    });
  }

  Future<void> clearHistory() async {
    await transaction(() async {
      await delete(operationOutputRows).go();
      await delete(operationRecordRows).go();
    });
  }
}
