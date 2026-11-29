import 'package:_20q/core/database/app_database.dart';
import 'package:_20q/engine/models.dart';
import 'package:_20q/features/game/presentation/providers/game_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'controller keeps inference outside provider and advances state',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(database)],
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
}
