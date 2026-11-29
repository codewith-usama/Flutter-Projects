import 'package:_20q/engine/bayesian_updater.dart';
import 'package:_20q/engine/candidate_ranker.dart';
import 'package:_20q/engine/engine_config.dart';
import 'package:_20q/engine/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ranker = CandidateRanker();
  const config = EngineConfig();
  const updater = BayesianUpdater(config, ranker);
  const propertyId = 1;
  const trueEntity = KnowledgeEntity(
    id: 1,
    name: 'True',
    category: 'test',
    popularity: 1,
    properties: {propertyId: 1},
  );
  const falseEntity = KnowledgeEntity(
    id: 2,
    name: 'False',
    category: 'test',
    popularity: 1,
    properties: {propertyId: 0},
  );
  const candidates = [
    Candidate(entity: trueEntity, probability: 0.5),
    Candidate(entity: falseEntity, probability: 0.5),
  ];

  test('positive and negative evidence change ranking', () {
    expect(
      updater.update(candidates, propertyId, GameAnswer.yes).first.entity.id,
      1,
    );
    expect(
      updater.update(candidates, propertyId, GameAnswer.no).first.entity.id,
      2,
    );
  });

  test('unknown evidence leaves candidates equal', () {
    final result = updater.update(candidates, propertyId, GameAnswer.unknown);
    expect(result[0].probability, closeTo(0.5, 1e-10));
    expect(result[1].probability, closeTo(0.5, 1e-10));
  });

  test('normalizes and probability floor prevents collapse', () {
    final result = updater.update(candidates, propertyId, GameAnswer.yes);
    expect(
      result.fold<double>(0, (sum, item) => sum + item.probability),
      closeTo(1, 1e-10),
    );
    expect(result.last.probability, greaterThan(0));
  });
}
