import 'package:drift/drift.dart';

import '../../file_core/domain/file_models.dart';
import '../../processing/domain/operation_models.dart';
import '../database/app_database.dart';

final class OperationHistoryRepository {
  const OperationHistoryRepository(this._database);

  final AppDatabase _database;

  Stream<List<OperationRecordRow>> watchAll() => _database.watchOperations();

  Future<void> start({
    required String id,
    required OperationKind kind,
    required int inputCount,
    String? formatSummary,
  }) => _database.startOperation(
    OperationRecordRowsCompanion.insert(
      id: id,
      kind: kind.name,
      startedAtMillis: DateTime.now().millisecondsSinceEpoch,
      status: OperationStatus.running.name,
      inputCount: inputCount,
      formatSummary: Value(formatSummary),
    ),
  );

  Future<void> finish(String id, OperationResult result) async {
    await _database.finishOperation(
      id,
      status: result.status.name,
      outputCount: result.outputs.length,
      durationMillis: result.duration.inMilliseconds,
      errorCategory: result.failure?.code.name,
    );
    for (final output in result.outputs) {
      await _database.addOutput(
        OperationOutputRowsCompanion.insert(
          id: output.id,
          operationId: id,
          displayName: output.displayName,
          mimeType: output.mimeType,
          createdAtMillis: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    }
  }

  Future<int> recoverInterrupted() async {
    // Older development builds briefly persisted managed cache paths. They are
    // not needed for history and are scrubbed defensively at every startup.
    await _database.scrubOperationOutputReferences();
    return _database.recoverInterruptedOperations();
  }

  Future<void> prune(Duration retention) => _database.pruneHistory(retention);
  Future<void> clear() => _database.clearHistory();
}
