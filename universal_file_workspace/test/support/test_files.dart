import 'dart:io';

import 'package:universal_file_workspace/file_core/domain/file_models.dart';

FileDescriptor testFile({
  String id = 'file-1',
  String name = 'sample.pdf',
  String uri = 'content://tests/sample',
  DetectedFileKind kind = DetectedFileKind.pdf,
  bool expired = false,
  bool animated = false,
  String? localPath,
  FileSourceKind source = FileSourceKind.documentProvider,
  int? sizeBytes = 128,
}) => FileDescriptor(
  reference: FileReference(
    id: id,
    uri: uri,
    displayName: name,
    reportedMimeType: mimeForKind(kind),
    sizeBytes: sizeBytes,
    modifiedAt: DateTime.utc(2026, 1, 2),
    persistableReadGranted: true,
    sourceKind: source,
  ),
  format: DetectedFormat(
    kind: kind,
    confidence: DetectionConfidence.high,
    mime: mimeForKind(kind),
    extension: name.contains('.') ? name.split('.').last : '',
    signatureMatched: true,
    isAnimated: animated,
  ),
  accessExpired: expired,
  localPath: localPath,
  lastOpenedAt: DateTime.utc(2026, 1, 2, 3, 4),
);

Future<Directory> freshTemp(String name) => Directory.systemTemp.createTemp(
  'fileworkbench_${name.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}_',
);
