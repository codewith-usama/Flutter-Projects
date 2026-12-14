// Plays through the real app on a device so every screen can be checked by eye.
//
//   flutter test integration_test/walkthrough_test.dart -d <device>
//
// Prints `SHOT:<name>` and holds each screen for a few seconds, so a script
// watching the output can capture it (tool/walkthrough.sh does this). Uses an
// in-memory database, so the player's saved games are not touched.
import 'package:_20q/app/app.dart';
import 'package:_20q/core/database/app_database.dart';
import 'package:_20q/engine/models.dart';
import 'package:_20q/features/ai/presentation/ai_providers.dart';
import 'package:_20q/features/game/presentation/providers/game_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/fake_llm.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> wait(WidgetTester tester, int ms) async {
    for (var t = 0; t < ms; t += 100) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(
    WidgetTester tester,
    String name, {
    int holdMs = 3500,
  }) async {
    await wait(tester, 900); // let entry animations finish
    // ignore: avoid_print
    print('SHOT:$name');
    await wait(tester, holdMs);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text).last;
    await tester.ensureVisible(finder);
    await wait(tester, 300);
    await tester.tap(finder);
    await wait(tester, 600);
  }

  testWidgets('walkthrough', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          localLlmProvider.overrideWithValue(FakeLlm.absent()),
        ],
        child: const TwentyQApp(),
      ),
    );
    await wait(tester, 2500);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TwentyQApp)),
    );
    GameViewState state() => container.read(gameControllerProvider).value!;

    await shot(tester, '01_home');

    // Game 1: think of a dog and answer honestly; the AI should win.
    final dog = (await container.read(
      knowledgeBundleProvider.future,
    )).entities.firstWhere((e) => e.name == 'Dog');
    await tapText(
      tester,
      find.text('START GAME').evaluate().isNotEmpty ? 'START GAME' : 'PLAY',
    );
    await wait(tester, 1500);
    if (find.text('START GAME').evaluate().isNotEmpty) {
      await tapText(tester, 'START GAME');
    }
    var shotQuestion = false;
    for (var step = 0; step < 25; step++) {
      final action = state().action;
      if (action is AskQuestion) {
        if (!shotQuestion && step >= 2) {
          await shot(tester, '02_question');
          shotQuestion = true;
        }
        final p = dog.probabilityFor(action.property.id);
        await tapText(
          tester,
          p >= 0.75 ? 'YES' : (p <= 0.25 ? 'NO' : "DON'T KNOW"),
        );
      } else if (action is MakeGuess) {
        await wait(tester, 200);
        await shot(tester, '03_drumroll', holdMs: 300);
        await wait(tester, 900);
        await shot(tester, '04_guess');
        final right = action.candidate.entity.name == 'Dog';
        await tapText(tester, right ? 'YES!' : 'NO');
        if (right) break;
      } else {
        break;
      }
    }
    await shot(tester, '05_ai_wins');

    // Game 2: something the AI does not know; dodge everything so it loses.
    await tapText(tester, 'PLAY AGAIN');
    await wait(tester, 1000);
    if (find.text('START GAME').evaluate().isNotEmpty) {
      await tapText(tester, 'START GAME');
    }
    for (var step = 0; step < 40; step++) {
      final action = state().action;
      if (action is AskQuestion) {
        if (step == 12) await shot(tester, '06_late_question');
        await tapText(tester, "DON'T KNOW");
      } else if (action is MakeGuess) {
        await wait(tester, 1200);
        await tapText(tester, 'NO');
      } else {
        break;
      }
    }
    await shot(tester, '07_player_wins');
    await tester.enterText(find.byType(TextField), 'Axolotl');
    await wait(tester, 500);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await wait(tester, 800);
    if (find.text('TEACH ME').evaluate().isNotEmpty) {
      await tapText(tester, 'TEACH ME');
    }
    await wait(tester, 1500);
    await shot(tester, '08_follow_ups');
    if (find.text('SKIP').evaluate().isNotEmpty) {
      await tapText(tester, 'YES');
      await tapText(tester, 'SKIP');
    }
    await shot(tester, '09_thanks');
    final card = find.text('SHARE RESULT');
    await tester.ensureVisible(card);
    await shot(tester, '10_end_buttons');

    // Home and stats with the updated score.
    await tapText(tester, 'BACK HOME');
    await shot(tester, '11_home_after');
    await tapText(tester, 'STATS');
    await shot(tester, '12_stats');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await shot(tester, '13_stats_bottom');

    // Share sheet last: it is native, so the test cannot close it.
    await tapText(tester, 'SHARE MY RECORD');
    await wait(tester, 2000);
    await shot(tester, '14_share_sheet', holdMs: 4000);
  });
}
