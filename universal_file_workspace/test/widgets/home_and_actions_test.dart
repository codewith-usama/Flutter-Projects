import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_file_workspace/app/dependencies.dart';
import 'package:universal_file_workspace/features/home/home_screen.dart';
import 'package:universal_file_workspace/features/workspace/file_action_screen.dart';
import 'package:universal_file_workspace/file_core/domain/file_models.dart';

import '../support/test_files.dart';

void main() {
  testWidgets('Home explains the product and renders its empty state', (
    tester,
  ) async {
    await _pump(
      tester,
      const HomeScreen(),
      files: const [],
      size: const Size(390, 844),
    );
    expect(find.text('FileWorkbench'), findsWidgets);
    expect(find.text('Private file tools, on your device'), findsOneWidget);
    expect(find.text('Open file'), findsOneWidget);
    expect(find.text('Select multiple'), findsOneWidget);
    expect(find.text('No recent files'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home shows recents and generated-result indicator', (
    tester,
  ) async {
    final generated = testFile(
      id: 'generated',
      uri: '/managed/result.pdf',
      name: 'result.pdf',
      source: FileSourceKind.generated,
      localPath: '/managed/result.pdf',
    );
    await _pump(tester, const HomeScreen(), files: [generated]);
    expect(find.text('result.pdf'), findsOneWidget);
    expect(find.byIcon(Icons.auto_awesome_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home remains overflow-free on tablet and at 2x text scale', (
    tester,
  ) async {
    await _pump(
      tester,
      const HomeScreen(),
      files: [
        testFile(name: 'a very long document name that must wrap safely.pdf'),
      ],
      size: const Size(1200, 800),
      textScaler: const TextScaler.linear(2),
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('expired recent offers re-select and remove recovery actions', (
    tester,
  ) async {
    await _pump(tester, const HomeScreen(), files: [testFile(expired: true)]);
    expect(find.textContaining('Access expired'), findsOneWidget);
    await tester.tap(find.byTooltip('Access options'));
    await tester.pumpAndSettle();
    expect(find.text('Re-select'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);
  });

  testWidgets('PDF actions are capability-driven', (tester) async {
    await _pump(tester, FileActionScreen(file: testFile()));
    expect(find.text('View'), findsOneWidget);
    expect(find.text('Merge with PDFs'), findsOneWidget);
    expect(find.text('Extract pages'), findsOneWidget);
    expect(find.text('PDF to images'), findsOneWidget);
    expect(find.text('Convert image'), findsNothing);
  });

  testWidgets('image actions include transform tools', (tester) async {
    await _pump(
      tester,
      FileActionScreen(
        file: testFile(name: 'alpha.png', kind: DetectedFileKind.png),
      ),
    );
    expect(find.text('Convert image'), findsOneWidget);
    expect(find.text('Resize'), findsOneWidget);
    expect(find.text('Compress'), findsOneWidget);
    expect(find.text('Create PDF'), findsOneWidget);
  });

  testWidgets('animated image clearly explains disabled conversion', (
    tester,
  ) async {
    await _pump(
      tester,
      FileActionScreen(
        file: testFile(
          name: 'motion.webp',
          kind: DetectedFileKind.webp,
          animated: true,
        ),
      ),
    );
    expect(
      find.textContaining('will not silently flatten animation'),
      findsOneWidget,
    );
    expect(find.text('Convert image'), findsNothing);
  });

  testWidgets('unsupported file has an honest limited state', (tester) async {
    await _pump(
      tester,
      FileActionScreen(
        file: testFile(name: 'archive.bin', kind: DetectedFileKind.unknown),
      ),
    );
    expect(find.text('Unsupported file'), findsOneWidget);
    expect(
      find.textContaining('not supported for transformation'),
      findsOneWidget,
    );
    expect(find.text('Details'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
  });
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  List<FileDescriptor> files = const [],
  Size size = const Size(800, 900),
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        recentFilesProvider.overrideWith((ref) => Stream.value(files)),
      ],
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
