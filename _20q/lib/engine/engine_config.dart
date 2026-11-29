import 'models.dart';

class EngineConfig {
  const EngineConfig({
    this.maxTurns = 20,
    this.guessThreshold = 0.85,
    this.guessRatioThreshold = 3,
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
  final double guessThreshold;
  final double guessRatioThreshold;
  final double probabilityFloor;
  final double minimumInformationGain;
  final int activeCandidateLimit;
  final Map<GameAnswer, double> answerEvidence;
}
