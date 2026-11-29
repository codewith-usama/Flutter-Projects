import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netpulse/core/network/network_models.dart';
import 'package:netpulse/core/network/network_platform_gateway.dart';
import 'package:netpulse/data/database/app_database.dart';
import 'package:netpulse/data/providers.dart';
import 'package:netpulse/features/dashboard/dashboard_controller.dart';
import 'package:netpulse/features/shell/app_shell.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const snapshot = NetworkSnapshot(
    generation: 1,
    transports: {NetworkTransport.wifi},
    localAddresses: ['192.168.1.20', '2001:db8:1234:5678:90ab:cdef:1234:5678'],
    dnsServers: ['8.8.8.8'],
    hasInternetCapability: true,
    isValidated: true,
  );

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('dashboard is usable at compact width and large text', (
    tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          networkSnapshotsProvider.overrideWith(
            (ref) => Stream.value(snapshot),
          ),
          dashboardProbeProvider.overrideWith(
            (ref) async => const DashboardProbeState(
              reachable: true,
              publicIp: '203.0.113.8',
            ),
          ),
        ],
        child: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: const MaterialApp(home: AppShell()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Run diagnostic'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide layout uses a navigation rail', (tester) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    tester.view.physicalSize = const Size(1100, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          networkSnapshotsProvider.overrideWith(
            (ref) => Stream.value(snapshot),
          ),
          dashboardProbeProvider.overrideWith(
            (ref) async => const DashboardProbeState(
              reachable: true,
              publicIp: '203.0.113.8',
            ),
          ),
        ],
        child: const MaterialApp(home: AppShell()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
