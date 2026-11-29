import '../../core/errors/app_failure.dart';
import '../../file_core/domain/file_models.dart';

enum OperationStatus {
  queued,
  running,
  success,
  partialSuccess,
  failure,
  cancelled,
  interrupted,
}

final class OperationProgress {
  const OperationProgress({
    required this.stage,
    required this.message,
    this.completedUnits,
    this.totalUnits,
  });

  final String stage;
  final String message;
  final int? completedUnits;
  final int? totalUnits;

  double? get fraction {
    final completed = completedUnits;
    final total = totalUnits;
    if (completed == null || total == null || total <= 0) return null;
    return (completed / total).clamp(0, 1);
  }
}

final class OutputArtifact {
  const OutputArtifact({
    required this.id,
    required this.path,
    required this.displayName,
    required this.mimeType,
    required this.kind,
    this.sizeBytes,
  });

  final String id;
  final String path;
  final String displayName;
  final String mimeType;
  final DetectedFileKind kind;
  final int? sizeBytes;
}

final class OperationResult {
  const OperationResult({
    required this.status,
    required this.duration,
    this.outputs = const [],
    this.warnings = const [],
    this.failure,
  });

  final OperationStatus status;
  final List<OutputArtifact> outputs;
  final List<String> warnings;
  final Duration duration;
  final AppFailure? failure;

  bool get isTerminal => switch (status) {
    OperationStatus.success ||
    OperationStatus.partialSuccess ||
    OperationStatus.failure ||
    OperationStatus.cancelled ||
    OperationStatus.interrupted => true,
    _ => false,
  };
}

final class OperationEstimate {
  const OperationEstimate({this.outputBytes, this.units, this.warning});

  final int? outputBytes;
  final int? units;
  final String? warning;
}
