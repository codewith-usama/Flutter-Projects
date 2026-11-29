import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../core/logging/app_logger.dart';
import '../core/resource_policy/resource_policy.dart';
import '../core/utils/id_generator.dart';
import '../engines/image/image_engine.dart';
import '../engines/pdf/pdf_engine.dart';
import '../engines/text/text_engine.dart';
import '../file_core/application/capability_resolver.dart';
import '../file_core/application/file_materializer.dart';
import '../file_core/application/format_detector.dart';
import '../file_core/application/output_naming_service.dart';
import '../file_core/domain/file_models.dart';
import '../persistence/database/app_database.dart';
import '../persistence/repositories/operation_history_repository.dart';
import '../persistence/repositories/recent_files_repository.dart';
import '../persistence/repositories/settings_repository.dart';
import '../platform/documents/document_gateway.dart';
import '../platform/documents/document_gateway_android.dart';
import '../processing/application/cancellation.dart';
import '../processing/application/operation_engine.dart';
import '../processing/application/operation_queue.dart';
import '../processing/application/processing_coordinator.dart';
import '../processing/application/temp_file_manager.dart';
import '../processing/domain/operation_models.dart';

final loggerProvider = Provider<AppLogger>((ref) => const RedactingLogger());
final resourcePolicyProvider = Provider<ResourcePolicy>(
  (ref) => const ResourcePolicy(),
);
final idGeneratorProvider = Provider<IdGenerator>((ref) => IdGenerator());
final formatDetectorProvider = Provider<FormatDetector>(
  (ref) => const FormatDetector(),
);
final capabilityResolverProvider = Provider<CapabilityResolver>(
  (ref) => const CapabilityResolver(),
);
final outputNamingProvider = Provider<OutputNamingService>(
  (ref) => const OutputNamingService(),
);

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.defaults();
  ref.onDispose(database.close);
  return database;
});

final documentGatewayProvider = Provider<DocumentGateway>((ref) {
  final gateway = AndroidDocumentGateway();
  ref.onDispose(gateway.dispose);
  return gateway;
});
final tempManagerProvider = Provider<TempFileManager>(
  (ref) => TempFileManager(
    ref.watch(resourcePolicyProvider),
    ref.watch(outputNamingProvider),
    ref.watch(documentGatewayProvider).availableCacheBytes,
  ),
);
final recentFilesRepositoryProvider = Provider<RecentFilesRepository>(
  (ref) => RecentFilesRepository(ref.watch(databaseProvider)),
);
final operationHistoryRepositoryProvider = Provider<OperationHistoryRepository>(
  (ref) => OperationHistoryRepository(ref.watch(databaseProvider)),
);
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(),
);
final fileMaterializerProvider = Provider<FileMaterializer>(
  (ref) => FileMaterializer(
    ref.watch(documentGatewayProvider),
    ref.watch(tempManagerProvider),
  ),
);
final imageEngineProvider = Provider<ImageEngine>(
  (ref) => ImageEngine(ref.watch(resourcePolicyProvider)),
);
final pdfEngineProvider = Provider<PdfEngine>(
  (ref) => PdfEngine(ref.watch(resourcePolicyProvider)),
);
final textEngineProvider = Provider<TextEngine>((ref) => const TextEngine());
typedef TextFileLoader = Future<DecodedText> Function(String path);
final textFileLoaderProvider = Provider<TextFileLoader>(
  (ref) => ref.watch(textEngineProvider).read,
);
final operationQueueProvider = Provider<OperationQueue>(
  (ref) => OperationQueue(
    maxConcurrent: ref.watch(resourcePolicyProvider).maxConcurrentHeavyJobs,
  ),
);
final operationEngineProvider = Provider<OperationEngine>(
  (ref) => OperationEngine(ref.watch(loggerProvider)),
);
final processingCoordinatorProvider = Provider<ProcessingCoordinator>(
  (ref) => ProcessingCoordinator(
    ref.watch(fileMaterializerProvider),
    ref.watch(tempManagerProvider),
    ref.watch(operationEngineProvider),
    ref.watch(operationQueueProvider),
    ref.watch(operationHistoryRepositoryProvider),
    ref.watch(imageEngineProvider),
    ref.watch(pdfEngineProvider),
    ref.watch(textEngineProvider),
    ref.watch(resourcePolicyProvider),
    ref.watch(outputNamingProvider),
    ref.watch(idGeneratorProvider),
  ),
);

final recentFilesProvider = StreamProvider<List<FileDescriptor>>(
  (ref) => ref.watch(recentFilesRepositoryProvider).watchAll(),
);
final operationHistoryProvider = StreamProvider<List<OperationRecordRow>>(
  (ref) => ref.watch(operationHistoryRepositoryProvider).watchAll(),
);

final workspaceServiceProvider = Provider<WorkspaceService>(
  (ref) => WorkspaceService(
    ref.watch(documentGatewayProvider),
    ref.watch(recentFilesRepositoryProvider),
    ref.watch(formatDetectorProvider),
    ref.watch(idGeneratorProvider),
    ref.watch(fileMaterializerProvider),
  ),
);

