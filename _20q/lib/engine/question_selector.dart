import 'candidate_ranker.dart';
import 'entropy_calculator.dart';
import 'models.dart';

class QuestionSelector {
  const QuestionSelector(this.entropyCalculator, this.ranker);

  final EntropyCalculator entropyCalculator;
  final CandidateRanker ranker;

  List<QuestionScore> rankQuestions({
    required List<Candidate> candidates,
    required List<KnowledgeProperty> properties,
    required Set<int> askedPropertyIds,
  }) {
    if (candidates.isEmpty) return const [];
    final currentEntropy = entropyCalculator.calculateEntropy(
      candidates.map((candidate) => candidate.probability),
    );
    final scores = <QuestionScore>[];
    for (final property in properties) {
      if (askedPropertyIds.contains(property.id)) continue;
      var yesMass = 0.0;
      for (final candidate in candidates) {
        final entity = candidate.entity;
        final confidence = entity.confidenceFor(property.id).clamp(0.0, 1.0);
        final raw = entity.probabilityFor(property.id);
        final expected = 0.5 + ((raw - 0.5) * confidence);
        yesMass += candidate.probability * expected;
      }
      if (yesMass <= 0.001 || yesMass >= 0.999) continue;

      final yesPosterior = <double>[];
      final noPosterior = <double>[];
      for (final candidate in candidates) {
        final entity = candidate.entity;
        final confidence = entity.confidenceFor(property.id).clamp(0.0, 1.0);
        final raw = entity.probabilityFor(property.id);
        final expected = 0.5 + ((raw - 0.5) * confidence);
        yesPosterior.add(candidate.probability * expected / yesMass);
        noPosterior.add(candidate.probability * (1 - expected) / (1 - yesMass));
      }
      final expectedEntropy =
          yesMass * entropyCalculator.calculateEntropy(yesPosterior) +
          (1 - yesMass) * entropyCalculator.calculateEntropy(noPosterior);
      scores.add(
        QuestionScore(
          property: property,
          informationGain: currentEntropy - expectedEntropy,
        ),
      );
    }
    scores.sort((a, b) {
      final gain = b.informationGain.compareTo(a.informationGain);
      return gain != 0 ? gain : a.property.id.compareTo(b.property.id);
    });
    return scores;
  }
}
