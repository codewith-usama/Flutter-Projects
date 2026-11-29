import 'package:_20q/app/app.dart';
import 'package:_20q/core/database/app_database.dart';
import 'package:_20q/engine/models.dart';
import 'package:_20q/features/game/presentation/providers/game_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('home starts a game and an answer advances the counter', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: const TwentyQApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('START GAME'), findsOneWidget);
    await tester.tap(find.text('START GAME'));
    await tester.pumpAndSettle();

    expect(find.text('TURN 1'), findsOneWidget);
    expect(find.text('YES'), findsOneWidget);
    await tester.tap(find.text('YES'));
    await tester.pumpAndSettle();

    expect(find.text('TURN 2'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(TwentyQApp)),
    );
    final controller = container.read(gameControllerProvider.notifier);
    final target = container
        .read(gameControllerProvider)
        .value!
        .session!
        .candidates
        .first
        .entity;
    for (var step = 0; step < 25; step++) {
      final action = container.read(gameControllerProvider).value!.action;
      if (action is AskQuestion) {
        final probability = target.probabilityFor(action.property.id);
        await controller.answer(switch (probability) {
          >= 0.85 => GameAnswer.yes,
          >= 0.6 => GameAnswer.probably,
          > 0.4 => GameAnswer.unknown,
          > 0.15 => GameAnswer.probablyNot,
          _ => GameAnswer.no,
        });
      } else if (action is MakeGuess) {
        await controller.confirmGuess(action.candidate.entity.id == target.id);
      } else {
        break;
      }
      await tester.pumpAndSettle();
    }
    expect(find.text('I got it!'), findsOneWidget);

    await tester.tap(find.text('PLAY AGAIN'));
    await tester.pumpAndSettle();
    final secondTarget = container
        .read(gameControllerProvider)
        .value!
        .session!
        .candidates
        .first
        .entity;
    var rejectedGuessContinued = false;
    for (var step = 0; step < 20; step++) {
      final action = container.read(gameControllerProvider).value!.action;
      if (action is AskQuestion) {
        final probability = secondTarget.probabilityFor(action.property.id);
        await controller.answer(
          probability >= 0.5 ? GameAnswer.yes : GameAnswer.no,
        );
      } else if (action is MakeGuess) {
        await controller.confirmGuess(false);
        final next = container.read(gameControllerProvider).value!.action;
        rejectedGuessContinued = next is AskQuestion || next is MakeGuess;
        await tester.pumpAndSettle();
        break;
      }
      await tester.pumpAndSettle();
    }
    expect(rejectedGuessContinued, isTrue);

    for (var step = 0; step < 30; step++) {
      final action = container.read(gameControllerProvider).value!.action;
      if (action is AskQuestion) {
        await controller.answer(GameAnswer.unknown);
      } else if (action is MakeGuess) {
        await controller.confirmGuess(false);
      } else {
        break;
      }
      await tester.pumpAndSettle();
    }
    expect(find.text('You got me.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'A mystery concept');
    await tester.tap(find.text('SUBMIT'));
    await tester.pumpAndSettle();
    expect(find.text('Thanks — you got me.'), findsOneWidget);
  });
}
