import 'package:_20q/engine/engine_config.dart';
import 'package:_20q/engine/guess_strategy.dart';
import 'package:_20q/engine/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const entity = KnowledgeEntity(
    id: 1,
    name: 'A',
    category: 'x',
    popularity: 1,
    properties: {},
  );
  const other = KnowledgeEntity(
    id: 2,
    name: 'B',
    category: 'x',
    popularity: 1,
    properties: {},
  );
  const strategy = GuessStrategy(EngineConfig());

  test('high confidence with separation triggers guess', () {
    expect(
      strategy.shouldGuess(const [
        Candidate(entity: entity, probability: 0.9),
        Candidate(entity: other, probability: 0.1),
      ]),
      isTrue,
    );
  });

  test('low confidence and close candidates avoid guess', () {
    expect(
      strategy.shouldGuess(const [
        Candidate(entity: entity, probability: 0.6),
        Candidate(entity: other, probability: 0.4),
      ]),
      isFalse,
    );
    expect(
      strategy.shouldGuess(const [
        Candidate(entity: entity, probability: 0.86),
        Candidate(entity: other, probability: 0.3),
      ]),
      isFalse,
    );
  });

  test('confidence bar relaxes as turns run out', () {
    const candidates = [
      Candidate(entity: entity, probability: 0.6),
      Candidate(entity: other, probability: 0.25),
    ];
    expect(strategy.shouldGuess(candidates, turn: 2), isFalse);
    expect(strategy.shouldGuess(candidates, turn: 16), isTrue);
  });

  test('speculative guess when no question is informative', () {
    const candidates = [
      Candidate(entity: entity, probability: 0.55),
      Candidate(entity: other, probability: 0.3),
    ];
    expect(
      strategy.shouldGuess(candidates, turn: 3, bestInformationGain: 1.2),
      isFalse,
    );
    expect(
      strategy.shouldGuess(candidates, turn: 3, bestInformationGain: 0.2),
      isTrue,
    );
  });
}
