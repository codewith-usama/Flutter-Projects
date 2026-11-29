import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_file_workspace/file_core/application/format_detector.dart';
import 'package:universal_file_workspace/file_core/domain/file_models.dart';

void main() {
  const detector = FormatDetector();

  group('FormatDetector', () {
    test('detects PDF by signature despite misleading extension and MIME', () {
      final result = detector.detect(
        displayName: 'photo.jpg',
        reportedMimeType: 'image/jpeg',
        headerBytes: Uint8List.fromList(ascii.encode('%PDF-1.7\n')),
      );
      expect(result.kind, DetectedFileKind.pdf);
      expect(result.confidence, DetectionConfidence.high);
      expect(result.signatureMatched, isFalse);
    });

    test('detects JPEG signature', () {
      final result = detector.detect(
        displayName: 'camera.jpeg',
        reportedMimeType: 'image/jpeg',
        headerBytes: Uint8List.fromList([0xff, 0xd8, 0xff, 0xe0]),
      );
      expect(result.kind, DetectedFileKind.jpeg);
      expect(result.signatureMatched, isTrue);
    });

    test('detects PNG signature', () {
      final result = detector.detect(
        displayName: 'alpha.png',
        headerBytes: Uint8List.fromList([
          0x89,
          0x50,
          0x4e,
          0x47,
          0x0d,
          0x0a,
          0x1a,
          0x0a,
        ]),
      );
      expect(result.kind, DetectedFileKind.png);
    });

    test('detects animated WebP flag', () {
      final bytes = Uint8List(30)
        ..setRange(0, 4, ascii.encode('RIFF'))
        ..setRange(8, 12, ascii.encode('WEBP'))
        ..setRange(12, 16, ascii.encode('VP8X'))
        ..[20] = 0x02;
      final result = detector.detect(
        displayName: 'motion.webp',
        headerBytes: bytes,
      );
      expect(result.kind, DetectedFileKind.webp);
      expect(result.isAnimated, isTrue);
    });

    test('detects UTF-8 text when declared', () {
      final result = detector.detect(
        displayName: 'notes.txt',
        reportedMimeType: 'text/plain',
        headerBytes: Uint8List.fromList(utf8.encode('hello café')),
      );
      expect(result.kind, DetectedFileKind.plainText);
    });

    test('detects Markdown separately', () {
      final result = detector.detect(
        displayName: 'README.md',
        headerBytes: Uint8List.fromList(utf8.encode('# Title')),
      );
      expect(result.kind, DetectedFileKind.markdownText);
    });

    test('does not treat NUL-containing bytes as text', () {
      final result = detector.detect(
        displayName: 'binary.txt',
        reportedMimeType: 'text/plain',
        headerBytes: Uint8List.fromList([65, 0, 66]),
      );
      expect(result.kind, DetectedFileKind.unknown);
    });

    test('requires MIME and extension agreement without a signature', () {
      final agreed = detector.detect(
        displayName: 'empty.pdf',
        reportedMimeType: 'application/pdf',
        headerBytes: Uint8List(0),
      );
      final mismatched = detector.detect(
        displayName: 'empty.pdf',
        reportedMimeType: 'image/png',
        headerBytes: Uint8List(0),
      );
      expect(agreed.kind, DetectedFileKind.pdf);
      expect(agreed.confidence, DetectionConfidence.low);
      expect(mismatched.kind, DetectedFileKind.unknown);
    });

    test('handles paths, uppercase extensions, and missing extensions', () {
      final upper = detector.detect(
        displayName: r'C:\fake\FILE.PDF',
        reportedMimeType: 'application/pdf',
        headerBytes: Uint8List(0),
      );
      final missing = detector.detect(
        displayName: 'LICENSE',
        headerBytes: Uint8List.fromList(utf8.encode('text')),
      );
      expect(upper.kind, DetectedFileKind.pdf);
      expect(missing.kind, DetectedFileKind.unknown);
    });
  });
}
