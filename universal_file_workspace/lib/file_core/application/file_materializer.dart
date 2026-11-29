import 'dart:async';
import 'dart:io';

import '../../core/errors/app_failure.dart';
import '../../file_core/domain/file_models.dart';
import '../../platform/documents/document_gateway.dart';
import '../../processing/application/cancellation.dart';
import '../../processing/application/temp_file_manager.dart';
import '../../processing/domain/operation_models.dart';

final class MaterializedFile {
  const MaterializedFile({required this.path, required this.owned});

  final String path;
  final bool owned;
}

final class FileMaterializer {
  const FileMaterializer(this._gateway, this._tempManager);

  final DocumentGateway _gateway;
  final TempFileManager _tempManager;

  Future<MaterializedFile> materialize(
    FileDescriptor descriptor, {
    required String operationId,
    required CancellationToken cancellationToken,
    void Function(OperationProgress progress)? onProgress,
  }) async {
    final localPath = descriptor.localPath;
    if (localPath != null && await File(localPath).exists()) {
      return MaterializedFile(path: localPath, owned: false);
    }
    cancellationToken.throwIfCancelled();
    if (!await _gateway.verifyAccess(descriptor.reference.uri)) {
      throw const AppFailure(
        FailureCode.permissionRevoked,
        'Access to this file has expired. Select it again to continue.',
      );
    }
    await _tempManager.ensureCapacity(
      estimatedBytes: descriptor.reference.sizeBytes ?? 0,
    );
    final target = await _tempManager.allocateTempPath(
      operationId,
      descriptor.reference.displayName,
    );
    final removeCancellationListener = cancellationToken.addCancelListener(
      () => _gateway.cancelCopy(operationId),
    );
    final expectedBytes = descriptor.reference.sizeBytes;
    final progressSubscription = onProgress == null
        ? null
        : _gateway.copyProgress
              .where((progress) => progress.operationId == operationId)
              .listen(
                (progress) => onProgress(
                  OperationProgress(
                    stage: 'materialize',
                    message: 'Preparing ${descriptor.reference.displayName}…',
                    completedUnits: progress.bytesCopied,
                    totalUnits: expectedBytes,
                  ),
                ),
              );
    try {
      await _gateway.copyUriToTemp(
        uri: descriptor.reference.uri,
        targetPath: target,
        operationId: operationId,
      );
      cancellationToken.throwIfCancelled();
      return MaterializedFile(path: target, owned: true);
    } on Object {
      final partial = File(target);
      if (await partial.exists()) await partial.delete();
      rethrow;
    } finally {
      removeCancellationListener();
      await progressSubscription?.cancel();
    }
  }
}
