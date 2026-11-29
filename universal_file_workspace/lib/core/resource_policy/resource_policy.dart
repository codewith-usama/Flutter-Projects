import '../errors/app_failure.dart';

final class ResourcePolicy {
  const ResourcePolicy({
    this.maxTempCacheBytes = 512 * 1024 * 1024,
    this.resultCacheRetention = const Duration(days: 7),
    this.minimumFreeBytes = 128 * 1024 * 1024,
    this.largeFileWarningBytes = 100 * 1024 * 1024,
    this.editableTextBytes = 2 * 1024 * 1024,
    this.previewTextBytes = 20 * 1024 * 1024,
    this.maxDecodedImagePixels = 50 * 1000 * 1000,
    this.batchWarningCount = 25,
    this.maxConcurrentHeavyJobs = 1,
    this.maxPdfRenderScale = 3.0,
  });

  final int maxTempCacheBytes;
  final Duration resultCacheRetention;
  final int minimumFreeBytes;
  final int largeFileWarningBytes;
  final int editableTextBytes;
  final int previewTextBytes;
  final int maxDecodedImagePixels;
  final int batchWarningCount;
  final int maxConcurrentHeavyJobs;
  final double maxPdfRenderScale;

  int estimateRgbaBytes(int width, int height) {
    if (width <= 0 || height <= 0) return 0;
    return width * height * 4;
  }

  bool canDecodeImage(int width, int height) =>
      width > 0 && height > 0 && width * height <= maxDecodedImagePixels;

  void requireImageWithinPolicy(int width, int height) {
    if (!canDecodeImage(width, height)) {
      throw AppFailure(
        FailureCode.resourceLimitExceeded,
        'This image is too large to process safely on this device.',
      );
    }
  }

  bool canAllocate({required int freeBytes, required int estimatedBytes}) =>
      estimatedBytes >= 0 && freeBytes - estimatedBytes >= minimumFreeBytes;

  TextLoadMode textModeFor(int sizeBytes) {
    if (sizeBytes <= editableTextBytes) return TextLoadMode.editable;
    if (sizeBytes <= previewTextBytes) return TextLoadMode.viewOnly;
    return TextLoadMode.unsupported;
  }
}

enum TextLoadMode { editable, viewOnly, unsupported }
