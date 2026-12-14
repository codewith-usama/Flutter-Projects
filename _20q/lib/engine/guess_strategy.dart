import 'engine_config.dart';
import 'models.dart';

class GuessStrategy {
  const GuessStrategy(this.config);
  final EngineConfig config;

  /// Whether the engine should guess instead of asking another question.
  ///
  /// The confidence bar starts strict and relaxes as turns run out, so the
  /// engine takes more risks late in the game. [bestInformationGain] enables
  /// a speculative guess when no remaining question is very informative.
  bool shouldGuess(
    List<Candidate> candidates, {
    int turn = 1,
    double? bestInformationGain,
  }) {
    if (candidates.isEmpty) return false;
    final top = candidates.first.probability;
    final second = candidates.length > 1 ? candidates[1].probability : 0;
    final ratio = second <= 0 ? double.infinity : top / second;

    final progress = config.maxTurns <= 1
        ? 1.0
        : ((turn - 1) / (config.maxTurns - 1)).clamp(0.0, 1.0);
    final threshold = _lerp(
      config.guessThreshold,
      config.lateGuessThreshold,
      progress,
    );
    final ratioThreshold = _lerp(
      config.guessRatioThreshold,
      config.lateGuessRatioThreshold,
      progress,
    );
    if (top >= threshold && ratio >= ratioThreshold) return true;

    return bestInformationGain != null &&
        top >= config.speculativeGuessThreshold &&
        ratio >= config.lateGuessRatioThreshold &&
        bestInformationGain < config.speculativeGainCeiling;
  }

  static double _lerp(double from, double to, double t) =>
      from + (to - from) * t;
}
