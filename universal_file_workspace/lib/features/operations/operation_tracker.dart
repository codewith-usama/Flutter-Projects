import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../file_core/domain/file_models.dart';
import '../../processing/application/processing_coordinator.dart';
import '../../processing/domain/operation_models.dart';

final class TrackedOperation {
  const TrackedOperation({
    required this.id,
    required this.kind,
    required this.status,
    this.progress,
    this.result,
  });

  final String id;
  final OperationKind kind;
  final OperationStatus status;
  final OperationProgress? progress;
  final OperationResult? result;

  TrackedOperation copyWith({
    OperationStatus? status,
    OperationProgress? progress,
    OperationResult? result,
  }) => TrackedOperation(
    id: id,
    kind: kind,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    result: result ?? this.result,
  );
}

final operationTrackerProvider =
    NotifierProvider<OperationTracker, List<TrackedOperation>>(
      OperationTracker.new,
    );

final class OperationTracker extends Notifier<List<TrackedOperation>> {
  final Map<String, OperationHandle> _handles = {};

  @override
  List<TrackedOperation> build() => const [];

  Future<OperationResult> track(
    OperationHandle handle,
    OperationKind kind,
  ) async {
    _handles[handle.id] = handle;
    state = [
      TrackedOperation(
        id: handle.id,
        kind: kind,
        status: OperationStatus.running,
      ),
      ...state.where((operation) => operation.id != handle.id),
    ];
    final result = await handle.result;
    _handles.remove(handle.id);
    state = [
      for (final operation in state)
        if (operation.id == handle.id)
          operation.copyWith(status: result.status, result: result)
        else
          operation,
    ];
    return result;
  }

  void report(String id, OperationProgress progress) {
    state = [
      for (final operation in state)
        operation.id == id ? operation.copyWith(progress: progress) : operation,
    ];
  }

  void cancel(String id) => _handles[id]?.cancel();

  void dismiss(String id) {
    if (_handles.containsKey(id)) return;
    state = state.where((operation) => operation.id != id).toList();
  }
}
