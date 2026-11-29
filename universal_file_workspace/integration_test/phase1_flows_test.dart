import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:universal_file_workspace/app/dependencies.dart';
import 'package:universal_file_workspace/core/errors/app_failure.dart';
import 'package:universal_file_workspace/core/resource_policy/resource_policy.dart';
import 'package:universal_file_workspace/core/utils/id_generator.dart';
import 'package:universal_file_workspace/engines/image/image_engine.dart';
import 'package:universal_file_workspace/engines/pdf/pdf_engine.dart';
import 'package:universal_file_workspace/engines/text/text_engine.dart';
import 'package:universal_file_workspace/file_core/application/file_materializer.dart';
import 'package:universal_file_workspace/file_core/application/format_detector.dart';
import 'package:universal_file_workspace/file_core/domain/file_models.dart';
import 'package:universal_file_workspace/persistence/database/app_database.dart';
import 'package:universal_file_workspace/persistence/repositories/recent_files_repository.dart';
import 'package:universal_file_workspace/platform/documents/document_gateway.dart';
import 'package:universal_file_workspace/processing/application/cancellation.dart';
import 'package:universal_file_workspace/processing/application/temp_file_manager.dart';

import '../test/support/pdfrx_test_support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  definePhase1FlowTests();
}

void definePhase1FlowTests() {
  setUpAll(initializePdfrxForTests);
  tearDownAll(PdfrxEntryFunctions.instance.stopBackgroundWorker);

  late Directory directory;
  late _FakeDocumentGateway gateway;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('fileworkbench_flow_');
    gateway = _FakeDocumentGateway();
  });
  tearDown(() async => directory.delete(recursive: true));

  test('image pick, convert, preview bytes, and save', () async {
    final source = img.Image(width: 20, height: 10, numChannels: 4);
    img.fill(source, color: img.ColorRgba8(20, 80, 160, 120));
    gateway.add(
      'content://fixture/image',
      img.encodePng(source),
      'source.png',
      'image/png',
    );
    gateway.nextPick = ['content://fixture/image'];

    final picked = await gateway.pickDocuments(
      allowMultiple: false,
      mimeTypes: const ['image/*'],
    );
    final input = '${directory.path}/input.png';
    await gateway.copyUriToTemp(
      uri: picked.single.uri,
      targetPath: input,
      operationId: 'copy-image',
    );
    final output = '${directory.path}/converted.jpg';
    await const ImageEngine(ResourcePolicy()).transform(
      inputPath: input,
      outputPath: output,
      config: const ImageTransformConfig(outputFormat: ImageOutputFormat.jpeg),
      cancellationToken: CancellationToken(),
      onProgress: (_) {},
    );
    expect(img.decodeJpg(await File(output).readAsBytes()), isNotNull);

    final destination = await gateway.createDocument(
      suggestedName: 'converted.jpg',
      mimeType: 'image/jpeg',
    );
    await gateway.copyTempToUri(
      sourcePath: output,
      destinationUri: destination!.uri,
      operationId: 'save-image',
    );
    expect(gateway.bytes(destination.uri), isNotEmpty);
  });

  test('multiple images create a valid multipage PDF', () async {
    final paths = <String>[];
    for (var index = 0; index < 2; index++) {
      final image = img.Image(width: 18 + index, height: 12);
      img.fill(image, color: img.ColorRgb8(40 + index, 100, 180));
      final path = '${directory.path}/image-$index.png';
      await File(path).writeAsBytes(img.encodePng(image));
      paths.add(path);
    }
    final pdfPath = '${directory.path}/images.pdf';
    await const ImageEngine(ResourcePolicy()).imagesToPdf(
      inputPaths: paths,
      outputPath: pdfPath,
      config: const ImagesToPdfConfig(),
      cancellationToken: CancellationToken(),
      onProgress: (_) {},
    );
    expect(
      (await const PdfEngine(ResourcePolicy()).inspect(pdfPath)).pageCount,
      2,
    );
  });

  test('PDF merge, reorder, and extract remain structurally valid', () async {
    const engine = PdfEngine(ResourcePolicy());
    final first = '${directory.path}/first.pdf';
    final second = '${directory.path}/second.pdf';
    await _writePdf(first, 1);
    await _writePdf(second, 3);
    final merged = '${directory.path}/merged.pdf';
    await engine.merge(
      inputPaths: [first, second],
      outputPath: merged,
      cancellationToken: CancellationToken(),
      onProgress: (_) {},
    );
    expect((await engine.inspect(merged)).pageCount, 4);

    final reordered = '${directory.path}/reordered.pdf';
    await engine.reorder(
      inputPath: merged,
      pageOrder: const [4, 3, 2, 1],
      outputPath: reordered,
      cancellationToken: CancellationToken(),
      onProgress: (_) {},
    );
    final extracted = '${directory.path}/extracted.pdf';
    await engine.extract(
      inputPath: reordered,
      pages: const [1, 4],
      outputPath: extracted,
      cancellationToken: CancellationToken(),
      onProgress: (_) {},
    );
    expect((await engine.inspect(extracted)).pageCount, 2);
  });

  test('text edit saves separately and exports Unicode PDF', () async {
    const engine = TextEngine();
    final edited = '${directory.path}/edited.txt';
    await engine.save(
      path: edited,
      text: 'Edited résumé · Ελληνικά',
      encoding: TextEncodingKind.utf8,
    );
    expect((await engine.read(edited)).text, contains('Ελληνικά'));

    final pdf = '${directory.path}/text.pdf';
    await engine.toPdf(
      text: (await engine.read(edited)).text,
      outputPath: pdf,
      config: const TextToPdfConfig(),
      cancellationToken: CancellationToken(),
      onProgress: (_) {},
    );
    expect(await File(pdf).length(), greaterThan(1000));
  });

  test('pre-cancelled operation creates no output', () async {
    final token = CancellationToken()..cancel();
    final input = '${directory.path}/cancel-source.png';
    await File(input).writeAsBytes(
      img.encodePng(img.Image(width: 8, height: 8, numChannels: 4)),
    );
    final output = '${directory.path}/cancelled.jpg';
    await expectLater(
      const ImageEngine(ResourcePolicy()).transform(
        inputPath: input,
        outputPath: output,
        config: const ImageTransformConfig(
          outputFormat: ImageOutputFormat.jpeg,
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

  test(
    'revoked recent becomes expired and can be reselected/removed',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final recents = RecentFilesRepository(database);
      const uri = 'content://fixture/revoked';
      await recents.save(
        _descriptor('old', uri, 'old.txt', DetectedFileKind.plainText),
      );
      gateway.revoked.add(uri);
      final service = WorkspaceService(
        gateway,
        recents,
        const FormatDetector(),
        IdGenerator(),
        FileMaterializer(gateway, TempFileManager(const ResourcePolicy())),
      );
      await service.verifySavedAccess();
      final expired = (await recents.watchAll().first).single;
      expect(expired.accessExpired, isTrue);

      gateway.add(
        'content://fixture/reselected',
        Uint8List.fromList('replacement'.codeUnits),
        'old.txt',
        'text/plain',
      );
      gateway.nextPick = ['content://fixture/reselected'];
      expect(
        await service.pick(multiple: false, mimeTypes: const ['text/plain']),
        hasLength(1),
      );
      await service.remove(expired);
      expect(
        (await recents.watchAll().first).every((file) => !file.accessExpired),
        isTrue,
      );
      expect(gateway.released, contains(uri));
    },
  );
}

Future<void> _writePdf(String path, int pageCount) async {
  final document = pw.Document();
  for (var page = 1; page <= pageCount; page++) {
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (_) => pw.Center(child: pw.Text('Page $page')),
      ),
    );
  }
  await File(path).writeAsBytes(await document.save());
}

FileDescriptor _descriptor(
  String id,
  String uri,
  String name,
  DetectedFileKind kind,
) => FileDescriptor(
  reference: FileReference(
    id: id,
    uri: uri,
    displayName: name,
    reportedMimeType: mimeForKind(kind),
    persistableReadGranted: true,
    sourceKind: FileSourceKind.documentProvider,
  ),
  format: DetectedFormat(
    kind: kind,
    confidence: DetectionConfidence.high,
    mime: mimeForKind(kind),
    extension: name.split('.').last,
    signatureMatched: true,
  ),
);

final class _FakeDocumentGateway implements DocumentGateway {
  final Map<String, Uint8List> _bytes = {};
  final Map<String, DocumentMetadata> _metadata = {};
  final StreamController<CopyProgress> _progress = StreamController.broadcast();
  final Set<String> revoked = {};
  final Set<String> released = {};
  List<String> nextPick = [];
  int _destinations = 0;

  void add(String uri, List<int> bytes, String name, String mime) {
    _bytes[uri] = Uint8List.fromList(bytes);
    _metadata[uri] = DocumentMetadata(
      uri: uri,
      displayName: name,
      mimeType: mime,
      sizeBytes: bytes.length,
      persistedRead: true,
    );
  }

  Uint8List bytes(String uri) => _bytes[uri]!;

  @override
  Stream<CopyProgress> get copyProgress => _progress.stream;

  @override
  Future<int?> availableCacheBytes() async => 1024 * 1024 * 1024;

  @override
  Future<void> cancelCopy(String operationId) async {}

  @override
  Future<void> copyTempToUri({
    required String sourcePath,
    required String destinationUri,
    required String operationId,
  }) async {
    final value = await File(sourcePath).readAsBytes();
    _bytes[destinationUri] = value;
    _progress.add(
      CopyProgress(operationId: operationId, bytesCopied: value.length),
    );
  }

  @override
  Future<void> copyUriToTemp({
    required String uri,
    required String targetPath,
    required String operationId,
  }) async {
    if (!await verifyAccess(uri)) {
      throw const AppFailure(FailureCode.permissionRevoked, 'Access expired.');
    }
    final value = _bytes[uri]!;
    await File(targetPath).create(recursive: true);
    await File(targetPath).writeAsBytes(value);
    _progress.add(
      CopyProgress(operationId: operationId, bytesCopied: value.length),
    );
  }

  @override
  Future<DocumentMetadata?> createDocument({
    required String suggestedName,
    required String mimeType,
  }) async {
    final uri = 'content://destination/${_destinations++}';
    final metadata = DocumentMetadata(
      uri: uri,
      displayName: suggestedName,
      mimeType: mimeType,
      persistedRead: true,
      persistedWrite: true,
      canWrite: true,
    );
    _metadata[uri] = metadata;
    return metadata;
  }

  @override
  Future<bool> persistPermission(String uri, {bool write = false}) async =>
      !revoked.contains(uri);

  @override
  Future<List<DocumentMetadata>> pickDocuments({
    required bool allowMultiple,
    List<String> mimeTypes = const ['*/*'],
  }) async => [for (final uri in nextPick) _metadata[uri]!];

  @override
  Future<DocumentMetadata> queryMetadata(String uri) async => _metadata[uri]!;

  @override
  Future<Uint8List> readHeader(String uri, {int maxBytes = 65536}) async {
    final value = _bytes[uri]!;
    return Uint8List.sublistView(value, 0, value.length.clamp(0, maxBytes));
  }

  @override
  Future<void> releasePermission(String uri) async => released.add(uri);

  @override
  Future<bool> verifyAccess(String uri, {bool write = false}) async =>
      _metadata.containsKey(uri) && !revoked.contains(uri);
}
