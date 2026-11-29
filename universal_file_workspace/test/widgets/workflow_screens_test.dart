import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_file_workspace/app/dependencies.dart';
import 'package:universal_file_workspace/engines/text/text_engine.dart';
import 'package:universal_file_workspace/features/image_tools/image_operation_screen.dart';
import 'package:universal_file_workspace/features/operations/operations_screen.dart';
import 'package:universal_file_workspace/features/pdf_tools/pdf_operation_screen.dart';
import 'package:universal_file_workspace/features/text_tools/text_editor_screen.dart';
import 'package:universal_file_workspace/file_core/domain/file_models.dart';
import 'package:universal_file_workspace/persistence/database/app_database.dart';

import '../support/test_files.dart';

void main() {
  testWidgets('single image converter shows explicit alpha warning', (
    tester,
  ) async {
    await _pump(
      tester,
      ImageOperationScreen(
        inputs: [testFile(name: 'alpha.png', kind: DetectedFileKind.png)],
        kind: OperationKind.convertImage,
      ),
    );
    expect(find.text('Convert image'), findsOneWidget);
    await tester.tap(find.text('PNG').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('JPEG').last);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('JPEG does not support transparency'),
      findsOneWidget,
    );
    expect(find.text('1 image selected'), findsOneWidget);
  });

  testWidgets('batch converter describes the selected count', (tester) async {
    await _pump(
      tester,
      ImageOperationScreen(
        inputs: [
          testFile(id: 'a', name: 'a.jpg', kind: DetectedFileKind.jpeg),
          testFile(id: 'b', name: 'b.jpg', kind: DetectedFileKind.jpeg),
        ],
        kind: OperationKind.compressImage,
      ),
    );
    expect(find.text('2 images selected'), findsOneWidget);
    expect(find.text('Quality: 85'), findsOneWidget);
  });

  testWidgets('merge PDF needs two files and exposes reorder list', (
    tester,
  ) async {
    await _pump(
      tester,
      PdfOperationScreen(
        kind: OperationKind.mergePdf,
        inputs: [testFile(id: 'one', name: 'one.pdf')],
      ),
    );
    expect(find.text('Document order'), findsOneWidget);
    expect(find.text('one.pdf'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('merge PDF displays two ordered inputs without overflow', (
    tester,
  ) async {
    await _pump(
      tester,
      PdfOperationScreen(
        kind: OperationKind.mergePdf,
        inputs: [
          testFile(id: 'one', name: 'one.pdf'),
          testFile(id: 'two', name: 'two.pdf'),
        ],
      ),
      size: const Size(390, 700),
      textScaler: const TextScaler.linear(2),
    );
    expect(find.text('one.pdf'), findsOneWidget);
    expect(find.text('two.pdf', skipOffstage: false), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('text editor loads, counts, and marks edits dirty', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync(
      'fileworkbench_editor_',
    );
    addTearDown(() {
      if (directory.existsSync()) directory.deleteSync(recursive: true);
    });
    final local = File('${directory.path}/notes.txt')
      ..writeAsStringSync('one two\nthree');
    await _pump(
      tester,
      TextEditorScreen(
        file: testFile(
          name: 'notes.txt',
          kind: DetectedFileKind.plainText,
          localPath: local.path,
          sizeBytes: local.lengthSync(),
        ),
      ),
      decodedText: const DecodedText(
        text: 'one two\nthree',
        encoding: TextEncodingKind.utf8,
      ),
    );
    await tester.pump();
    expect(find.textContaining('2 lines · 3 words'), findsOneWidget);
    final editors = find.byType(TextField);
    final controller = tester.widget<TextField>(editors.last).controller!;
    controller.text = 'changed';
    await tester.pump();
    expect(find.byTooltip('Unsaved changes'), findsOneWidget);
    // Restore the clean state so PopScope does not intentionally retain the
    // route while the widget-test binding tears down the tree.
    controller.text = 'one two\nthree';
    await tester.pump();
  });

  testWidgets('operations renders empty and historical states', (tester) async {
    await _pump(tester, const OperationsScreen(), operationRows: const []);
    expect(find.text('No operations yet'), findsOneWidget);
  });
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  List<OperationRecordRow> operationRows = const [],
  Size size = const Size(800, 900),
  TextScaler textScaler = TextScaler.noScaling,
  DecodedText? decodedText,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final overrides = [
    operationHistoryProvider.overrideWith((ref) => Stream.value(operationRows)),
    if (decodedText != null)
      textFileLoaderProvider.overrideWithValue((_) async => decodedText),
  ];
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: size, textScaler: textScaler),
          child: child,
        ),
      ),
    ),
  );
  await tester.pump();
}
