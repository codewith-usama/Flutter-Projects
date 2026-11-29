import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_file_workspace/file_core/domain/file_models.dart';
import 'package:universal_file_workspace/persistence/database/app_database.dart';
import 'package:universal_file_workspace/persistence/repositories/operation_history_repository.dart';
import 'package:universal_file_workspace/persistence/repositories/recent_files_repository.dart';
import 'package:universal_file_workspace/processing/domain/operation_models.dart';

import '../support/test_files.dart';

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  group('database schema and recents', () {
    test('migration creates all Phase 1 tables', () async {
      final rows = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
          )
          .get();
      final names = rows.map((row) => row.read<String>('name')).toSet();
      expect(
        names,
        containsAll({
          'recent_file_rows',
          'operation_record_rows',
          'operation_output_rows',
        }),
      );
    });

    test('recents store metadata only and newest item sorts first', () async {
      final repository = RecentFilesRepository(database);
      await repository.save(testFile(id: 'old', name: 'old.pdf'));
      await Future<void>.delayed(const Duration(milliseconds: 2));
      await repository.save(
        testFile(id: 'new', name: 'new.png', kind: DetectedFileKind.png),
      );
      final files = await repository.watchAll().first;
      expect(files.map((file) => file.reference.id), ['new', 'old']);
      expect(files.first.reference.uri, 'content://tests/sample');
      final columns = await database
          .customSelect('PRAGMA table_info(recent_file_rows)')
          .get();
      final names = columns.map((row) => row.read<String>('name'));
      expect(names, isNot(contains('bytes')));
      expect(names, isNot(contains('content')));
    });

    test('revoked access can be marked and removed safely', () async {
      final repository = RecentFilesRepository(database);
      await repository.save(testFile(id: 'revoked'));
      await repository.markExpired('revoked', true);
      expect((await repository.watchAll().first).single.accessExpired, isTrue);
      await repository.remove('revoked');
      expect(await repository.watchAll().first, isEmpty);
    });

    test('generated files restore their managed local path', () async {
      final repository = RecentFilesRepository(database);
      await repository.save(
        testFile(
          id: 'generated',
          uri: '/managed/result.pdf',
          localPath: '/managed/result.pdf',
          source: FileSourceKind.generated,
        ),
      );
      final restored = (await repository.watchAll().first).single;
      expect(restored.localPath, '/managed/result.pdf');
      expect(restored.reference.sourceKind, FileSourceKind.generated);
    });
  });

  group('operation history', () {
    test('records terminal result and its output metadata', () async {
      final repository = OperationHistoryRepository(database);
      await repository.start(
        id: 'op',
        kind: OperationKind.mergePdf,
        inputCount: 2,
      );
      await repository.finish(
        'op',
        const OperationResult(
          status: OperationStatus.success,
          duration: Duration(milliseconds: 15),
          outputs: [
            OutputArtifact(
              id: 'output',
              path: '/managed/merged.pdf',
              displayName: 'merged.pdf',
              mimeType: 'application/pdf',
              kind: DetectedFileKind.pdf,
              sizeBytes: 123,
            ),
          ],
        ),
      );
      final row = (await repository.watchAll().first).single;
      expect(row.status, OperationStatus.success.name);
      expect(row.outputCount, 1);
      expect(row.durationMillis, 15);
      final outputs = await database.select(database.operationOutputRows).get();
      expect(outputs.single.managedPath, null);
      expect(outputs.single.destinationUri, null);
    });

    test(
      'startup recovery marks running and queued rows interrupted',
      () async {
        for (final entry in [('running', 'one'), ('queued', 'two')]) {
          await database.startOperation(
            OperationRecordRowsCompanion.insert(
              id: entry.$2,
              kind: OperationKind.export.name,
              startedAtMillis: DateTime.now().millisecondsSinceEpoch,
              status: entry.$1,
              inputCount: 1,
            ),
          );
        }
        expect(await database.recoverInterruptedOperations(), 2);
        final rows = await database.select(database.operationRecordRows).get();
        expect(rows.map((row) => row.status).toSet(), {'interrupted'});
        expect(rows.every((row) => row.completedAtMillis != null), isTrue);
      },
    );

    test('startup recovery scrubs legacy output paths and URIs', () async {
      await database.startOperation(
        OperationRecordRowsCompanion.insert(
          id: 'legacy',
          kind: OperationKind.export.name,
          startedAtMillis: DateTime.now().millisecondsSinceEpoch,
          status: OperationStatus.success.name,
          inputCount: 1,
        ),
      );
      await database.addOutput(
        OperationOutputRowsCompanion.insert(
          id: 'legacy-output',
          operationId: 'legacy',
          displayName: 'result.pdf',
          mimeType: 'application/pdf',
          managedPath: const Value('/private/cache/result.pdf'),
          destinationUri: const Value('content://provider/private'),
          createdAtMillis: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      await OperationHistoryRepository(database).recoverInterrupted();
      final output =
          (await database.select(database.operationOutputRows).get()).single;
      expect(output.managedPath, null);
      expect(output.destinationUri, null);
    });

    test('retention deletes expired operation records and outputs', () async {
      final old = DateTime.now().subtract(const Duration(days: 60));
      await database.startOperation(
        OperationRecordRowsCompanion.insert(
          id: 'old',
          kind: OperationKind.export.name,
          startedAtMillis: old.millisecondsSinceEpoch,
          status: OperationStatus.success.name,
          inputCount: 1,
        ),
      );
      await database.addOutput(
        OperationOutputRowsCompanion.insert(
          id: 'output',
          operationId: 'old',
          displayName: 'old.pdf',
          mimeType: 'application/pdf',
          managedPath: const Value('/managed/old.pdf'),
          createdAtMillis: old.millisecondsSinceEpoch,
        ),
      );
      await database.pruneHistory(const Duration(days: 30));
      expect(
        await database.select(database.operationRecordRows).get(),
        isEmpty,
      );
      expect(
        await database.select(database.operationOutputRows).get(),
        isEmpty,
      );
    });

    test('clear history leaves recents intact', () async {
      await RecentFilesRepository(database).save(testFile());
      final history = OperationHistoryRepository(database);
      await history.start(id: 'op', kind: OperationKind.export, inputCount: 1);
      await history.clear();
      expect(await history.watchAll().first, isEmpty);
      expect(
        await RecentFilesRepository(database).watchAll().first,
        hasLength(1),
      );
    });
  });
}
