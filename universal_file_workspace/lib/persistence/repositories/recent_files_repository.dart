import 'package:drift/drift.dart';

import '../../file_core/domain/file_models.dart';
import '../database/app_database.dart';

final class RecentFilesRepository {
  const RecentFilesRepository(this._database);

  final AppDatabase _database;

  Stream<List<FileDescriptor>> watchAll() => _database.watchRecentFiles().map(
    (rows) => rows.map(_fromRow).toList(growable: false),
  );

  Future<void> save(FileDescriptor descriptor) => _database.upsertRecent(
    RecentFileRowsCompanion.insert(
      id: descriptor.reference.id,
      uri: descriptor.reference.uri,
      displayName: descriptor.reference.displayName,
      reportedMimeType: Value(descriptor.reference.reportedMimeType),
      detectedKind: descriptor.format.kind.name,
      sizeBytes: Value(descriptor.reference.sizeBytes),
      modifiedAtMillis: Value(
        descriptor.reference.modifiedAt?.millisecondsSinceEpoch,
      ),
      persistedRead: Value(descriptor.reference.persistableReadGranted),
      persistedWrite: Value(descriptor.reference.persistableWriteGranted),
      sourceKind: descriptor.reference.sourceKind.name,
      providerLabel: Value(descriptor.reference.providerLabel),
      accessExpired: Value(descriptor.accessExpired),
      lastOpenedMillis: DateTime.now().millisecondsSinceEpoch,
    ),
  );

  Future<void> markExpired(String id, bool expired) =>
      _database.markRecentExpired(id, expired);

  Future<void> remove(String id) => _database.removeRecent(id);
  Future<void> clear() => _database.clearRecents();

  FileDescriptor _fromRow(RecentFileRow row) {
    final kind = DetectedFileKind.values.firstWhere(
      (value) => value.name == row.detectedKind,
      orElse: () => DetectedFileKind.unknown,
    );
    final source = FileSourceKind.values.firstWhere(
      (value) => value.name == row.sourceKind,
      orElse: () => FileSourceKind.documentProvider,
    );
    return FileDescriptor(
      reference: FileReference(
        id: row.id,
        uri: row.uri,
        displayName: row.displayName,
        reportedMimeType: row.reportedMimeType,
        sizeBytes: row.sizeBytes,
        modifiedAt: row.modifiedAtMillis == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(row.modifiedAtMillis!),
        persistableReadGranted: row.persistedRead,
        persistableWriteGranted: row.persistedWrite,
        sourceKind: source,
        providerLabel: row.providerLabel,
      ),
      format: DetectedFormat(
        kind: kind,
        confidence: DetectionConfidence.medium,
        mime: mimeForKind(kind),
        extension: row.displayName.split('.').last.toLowerCase(),
        signatureMatched: false,
      ),
      accessExpired: row.accessExpired,
      localPath: source == FileSourceKind.generated ? row.uri : null,
      lastOpenedAt: DateTime.fromMillisecondsSinceEpoch(row.lastOpenedMillis),
    );
  }
}
