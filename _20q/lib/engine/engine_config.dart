import 'models.dart';

class EngineConfig {
  const EngineConfig({
    this.maxTurns = 20,
    this.guessThreshold = 0.85,
    this.guessRatioThreshold = 3,
    this.lateGuessThreshold = 0.4,
    this.lateGuessRatioThreshold = 1.5,
    this.speculativeGuessThreshold = 0.5,
    this.speculativeGainCeiling = 0.35,
    this.questionVarietyTolerance = 0.05,
    this.openingVarietyTolerance = 0.2,
    this.openingTurns = 3,
    this.probabilityFloor = 0.01,
    this.minimumInformationGain = 0.005,
    this.activeCandidateLimit = 300,
    this.answerEvidence = const {
      GameAnswer.yes: 1,
      GameAnswer.probably: 0.75,
      GameAnswer.unknown: 0.5,
      GameAnswer.probablyNot: 0.25,
      GameAnswer.no: 0,
    },
  });

  final int maxTurns;

  /// Required top-candidate probability on turn 1. It relaxes linearly
  /// towards [lateGuessThreshold] by the last turn.
  final double guessThreshold;

  /// Required top / runner-up ratio on turn 1. It relaxes linearly towards
  /// [lateGuessRatioThreshold] by the last turn.
  final double guessRatioThreshold;
  final double lateGuessThreshold;
  final double lateGuessRatioThreshold;

  /// Guess early when the top candidate is at least this likely and the best
  /// remaining question gains less than [speculativeGainCeiling] bits.
  final double speculativeGuessThreshold;
  final double speculativeGainCeiling;

  /// Questions whose information gain is within this fraction of the best
  /// question are treated as equally good; one is picked at random.
  /// Set to 0 for fully deterministic question order.
  final double questionVarietyTolerance;

  /// Wider variety window used for the first [openingTurns] turns, so the
  /// opening questions differ between games. Set to 0 to disable.
  final double openingVarietyTolerance;
  final int openingTurns;

  final double probabilityFloor;
  final double minimumInformationGain;
  final int activeCandidateLimit;
  final Map<GameAnswer, double> answerEvidence;
}
