import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../file_core/domain/file_models.dart';
import '../../processing/application/processing_coordinator.dart';
import '../../processing/domain/operation_models.dart';
import 'operation_tracker.dart';
import 'result_screen.dart';

Future<OperationResult> runTrackedOperation({
  required BuildContext context,
  required WidgetRef ref,
  required OperationKind kind,
  required OperationHandle Function(
    void Function(OperationProgress progress) onProgress,
  )
  start,
}) async {
  final tracker = ref.read(operationTrackerProvider.notifier);
  late OperationHandle handle;
  handle = start((progress) => tracker.report(handle.id, progress));
  final result = await tracker.track(handle, kind);
  if (context.mounted) {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ResultScreen(result: result)),
    );
  }
  return result;
}
