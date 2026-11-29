import 'dart:io';

enum FileSourceKind { documentProvider, generated, bundledFixture }

enum DetectedFileKind { pdf, jpeg, png, webp, plainText, markdownText, unknown }

enum DetectionConfidence { low, medium, high }

enum FileCapability {
  view,
  details,
  convertImage,
  resizeImage,
  compressImage,
  rotateImage,
  imagesToPdf,
  pdfToImages,
  mergePdf,
  extractPdfPages,
  reorderPdfPages,
  rotatePdfPages,
  editText,
  textToPdf,
  mergeText,
  share,
}

enum OperationKind {
  convertImage,
  resizeImage,
  compressImage,
  rotateImage,
  imagesToPdf,
  pdfToImages,
  mergePdf,
  extractPdfPages,
  reorderPdfPages,
  rotatePdfPages,
  saveText,
  textToPdf,
  mergeText,
  export,
}

final class FileReference {
  const FileReference({
    required this.id,
    required this.uri,
    required this.displayName,
    required this.sourceKind,
    this.reportedMimeType,
    this.sizeBytes,
    this.modifiedAt,
    this.persistableReadGranted = false,
    this.persistableWriteGranted = false,
    this.providerLabel,
  });

  final String id;
  final String uri;
  final String displayName;
  final String? reportedMimeType;
  final int? sizeBytes;
  final DateTime? modifiedAt;
  final bool persistableReadGranted;
  final bool persistableWriteGranted;
  final FileSourceKind sourceKind;
  final String? providerLabel;

  FileReference copyWith({
    String? uri,
    String? displayName,
    String? reportedMimeType,
    int? sizeBytes,
    DateTime? modifiedAt,
    bool? persistableReadGranted,
    bool? persistableWriteGranted,
    FileSourceKind? sourceKind,
    String? providerLabel,
  }) => FileReference(
    id: id,
    uri: uri ?? this.uri,
    displayName: displayName ?? this.displayName,
    reportedMimeType: reportedMimeType ?? this.reportedMimeType,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    modifiedAt: modifiedAt ?? this.modifiedAt,
    persistableReadGranted:
        persistableReadGranted ?? this.persistableReadGranted,
    persistableWriteGranted:
        persistableWriteGranted ?? this.persistableWriteGranted,
    sourceKind: sourceKind ?? this.sourceKind,
    providerLabel: providerLabel ?? this.providerLabel,
  );
}

final class DetectedFormat {
  const DetectedFormat({
    required this.kind,
    required this.confidence,
    required this.mime,
    required this.extension,
    required this.signatureMatched,
    this.isAnimated = false,
  });

  final DetectedFileKind kind;
  final DetectionConfidence confidence;
  final String mime;
  final String extension;
  final bool signatureMatched;
  final bool isAnimated;

  bool get isImage => switch (kind) {
    DetectedFileKind.jpeg ||
    DetectedFileKind.png ||
    DetectedFileKind.webp => true,
    _ => false,
  };

  bool get isText => switch (kind) {
    DetectedFileKind.plainText || DetectedFileKind.markdownText => true,
    _ => false,
  };
}

final class FileDescriptor {
  const FileDescriptor({
    required this.reference,
    required this.format,
    this.width,
    this.height,
    this.pageCount,
    this.textEncoding,
    this.accessExpired = false,
    this.localPath,
    this.lastOpenedAt,
  });

  final FileReference reference;
  final DetectedFormat format;
  final int? width;
  final int? height;
  final int? pageCount;
  final String? textEncoding;
  final bool accessExpired;
  final String? localPath;
  final DateTime? lastOpenedAt;

  FileDescriptor copyWith({
    FileReference? reference,
    DetectedFormat? format,
    int? width,
    int? height,
    int? pageCount,
    String? textEncoding,
    bool? accessExpired,
    String? localPath,
    DateTime? lastOpenedAt,
  }) => FileDescriptor(
    reference: reference ?? this.reference,
    format: format ?? this.format,
    width: width ?? this.width,
    height: height ?? this.height,
    pageCount: pageCount ?? this.pageCount,
    textEncoding: textEncoding ?? this.textEncoding,
    accessExpired: accessExpired ?? this.accessExpired,
    localPath: localPath ?? this.localPath,
    lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
  );

  bool get hasReadableLocalFile =>
      localPath != null && File(localPath!).existsSync();
}

String mimeForKind(DetectedFileKind kind) => switch (kind) {
  DetectedFileKind.pdf => 'application/pdf',
  DetectedFileKind.jpeg => 'image/jpeg',
  DetectedFileKind.png => 'image/png',
  DetectedFileKind.webp => 'image/webp',
  DetectedFileKind.plainText || DetectedFileKind.markdownText => 'text/plain',
  DetectedFileKind.unknown => 'application/octet-stream',
};
