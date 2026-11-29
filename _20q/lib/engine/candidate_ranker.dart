import 'models.dart';

class CandidateRanker {
  const CandidateRanker();

  List<Candidate> normalizeAndRank(Iterable<Candidate> candidates) {
    final valid = candidates
        .map(
          (candidate) => candidate.copyWith(
            probability:
                candidate.probability.isFinite && candidate.probability > 0
                ? candidate.probability
                : 0,
          ),
        )
        .toList();
    final total = valid.fold<double>(0, (sum, item) => sum + item.probability);
    final fallback = valid.isEmpty ? 0.0 : 1 / valid.length;
    final normalized =
        valid
            .map(
              (candidate) => candidate.copyWith(
                probability: total > 0
                    ? candidate.probability / total
                    : fallback,
              ),
            )
            .toList()
          ..sort((a, b) {
            final probability = b.probability.compareTo(a.probability);
            return probability != 0
                ? probability
                : a.entity.id.compareTo(b.entity.id);
          });
    return normalized;
  }

  Candidate? topCandidate(List<Candidate> candidates) =>
      candidates.isEmpty ? null : candidates.first;

  List<Candidate> topCandidates(List<Candidate> candidates, int count) =>
      candidates.take(count).toList(growable: false);
}
