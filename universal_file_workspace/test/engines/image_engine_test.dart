import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:universal_file_workspace/core/errors/app_failure.dart';
import 'package:universal_file_workspace/core/resource_policy/resource_policy.dart';
import 'package:universal_file_workspace/engines/image/image_engine.dart';
import 'package:universal_file_workspace/processing/application/cancellation.dart';

import '../support/test_files.dart';

void main() {
  group('ImageTransformConfig', () {
    test('calculates locked aspect ratio from one dimension', () {
      const config = ImageTransformConfig(
        outputFormat: ImageOutputFormat.png,
        width: 200,
      );
      expect(config.targetSize(400, 200), (width: 200, height: 100));
    });

    test('fits within a locked bounding box', () {
      const config = ImageTransformConfig(
        outputFormat: ImageOutputFormat.png,
        width: 200,
        height: 200,
      );
      expect(config.targetSize(400, 200), (width: 200, height: 100));
    });

    test('honors independent dimensions when unlocked', () {
      const config = ImageTransformConfig(
        outputFormat: ImageOutputFormat.png,
        width: 150,
        height: 90,
        lockAspectRatio: false,
      );
      expect(config.targetSize(400, 200), (width: 150, height: 90));
    });

    test('does not upscale by default', () {
      const config = ImageTransformConfig(
        outputFormat: ImageOutputFormat.png,
        width: 1000,
      );
      expect(config.targetSize(400, 200), (width: 400, height: 200));
    });

    test('validates quality, dimensions, rotation, and PNG level', () {
      for (final config in [
        const ImageTransformConfig(
          outputFormat: ImageOutputFormat.jpeg,
          quality: 0,
        ),
        const ImageTransformConfig(
          outputFormat: ImageOutputFormat.png,
          width: -1,
        ),
        const ImageTransformConfig(
          outputFormat: ImageOutputFormat.png,
          rotationDegrees: 45,
        ),
        const ImageTransformConfig(
          outputFormat: ImageOutputFormat.png,
          pngLevel: 10,
        ),
      ]) {
        expect(config.validate, throwsA(isA<AppFailure>()));
      }
    });
  });

  group('ImageEngine', () {
    late Directory directory;

    setUp(() async => directory = await freshTemp('image'));
    tearDown(() async => directory.delete(recursive: true));

    test('probes PNG dimensions without a full decode', () {
      final bytes = Uint8List(24)
        ..setRange(0, 8, [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a])
        ..setRange(16, 20, [0, 0, 1, 44])
        ..setRange(20, 24, [0, 0, 0, 200]);
      final dimensions = ImageHeaderProbe.inspect(bytes);
      expect(dimensions?.width, 300);
      expect(dimensions?.height, 200);
    });

    test('rejects dimensions over the configured pixel limit', () async {
      final input = File('${directory.path}/large.png');
      await input.writeAsBytes(
        Uint8List(24)
          ..setRange(0, 8, [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a])
          ..setRange(16, 20, [0, 0, 0, 20])
          ..setRange(20, 24, [0, 0, 0, 20]),
      );
      const engine = ImageEngine(ResourcePolicy(maxDecodedImagePixels: 100));
      await expectLater(engine.inspect(input.path), throwsA(isA<AppFailure>()));
    });

    test('composites transparent PNG onto white for JPEG', () async {
      final sourceImage = img.Image(width: 8, height: 8, numChannels: 4);
      img.fill(sourceImage, color: img.ColorRgba8(0, 0, 0, 0));
      final input = File('${directory.path}/alpha.png');
      await input.writeAsBytes(img.encodePng(sourceImage));
      final output = '${directory.path}/result.jpg';
      const engine = ImageEngine(ResourcePolicy());
      final progress = <String>[];
      await engine.transform(
        inputPath: input.path,
        outputPath: output,
        config: const ImageTransformConfig(
          outputFormat: ImageOutputFormat.jpeg,
          quality: 100,
        ),
        cancellationToken: CancellationToken(),
        onProgress: (value) => progress.add(value.stage),
      );
      final decoded = img.decodeJpg(await File(output).readAsBytes())!;
      final pixel = decoded.getPixel(0, 0);
      expect(pixel.r, greaterThan(245));
      expect(pixel.g, greaterThan(245));
      expect(pixel.b, greaterThan(245));
      expect(progress, ['decode', 'complete']);
    });

    test('deletes output when cancellation wins after processing', () async {
      final sourceImage = img.Image(width: 8, height: 8);
      final input = File('${directory.path}/source.png');
      await input.writeAsBytes(img.encodePng(sourceImage));
      final output = '${directory.path}/cancelled.png';
      final token = CancellationToken();
      token.cancel();
      const engine = ImageEngine(ResourcePolicy());
      await expectLater(
        engine.transform(
          inputPath: input.path,
          outputPath: output,
          config: const ImageTransformConfig(
            outputFormat: ImageOutputFormat.png,
          ),
          cancellationToken: token,
          onProgress: (_) {},
        ),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.code,
            'code',
            FailureCode.operationCancelled,
          ),
        ),
      );
      expect(File(output).existsSync(), isFalse);
    });
  });
}