final artifactServiceProvider = Provider<ArtifactService>(
  (ref) => ArtifactService(
    ref.watch(documentGatewayProvider),
    ref.watch(idGeneratorProvider),
  ),
);

final appInitializationProvider = FutureProvider<void>((ref) async {
  await ref.read(tempManagerProvider).initialize();
  await ref.read(operationHistoryRepositoryProvider).recoverInterrupted();
  final settings = await ref.read(settingsRepositoryProvider).load();
  await ref
      .read(operationHistoryRepositoryProvider)
      .prune(Duration(days: settings.historyRetentionDays));
  await ref.read(workspaceServiceProvider).verifySavedAccess();
});

final class WorkspaceService {
  WorkspaceService(
    this._gateway,
    this._recents,
    this._detector,
    this._ids,
    this._materializer,
  );

  final DocumentGateway _gateway;
  final RecentFilesRepository _recents;
  final FormatDetector _detector;
  final IdGenerator _ids;
  final FileMaterializer _materializer;

  Future<List<FileDescriptor>> pick({
    required bool multiple,
    List<String> mimeTypes = const ['*/*'],
  }) async {
    final selected = await _gateway.pickDocuments(
      allowMultiple: multiple,
      mimeTypes: mimeTypes,
    );
    final files = <FileDescriptor>[];
    for (final metadata in selected) {
      final header = await _gateway.readHeader(metadata.uri);
      final format = _detector.detect(
        displayName: metadata.displayName,
        reportedMimeType: metadata.mimeType,
        headerBytes: header,
      );
      final descriptor = FileDescriptor(
        reference: metadata.toReference(id: _ids.next('file')),
        format: format,
        lastOpenedAt: DateTime.now(),
      );
      await _recents.save(descriptor);
      files.add(descriptor);
    }
    return files;
  }

  Future<FileDescriptor> materialize(FileDescriptor descriptor) async {
    if (descriptor.hasReadableLocalFile) return descriptor;
    final operationId = _ids.next('preview');
    final materialized = await _materializer.materialize(
      descriptor,
      operationId: operationId,
      cancellationToken: CancellationToken(),
    );
    return descriptor.copyWith(localPath: materialized.path);
  }

  Future<FileDescriptor> addGenerated(OutputArtifact artifact) async {
    final descriptor = FileDescriptor(
      reference: FileReference(
        id: artifact.id,
        uri: artifact.path,
        displayName: artifact.displayName,
        reportedMimeType: artifact.mimeType,
        sizeBytes: artifact.sizeBytes,
        modifiedAt: DateTime.now(),
        persistableReadGranted: true,
        persistableWriteGranted: true,
        sourceKind: FileSourceKind.generated,
      ),
      format: DetectedFormat(
        kind: artifact.kind,
        confidence: DetectionConfidence.high,
        mime: artifact.mimeType,
        extension: artifact.displayName.split('.').last.toLowerCase(),
        signatureMatched: true,
      ),
      localPath: artifact.path,
      lastOpenedAt: DateTime.now(),
    );
    await _recents.save(descriptor);
    return descriptor;
  }

  Future<void> verifySavedAccess() async {
    final saved = await _recents.watchAll().first;
    for (final file in saved) {
      final available = file.reference.sourceKind == FileSourceKind.generated
          ? await File(file.reference.uri).exists()
          : await _gateway.verifyAccess(file.reference.uri);
      if (available == file.accessExpired) {
        await _recents.markExpired(file.reference.id, !available);
      }
    }
  }

  Future<void> remove(FileDescriptor file) async {
    await _recents.remove(file.reference.id);
    if (file.reference.sourceKind == FileSourceKind.documentProvider) {
      final stillReferenced = (await _recents.watchAll().first).any(
        (other) => other.reference.uri == file.reference.uri,
      );
      if (!stillReferenced) {
        await _gateway.releasePermission(file.reference.uri);
      }
    }
  }

  Future<void> clearRecents() async {
    final files = await _recents.watchAll().first;
    await _recents.clear();
    final released = <String>{};
    for (final file in files) {
      if (file.reference.sourceKind == FileSourceKind.documentProvider &&
          released.add(file.reference.uri)) {
        await _gateway.releasePermission(file.reference.uri);
      }
    }
  }
}

final class ArtifactService {
  const ArtifactService(this._gateway, this._ids);

  final DocumentGateway _gateway;
  final IdGenerator _ids;

  Future<bool> save(OutputArtifact artifact) async {
    final destination = await _gateway.createDocument(
      suggestedName: artifact.displayName,
      mimeType: artifact.mimeType,
    );
    if (destination == null) return false;
    await _gateway.copyTempToUri(
      sourcePath: artifact.path,
      destinationUri: destination.uri,
      operationId: _ids.next('export'),
    );
    return true;
  }

  Future<void> share(List<OutputArtifact> artifacts) async {
    if (artifacts.isEmpty) return;
    await SharePlus.instance.share(
      ShareParams(
        files: [
          for (final artifact in artifacts)
            XFile(
              artifact.path,
              mimeType: artifact.mimeType,
              name: artifact.displayName,
            ),
        ],
      ),
    );
  }
}
