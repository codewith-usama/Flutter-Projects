import 'dart:math' as math;

class EntropyCalculator {
  const EntropyCalculator();

  double calculateEntropy(Iterable<double> probabilities) {
    var entropy = 0.0;
    for (final probability in probabilities) {
      if (!probability.isFinite || probability <= 0) continue;
      entropy -= probability * (math.log(probability) / math.ln2);
    }
    return entropy;
  }
}
