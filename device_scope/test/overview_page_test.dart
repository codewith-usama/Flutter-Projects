import 'package:device_scope/features/device/presentation/overview_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/sample_snapshot.dart';

void main() {
  testWidgets('overview supports narrow width and large text', (tester) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: Scaffold(body: OverviewPage(snapshot: sampleSnapshot())),
        ),
      ),
    );

    expect(find.text('Pixel Test'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search filters field labels and values', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: OverviewPage(snapshot: sampleSnapshot())),
      ),
    );

    await tester.enterText(find.byType(TextField), 'battery');
    await tester.pump();

    expect(find.text('Battery'), findsOneWidget);
    expect(find.text('Manufacturer'), findsNothing);
  });
}
