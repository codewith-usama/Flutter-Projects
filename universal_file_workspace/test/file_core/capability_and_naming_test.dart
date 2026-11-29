import 'package:flutter_test/flutter_test.dart';
import 'package:universal_file_workspace/file_core/application/capability_resolver.dart';
import 'package:universal_file_workspace/file_core/application/output_naming_service.dart';
import 'package:universal_file_workspace/file_core/domain/file_models.dart';

import '../support/test_files.dart';

void main() {
  const resolver = CapabilityResolver();

  group('CapabilityResolver', () {
    test('PDF exposes viewer and safe page operations', () {
      final capabilities = resolver.resolve(testFile());
      expect(
        capabilities,
        containsAll([
          FileCapability.view,
          FileCapability.mergePdf,
          FileCapability.extractPdfPages,
          FileCapability.reorderPdfPages,
          FileCapability.rotatePdfPages,
          FileCapability.pdfToImages,
        ]),
      );
      expect(capabilities, isNot(contains(FileCapability.convertImage)));
    });

    test('static images expose image operations', () {
      final capabilities = resolver.resolve(
        testFile(name: 'a.png', kind: DetectedFileKind.png),
      );
      expect(capabilities, contains(FileCapability.resizeImage));
      expect(capabilities, contains(FileCapability.imagesToPdf));
    });

    test('animated images never expose destructive flattening operations', () {
      final capabilities = resolver.resolve(
        testFile(name: 'a.webp', kind: DetectedFileKind.webp, animated: true),
      );
      expect(capabilities, contains(FileCapability.view));
      expect(capabilities, isNot(contains(FileCapability.convertImage)));
    });

    test('text exposes editing, merge, and PDF', () {
      final capabilities = resolver.resolve(
        testFile(name: 'a.txt', kind: DetectedFileKind.plainText),
      );
      expect(
        capabilities,
        containsAll([
          FileCapability.editText,
          FileCapability.mergeText,
          FileCapability.textToPdf,
        ]),
      );
    });

    test('unsupported format only exposes details and sharing', () {
      final capabilities = resolver.resolve(
        testFile(name: 'a.bin', kind: DetectedFileKind.unknown),
      );
      expect(capabilities, {FileCapability.details, FileCapability.share});
    });

    test('expired access only exposes details', () {
      expect(resolver.resolve(testFile(expired: true)), {
        FileCapability.details,
      });
    });

    test('homogeneous selections expose a relevant workflow', () {
      final pdfs = [testFile(id: '1'), testFile(id: '2')];
      final images = [
        testFile(id: '1', name: 'a.jpg', kind: DetectedFileKind.jpeg),
        testFile(id: '2', name: 'b.png', kind: DetectedFileKind.png),
      ];
      expect(resolver.resolveSelection(pdfs), {FileCapability.mergePdf});
      expect(resolver.resolveSelection(images), {
        FileCapability.imagesToPdf,
        FileCapability.convertImage,
      });
    });

    test('mixed and expired selections expose nothing', () {
      final mixed = [
        testFile(id: '1'),
        testFile(id: '2', name: 'a.txt', kind: DetectedFileKind.plainText),
      ];
      expect(resolver.resolveSelection(mixed), isEmpty);
      expect(
        resolver.resolveSelection([testFile(), testFile(expired: true)]),
        isEmpty,
      );
    });
  });

  group('OutputNamingService', () {
    const naming = OutputNamingService();

    test('strips directories and sanitizes reserved characters', () {
      expect(naming.sanitizeStem(r'folder\a:b?.png'), 'a_b_');
    });

    test('uses fallback for empty or dot-only names', () {
      expect(naming.sanitizeStem('...'), 'file');
    });

    test('limits names and normalizes spaces', () {
      final result = naming.sanitizeStem('${'x' * 100}   name.txt');
      expect(result.length, 80);
      expect(result.endsWith(' '), isFalse);
    });

    test('creates deterministic semantic output names', () {
      expect(
        naming.forOperation(
          'holiday.photo.JPG',
          suffix: 'converted',
          extension: '.PNG',
        ),
        'holiday.photo_converted.png',
      );
    });

    test('bounds and sanitizes untrusted suffixes and extensions', () {
      final result = naming.forOperation(
        'source',
        suffix: '${'page_' * 30}/../result',
        extension: '../P<D>F/verylong',
      );
      expect(result.length, lessThanOrEqualTo(95));
      expect(result, isNot(contains('/')));
      expect(result, isNot(contains('..')));
    });
  });
}
