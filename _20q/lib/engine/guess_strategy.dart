import 'engine_config.dart';
import 'models.dart';

class GuessStrategy {
  const GuessStrategy(this.config);
  final EngineConfig config;

  bool shouldGuess(List<Candidate> candidates) {
    if (candidates.isEmpty) return false;
    final top = candidates.first.probability;
    final second = candidates.length > 1 ? candidates[1].probability : 0;
    final ratio = second <= 0 ? double.infinity : top / second;
    return top >= config.guessThreshold && ratio >= config.guessRatioThreshold;
  }
}
