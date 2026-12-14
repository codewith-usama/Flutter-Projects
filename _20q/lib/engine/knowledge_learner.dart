import 'models.dart';

/// One stored entity/property fact, as the learner sees it.
class PropertyFact {
  const PropertyFact({
    required this.probability,
    required this.confidence,
    this.observations = 0,
  });

  /// A fact the knowledge base has never seen: neutral and unconfident.
  static const unknown = PropertyFact(probability: 0.5, confidence: 0);

  final double probability;
  final double confidence;

  /// How many player answers have been folded into this fact.
  final int observations;
}

/// Updates entity knowledge from finished games, the way the original 20Q
/// improved: every answer a player gives about the thing they were thinking
/// of nudges that thing's stored probability towards the answer.
///
/// Each fact acts as a running average whose weight comes from its
/// confidence. A fact nobody knew takes the first answer directly. A learned
/// fact averages over its answers. A curated fact (confidence 1) is worth
/// [priorStrength] answers, so one careless player can't overturn it.
class KnowledgeLearner {
  const KnowledgeLearner({
    this.priorStrength = 8,
    this.confidenceRamp = 0.5,
    this.answerTargets = const {
      GameAnswer.yes: 1,
      GameAnswer.probably: 0.75,
      GameAnswer.probablyNot: 0.25,
      GameAnswer.no: 0,
    },
  });

  /// How many player answers a fully confident fact is worth.
  final double priorStrength;

  /// Confidence after w answers is w / (w + confidenceRamp): one answer
  /// gives 0.67, two 0.8, three 0.86.
  final double confidenceRamp;

  /// Answers missing here (such as "don't know") teach nothing.
  final Map<GameAnswer, double> answerTargets;

  /// Returns the updated fact, or null when [answer] carries no information.
  PropertyFact? learn(PropertyFact existing, GameAnswer answer) {
    final target = answerTargets[answer];
    if (target == null) return null;
    final confidence = existing.confidence.clamp(0.0, 1.0);
    final weight = confidence >= 1
        ? priorStrength
        : _min(confidence / (1 - confidence) * confidenceRamp, priorStrength);
    final probability =
        existing.probability + (target - existing.probability) / (weight + 1);
    final newWeight = weight + 1;
    return PropertyFact(
      probability: probability.clamp(0.0, 1.0),
      confidence: _max(confidence, newWeight / (newWeight + confidenceRamp)),
      observations: existing.observations + 1,
    );
  }

  /// Applies every informative answer of a game to one entity's facts.
  /// Returns only the facts that changed, keyed by property id.
  Map<int, PropertyFact> learnFromAnswers(
    Map<int, PropertyFact> existing,
    Map<int, GameAnswer> answers,
  ) => {
    for (final entry in answers.entries)
      entry.key: ?learn(
        existing[entry.key] ?? PropertyFact.unknown,
        entry.value,
      ),
  };

  static double _max(double a, double b) => a > b ? a : b;
  static double _min(double a, double b) => a < b ? a : b;
}
