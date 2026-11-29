import 'package:_20q/core/database/app_database.dart';
import 'package:_20q/engine/models.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('seeds knowledge and persists results and unknown entities', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database.initialize();
    final knowledge = await database.loadKnowledge();
    expect(knowledge.entities.length, 100);
    expect(knowledge.properties.length, 106);

    final session = GameSession(
      id: 'database-test',
      startedAt: DateTime(2026),
      turn: 3,
      candidates: const [],
      askedPropertyIds: const {1},
      answers: const {1: GameAnswer.yes},
      rejectedEntityIds: const {},
      status: GameStatus.won,
      guessedEntityId: 1,
    );
    await database.createGame(session.copyWith(status: GameStatus.inProgress));
    await database.saveAnswer(
      gameId: session.id,
      propertyId: 1,
      answer: GameAnswer.yes,
      questionNumber: 1,
    );
    await database.completeGame(session);
    await database.recordUnknownEntity('New Thing');
    await database.recordUnknownEntity('new thing');

    final statistics = await database.getStatistics();
    expect(statistics.gamesPlayed, 1);
    expect(statistics.gamesWon, 1);
    final unknown = await database.select(database.unknownEntities).getSingle();
    expect(unknown.timesEntered, 2);
  });
}
