import 'package:device_scope/app/device_scope_shell.dart';
import 'package:device_scope/features/device/application/device_providers.dart';
import 'package:device_scope/features/settings/application/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/sample_snapshot.dart';

void main() {
  testWidgets('compact shell and About support 2x text without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deviceSnapshotProvider.overrideWith((ref) async => sampleSnapshot()),
          themeModeProvider.overrideWith(_TestThemeModeController.new),
        ],
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: const DeviceScopeShell(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(NavigationDestination).at(4));
    await tester.pumpAndSettle();

    expect(find.text('About'), findsNWidgets(2));
    expect(find.text('DeviceScope'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('snapshot failure has an actionable retry state', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deviceSnapshotProvider.overrideWith(
            (ref) => Future.error(StateError('test failure')),
          ),
        ],
        child: const MaterialApp(home: DeviceScopeShell()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Device information is unavailable'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}

class _TestThemeModeController extends ThemeModeController {
  @override
  ThemeMode build() => ThemeMode.system;
}
