import 'dart:typed_data';

import '../../file_core/domain/file_models.dart';

final class CopyProgress {
  const CopyProgress({required this.operationId, required this.bytesCopied});

  final String operationId;
  final int bytesCopied;
}

final class DocumentMetadata {
  const DocumentMetadata({
    required this.uri,
    required this.displayName,
    this.mimeType,
    this.sizeBytes,
    this.modifiedAt,
    this.persistedRead = false,
    this.persistedWrite = false,
    this.canRead = true,
    this.canWrite = false,
    this.providerLabel,
  });

  final String uri;
  final String displayName;
  final String? mimeType;
  final int? sizeBytes;
  final DateTime? modifiedAt;
  final bool persistedRead;
  final bool persistedWrite;
  final bool canRead;
  final bool canWrite;
  final String? providerLabel;

  FileReference toReference({required String id}) => FileReference(
    id: id,
    uri: uri,
    displayName: displayName,
    reportedMimeType: mimeType,
    sizeBytes: sizeBytes,
    modifiedAt: modifiedAt,
    persistableReadGranted: persistedRead,
    persistableWriteGranted: persistedWrite,
    sourceKind: FileSourceKind.documentProvider,
    providerLabel: providerLabel,
  );
}

abstract interface class DocumentGateway {
  Stream<CopyProgress> get copyProgress;

  /// Free bytes reported by the app cache volume, when the platform can
  /// determine it. A null value means the provider could not report capacity.
  Future<int?> availableCacheBytes();

  Future<List<DocumentMetadata>> pickDocuments({
    required bool allowMultiple,
    List<String> mimeTypes = const ['*/*'],
  });

  Future<DocumentMetadata?> createDocument({
    required String suggestedName,
    required String mimeType,
  });

  Future<DocumentMetadata> queryMetadata(String uri);
  Future<Uint8List> readHeader(String uri, {int maxBytes = 65536});
  Future<bool> persistPermission(String uri, {bool write = false});
  Future<bool> verifyAccess(String uri, {bool write = false});
  Future<void> releasePermission(String uri);

  Future<void> copyUriToTemp({
    required String uri,
    required String targetPath,
    required String operationId,
  });

  Future<void> copyTempToUri({
    required String sourcePath,
    required String destinationUri,
    required String operationId,
  });

  Future<void> cancelCopy(String operationId);
}
