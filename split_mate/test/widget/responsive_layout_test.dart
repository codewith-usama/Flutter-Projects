import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:split_mate/app/providers.dart';
import 'package:split_mate/app/split_mate_app.dart';
import 'package:split_mate/core/domain/models.dart';
import 'package:split_mate/core/domain/split_calculator.dart';
import 'package:split_mate/core/utils/id_generator.dart';
import 'package:split_mate/data/database/app_database.dart';
import 'package:split_mate/data/repositories/split_repository.dart';

void main() {
  testWidgets('group detail and expense editor support 2x text', (
    tester,
  ) async {
    _configureView(tester, size: const Size(412, 915), textScale: 2);
    final harness = await _TestHarness.create(withExpense: true);
    addTearDown(harness.dispose);

    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accessibility trip'));
    await tester.pumpAndSettle();

    expect(find.text('Expenses'), findsOneWidget);
    expect(
      tester.takeException(),
      isNull,
      reason: 'Group detail must not overflow at 2x text.',
    );

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Add expense'), findsOneWidget);
    expect(
      tester.takeException(),
      isNull,
      reason: 'Expense editor must not overflow at 2x text.',
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('tablet layout uses a navigation rail without overflow', (
    tester,
  ) async {
    _configureView(tester, size: const Size(1024, 768), textScale: 1);
    final harness = await _TestHarness.create();
    addTearDown(harness.dispose);

    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Settings').first);
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    expect(
      tester.takeException(),
      isNull,
      reason: 'Tablet settings layout must not overflow.',
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}

void _configureView(
  WidgetTester tester, {
  required Size size,
  required double textScale,
}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}

final class _TestHarness {
  const _TestHarness({
    required this.database,
    required this.ids,
    required this.app,
  });

  final AppDatabase database;
  final _SequentialIdGenerator ids;
  final Widget app;

  static Future<_TestHarness> create({bool withExpense = false}) async {
    SharedPreferences.setMockInitialValues({});
    final database = AppDatabase(NativeDatabase.memory());
    final ids = _SequentialIdGenerator();
    final repository = SplitRepository(database, ids);
    final groupId = await repository.createGroup(
      name: 'Accessibility trip',
      currencyCode: 'PKR',
      memberNames: ['Ali', 'Sara', 'Hamza'],
    );
    if (withExpense) {
      final ledger = await repository.loadGroupLedger(groupId);
      const amount = 120000;
      await repository.saveExpense(
        ExpenseRecord(
          id: ids.next(),
          groupId: groupId,
          title: 'A deliberately long dinner expense',
          amountMinor: amount,
          currencyCode: 'PKR',
          occurredAt: DateTime.utc(2026, 9, 20),
          createdAt: DateTime.utc(2026, 9, 20),
          updatedAt: DateTime.utc(2026, 9, 20),
          splitMode: SplitMode.equal,
          paidBy: {ledger.members.first.id: amount},
          owedBy: SplitCalculator.equal(
            amountMinor: amount,
            participantIds: ledger.members.map((member) => member.id),
          ),
        ),
      );
    }
    final app = ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        idGeneratorProvider.overrideWithValue(ids),
      ],
      child: const SplitMateApp(),
    );
    return _TestHarness(database: database, ids: ids, app: app);
  }

  Future<void> dispose() => database.close();
}

final class _SequentialIdGenerator implements IdGenerator {
  var _value = 0;

  @override
  String next() => 'responsive-id-${_value++}';
}
