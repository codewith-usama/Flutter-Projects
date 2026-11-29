import '../domain/file_models.dart';

final class CapabilityResolver {
  const CapabilityResolver({this.pdfPageMutationSupported = true});

  final bool pdfPageMutationSupported;

  Set<FileCapability> resolve(FileDescriptor file) {
    if (file.accessExpired) return const {FileCapability.details};
    final common = <FileCapability>{
      FileCapability.details,
      FileCapability.share,
    };
    switch (file.format.kind) {
      case DetectedFileKind.pdf:
        return {
          ...common,
          FileCapability.view,
          FileCapability.mergePdf,
          FileCapability.extractPdfPages,
          FileCapability.pdfToImages,
          if (pdfPageMutationSupported) ...{
            FileCapability.reorderPdfPages,
            FileCapability.rotatePdfPages,
          },
        };
      case DetectedFileKind.jpeg:
      case DetectedFileKind.png:
      case DetectedFileKind.webp:
        return {
          ...common,
          FileCapability.view,
          if (!file.format.isAnimated) ...{
            FileCapability.convertImage,
            FileCapability.resizeImage,
            FileCapability.compressImage,
            FileCapability.rotateImage,
            FileCapability.imagesToPdf,
          },
        };
      case DetectedFileKind.plainText:
      case DetectedFileKind.markdownText:
        return {
          ...common,
          FileCapability.view,
          FileCapability.editText,
          FileCapability.textToPdf,
          FileCapability.mergeText,
        };
      case DetectedFileKind.unknown:
        return common;
    }
  }

  Set<FileCapability> resolveSelection(List<FileDescriptor> files) {
    if (files.isEmpty || files.any((file) => file.accessExpired)) return {};
    if (files.length == 1) return resolve(files.single);
    final kinds = files.map((file) => file.format.kind).toSet();
    if (kinds.length == 1 && kinds.single == DetectedFileKind.pdf) {
      return const {FileCapability.mergePdf};
    }
    if (files.every((file) => file.format.isImage && !file.format.isAnimated)) {
      return const {FileCapability.imagesToPdf, FileCapability.convertImage};
    }
    if (files.every((file) => file.format.isText)) {
      return const {FileCapability.mergeText};
    }
    return {};
  }
}
