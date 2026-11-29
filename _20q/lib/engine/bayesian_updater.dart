import 'candidate_ranker.dart';
import 'engine_config.dart';
import 'models.dart';

class BayesianUpdater {
  const BayesianUpdater(this.config, this.ranker);

  final EngineConfig config;
  final CandidateRanker ranker;

  List<Candidate> update(
    List<Candidate> candidates,
    int propertyId,
    GameAnswer answer,
  ) {
    final evidence = config.answerEvidence[answer] ?? 0.5;
    final updated = candidates.map((candidate) {
      final entity = candidate.entity;
      final rawProbability = entity.probabilityFor(propertyId);
      final confidence = entity.confidenceFor(propertyId).clamp(0.0, 1.0);
      final expected = 0.5 + ((rawProbability - 0.5) * confidence);
      final likelihood =
          (evidence * expected) + ((1 - evidence) * (1 - expected));
      return candidate.copyWith(
        probability:
            candidate.probability *
            likelihood.clamp(config.probabilityFloor, 1),
      );
    });
    return ranker.normalizeAndRank(updated);
  }
}
