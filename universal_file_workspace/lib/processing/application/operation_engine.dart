import 'dart:async';

import '../../core/errors/app_failure.dart';
import '../../core/logging/app_logger.dart';
import '../../core/resource_policy/resource_policy.dart';
import '../../file_core/domain/file_models.dart';
import '../domain/operation_models.dart';
import 'cancellation.dart';

abstract interface class TempLifecycle {
  Future<String> createOperationDirectory(String operationId);
  Future<void> cleanupOperation(
    String operationId, {
    Set<String> preserve = const {},
  });
}

final class OperationContext {
  const OperationContext({
    required this.operationId,
    required this.cancellationToken,
    required this.tempLifecycle,
    required this.progressSink,
    required this.resourcePolicy,
  });

  final String operationId;
  final CancellationToken cancellationToken;
  final TempLifecycle tempLifecycle;
  final void Function(OperationProgress progress) progressSink;
  final ResourcePolicy resourcePolicy;
}

abstract interface class FileOperation {
  OperationKind get kind;
  Future<void> validate();
  Future<OperationEstimate> estimate();
  Future<OperationExecution> execute(OperationContext context);
}

final class OperationExecution {
  const OperationExecution({
    required this.outputs,
    this.warnings = const [],
    this.partial = false,
  });

  final List<OutputArtifact> outputs;
  final List<String> warnings;
  final bool partial;
}

final class OperationEngine {
  const OperationEngine(this._logger);

  final AppLogger _logger;

  Future<OperationResult> run(
    FileOperation operation,
    OperationContext context,
  ) async {
    final stopwatch = Stopwatch()..start();
    final preserve = <String>{};
    try {
      context.cancellationToken.throwIfCancelled();
      await operation.validate();
      context.cancellationToken.throwIfCancelled();
      final estimate = await operation.estimate();
      context.progressSink(
        OperationProgress(
          stage: 'prepare',
          message: estimate.warning ?? 'Preparing…',
          totalUnits: estimate.units,
        ),
      );
      await context.tempLifecycle.createOperationDirectory(context.operationId);
      context.cancellationToken.throwIfCancelled();
      final execution = await operation.execute(context);
      context.cancellationToken.throwIfCancelled();
      preserve.addAll(execution.outputs.map((output) => output.path));
      return OperationResult(
        status: execution.partial
            ? OperationStatus.partialSuccess
            : OperationStatus.success,
        outputs: execution.outputs,
        warnings: execution.warnings,
        duration: stopwatch.elapsed,
      );
    } on AppFailure catch (failure) {
      final cancelled =
          failure.code == FailureCode.operationCancelled ||
          context.cancellationToken.isCancelled;
      return OperationResult(
        status: cancelled ? OperationStatus.cancelled : OperationStatus.failure,
        failure: cancelled
            ? const AppFailure(
                FailureCode.operationCancelled,
                'The operation was cancelled.',
              )
            : failure,
        duration: stopwatch.elapsed,
      );
    } catch (error) {
      _logger.warning(
        'operation_failed',
        error: error,
        fields: {
          'kind': operation.kind.name,
          'operationId': context.operationId,
        },
      );
      return OperationResult(
        status: context.cancellationToken.isCancelled
            ? OperationStatus.cancelled
            : OperationStatus.failure,
        failure: context.cancellationToken.isCancelled
            ? const AppFailure(
                FailureCode.operationCancelled,
                'The operation was cancelled.',
              )
            : AppFailure(
                FailureCode.unknown,
                'The operation could not be completed.',
                cause: error,
              ),
        duration: stopwatch.elapsed,
      );
    } finally {
      stopwatch.stop();
      await context.tempLifecycle.cleanupOperation(
        context.operationId,
        preserve: preserve,
      );
    }
  }
}
