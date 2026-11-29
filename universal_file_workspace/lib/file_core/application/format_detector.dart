import 'dart:convert';
import 'dart:typed_data';

import '../domain/file_models.dart';

final class FormatDetector {
  const FormatDetector();

  DetectedFormat detect({
    required String displayName,
    String? reportedMimeType,
    required Uint8List headerBytes,
  }) {
    final extension = _extension(displayName);
    final mime = reportedMimeType?.toLowerCase().trim();
    final signatureKind = _signatureKind(headerBytes);
    final extensionKind = _extensionKind(extension);
    final mimeKind = _mimeKind(mime);

    if (signatureKind != DetectedFileKind.unknown) {
      return DetectedFormat(
        kind: signatureKind,
        confidence: DetectionConfidence.high,
        mime: mimeForKind(signatureKind),
        extension: extension,
        signatureMatched:
            signatureKind == extensionKind ||
            extensionKind == DetectedFileKind.unknown,
        isAnimated:
            signatureKind == DetectedFileKind.webp &&
            _isAnimatedWebP(headerBytes),
      );
    }

    final textKind = _textKind(headerBytes, extension, mime);
    if (textKind != null) {
      return DetectedFormat(
        kind: textKind,
        confidence: extensionKind == textKind || mimeKind == textKind
            ? DetectionConfidence.high
            : DetectionConfidence.medium,
        mime: 'text/plain',
        extension: extension,
        signatureMatched: true,
      );
    }

    // Text must always pass the strict byte check above. Falling back to a
    // matching .txt/text MIME pair could otherwise misclassify binary input
    // containing NUL or malformed UTF-8 and later corrupt it on save.
    final agreed =
        extensionKind != DetectedFileKind.unknown &&
        extensionKind != DetectedFileKind.plainText &&
        extensionKind != DetectedFileKind.markdownText &&
        extensionKind == mimeKind;
    return DetectedFormat(
      kind: agreed ? extensionKind : DetectedFileKind.unknown,
      confidence: agreed ? DetectionConfidence.low : DetectionConfidence.low,
      mime: agreed ? mimeForKind(extensionKind) : 'application/octet-stream',
      extension: extension,
      signatureMatched: false,
    );
  }

  String _extension(String name) {
    final safeName = name.split('/').last.split('\\').last;
    final dot = safeName.lastIndexOf('.');
    return dot <= 0 ? '' : safeName.substring(dot + 1).toLowerCase();
  }

  DetectedFileKind _signatureKind(Uint8List bytes) {
    if (bytes.length >= 5 &&
        bytes[0] == 0x25 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x44 &&
        bytes[3] == 0x46 &&
        bytes[4] == 0x2d) {
      return DetectedFileKind.pdf;
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xff &&
        bytes[1] == 0xd8 &&
        bytes[2] == 0xff) {
      return DetectedFileKind.jpeg;
    }
    const png = <int>[0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];
    if (bytes.length >= png.length &&
        List.generate(
          png.length,
          (i) => bytes[i],
        ).asMap().entries.every((entry) => entry.value == png[entry.key])) {
      return DetectedFileKind.png;
    }
    if (bytes.length >= 12 &&
        ascii.decode(bytes.sublist(0, 4), allowInvalid: true) == 'RIFF' &&
        ascii.decode(bytes.sublist(8, 12), allowInvalid: true) == 'WEBP') {
      return DetectedFileKind.webp;
    }
    return DetectedFileKind.unknown;
  }

  bool _isAnimatedWebP(Uint8List bytes) {
    if (bytes.length < 21) return false;
    final chunk = ascii.decode(bytes.sublist(12, 16), allowInvalid: true);
    return chunk == 'VP8X' && (bytes[20] & 0x02) != 0;
  }

  DetectedFileKind? _textKind(Uint8List bytes, String extension, String? mime) {
    if (bytes.contains(0)) return null;
    try {
      final body =
          bytes.length >= 3 &&
              bytes[0] == 0xef &&
              bytes[1] == 0xbb &&
              bytes[2] == 0xbf
          ? bytes.sublist(3)
          : bytes;
      utf8.decode(body, allowMalformed: false);
    } on FormatException {
      return null;
    }
    final declaredText =
        extension == 'txt' ||
        extension == 'md' ||
        mime == 'text/plain' ||
        mime == 'text/markdown';
    if (!declaredText) return null;
    return extension == 'md' || mime == 'text/markdown'
        ? DetectedFileKind.markdownText
        : DetectedFileKind.plainText;
  }

  DetectedFileKind _extensionKind(String extension) => switch (extension) {
    'pdf' => DetectedFileKind.pdf,
    'jpg' || 'jpeg' => DetectedFileKind.jpeg,
    'png' => DetectedFileKind.png,
    'webp' => DetectedFileKind.webp,
    'txt' => DetectedFileKind.plainText,
    'md' => DetectedFileKind.markdownText,
    _ => DetectedFileKind.unknown,
  };

  DetectedFileKind _mimeKind(String? mime) => switch (mime) {
    'application/pdf' => DetectedFileKind.pdf,
    'image/jpeg' => DetectedFileKind.jpeg,
    'image/png' => DetectedFileKind.png,
    'image/webp' => DetectedFileKind.webp,
    'text/plain' => DetectedFileKind.plainText,
    'text/markdown' => DetectedFileKind.markdownText,
    _ => DetectedFileKind.unknown,
  };
}
