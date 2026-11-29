import 'package:_20q/engine/engine_config.dart';
import 'package:_20q/engine/models.dart';
import 'package:_20q/engine/twenty_q_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const property = KnowledgeProperty(id: 1, key: 'trait', question: 'Trait?');
  const entities = [
    KnowledgeEntity(
      id: 1,
      name: 'A',
      category: 'x',
      popularity: 1,
      properties: {1: 1},
    ),
    KnowledgeEntity(
      id: 2,
      name: 'B',
      category: 'x',
      popularity: 1,
      properties: {1: 0},
    ),
  ];

  test('starts, asks, updates, and wins', () {
    final engine = TwentyQEngine(
      entities: entities,
      properties: const [property],
    );
    final first = engine.startGame(id: 'test');
    expect(first, isA<AskQuestion>());
    expect(engine.session.turn, 1);
    final next = engine.submitAnswer(1, GameAnswer.yes);
    expect(engine.session.answers[1], GameAnswer.yes);
    expect(engine.session.turn, 2);
    expect(next, isA<MakeGuess>());
    final won = engine.submitGuessResult(
      (next as MakeGuess).candidate.entity.id,
      true,
    );
    expect(won, isA<GameWon>());
    expect(engine.session.status, GameStatus.won);
  });

  test('wrong guess recovers and max turn loss stops game', () {
    final engine = TwentyQEngine(
      entities: entities,
      properties: const [property],
      config: const EngineConfig(maxTurns: 2),
    );
    final first = engine.startGame(id: 'test');
    final guess = engine.submitAnswer(
      (first as AskQuestion).property.id,
      GameAnswer.yes,
    );
    final lost = engine.submitGuessResult(
      (guess as MakeGuess).candidate.entity.id,
      false,
    );
    expect(lost, isA<GameLost>());
    expect(engine.session.status, GameStatus.lost);
  });
}
