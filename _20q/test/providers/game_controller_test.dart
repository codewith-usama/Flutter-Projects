import 'package:_20q/core/database/app_database.dart';
import 'package:_20q/data/knowledge_bundle.dart';
import 'package:_20q/engine/models.dart';
import 'package:_20q/features/ai/presentation/ai_providers.dart';
import 'package:_20q/features/feedback/game_feedback.dart';
import 'package:_20q/features/feedback/sound_player.dart';
import 'package:_20q/features/game/presentation/providers/game_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_llm.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'controller keeps inference outside provider and advances state',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(database),
          knowledgeBundleProvider.overrideWith(
            (ref) async => KnowledgeBundle.seed(),
          ),
          localLlmProvider.overrideWithValue(FakeLlm.absent()),
          soundPlayerProvider.overrideWithValue(const SilentSoundPlayer()),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container.read(gameControllerProvider.future);
      final controller = container.read(gameControllerProvider.notifier);
      await controller.startGame();
      final first = container.read(gameControllerProvider).value!.action;
      expect(first, isA<AskQuestion>());
      await controller.answer(GameAnswer.yes);
      final session = container.read(gameControllerProvider).value!.session!;
      expect(session.turn, 2);
      expect(session.answers, isNotEmpty);
    },
  );

  test('with AI on, teaching a new thing fills in more facts', () async {
    final database = AppDatabase(NativeDatabase.memory());
    final llm = FakeLlm((prompt) {
      final keys = RegExp(
        r'^([a-z_0-9]+): ',
        multiLine: true,
      ).allMatches(prompt).map((m) => m.group(1));
      return keys.map((k) => '$k: Y').join('\n');
    });
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        knowledgeBundleProvider.overrideWith(
          (ref) async => KnowledgeBundle.seed(),
        ),
        localLlmProvider.overrideWithValue(llm),
        soundPlayerProvider.overrideWithValue(const SilentSoundPlayer()),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    await container.read(aiControllerProvider.notifier).setEnabled(true);
    expect(container.read(activeLlmProvider), same(llm));

    await container.read(gameControllerProvider.future);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.startGame();
    for (var i = 0; i < 40; i++) {
      final action = container.read(gameControllerProvider).value!.action;
      if (action is AskQuestion) {
        await controller.answer(
          action.property.key == 'animal' ? GameAnswer.yes : GameAnswer.no,
        );
      } else if (action is MakeGuess) {
        await controller.confirmGuess(false);
      } else {
        break;
      }
    }
    expect(
      container.read(gameControllerProvider).value!.action,
      isA<GameLost>(),
    );

    await controller.submitUnknown('Axolotl');
    // Let the background profiling finish.
    for (var i = 0; i < 50 && llm.prompts.length < 2; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final state = container.read(gameControllerProvider).value!;
    expect(state.taughtEntity!.isNew, isTrue);
    expect(state.learningMore, isFalse);
    expect(llm.prompts, isNotEmpty);
    final knowledge = await database.loadKnowledge();
    final axolotl = knowledge.entities.firstWhere((e) => e.name == 'Axolotl');
    final generated = axolotl.properties.keys.where(
      (id) => axolotl.confidenceFor(id) == 0.6,
    );
    expect(generated, isNotEmpty);
  });
}
