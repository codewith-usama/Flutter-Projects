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
  testWidgets('core ledger flow is readable at narrow width and large text', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(540, 1200)
      ..devicePixelRatio = 1.5;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    SharedPreferences.setMockInitialValues({});
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final ids = _SequentialIdGenerator();
    final repository = SplitRepository(database, ids);
    final groupId = await repository.createGroup(
      name: 'Northern Trip',
      currencyCode: 'PKR',
      memberNames: ['Ali', 'Sara', 'Hamza'],
    );
    final ledger = await repository.loadGroupLedger(groupId);
    final amount = 120000;
    await repository.saveExpense(
      ExpenseRecord(
        id: ids.next(),
        groupId: groupId,
        title: 'Dinner',
        amountMinor: amount,
        currencyCode: 'PKR',
        occurredAt: DateTime.utc(2026, 9, 19),
        createdAt: DateTime.utc(2026, 9, 19),
        updatedAt: DateTime.utc(2026, 9, 19),
        splitMode: SplitMode.equal,
        paidBy: {ledger.members.first.id: amount},
        owedBy: SplitCalculator.equal(
          amountMinor: amount,
          participantIds: ledger.members.map((member) => member.id),
        ),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          idGeneratorProvider.overrideWithValue(ids),
        ],
        child: const SplitMateApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Northern Trip'), findsOneWidget);
    await tester.tap(
      find.ancestor(
        of: find.text('Northern Trip'),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Dinner'), findsOneWidget);
    expect(
      tester.takeException(),
      isNull,
      reason: 'Group detail must not overflow.',
    );

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Add expense'), findsOneWidget);
    expect(find.text('Paid by'), findsOneWidget);
    expect(find.text('Split between'), findsOneWidget);
    expect(
      tester.takeException(),
      isNull,
      reason: 'The initial expense editor must not overflow.',
    );
    await tester.enterText(find.byType(TextFormField).at(0), '900');
    await tester.enterText(find.byType(TextFormField).at(1), 'Fuel');
    await tester.pump();
    expect(find.textContaining('Allocated PKR 900.00'), findsOneWidget);
    expect(
      tester.takeException(),
      isNull,
      reason: 'The populated expense editor must not overflow.',
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Balances'));
    await tester.pumpAndSettle();
    expect(find.text('Current balances'), findsOneWidget);
    expect(find.textContaining('gets PKR'), findsOneWidget);

    // Dispose provider-backed database streams while fake time can still flush
    // Drift's zero-duration stream cleanup timer.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}

final class _SequentialIdGenerator implements IdGenerator {
  var _value = 0;

  @override
  String next() => 'widget-id-${_value++}';
}
