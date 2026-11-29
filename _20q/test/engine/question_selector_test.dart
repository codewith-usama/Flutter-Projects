import 'package:_20q/engine/candidate_ranker.dart';
import 'package:_20q/engine/entropy_calculator.dart';
import 'package:_20q/engine/models.dart';
import 'package:_20q/engine/question_selector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const split = KnowledgeProperty(id: 1, key: 'split', question: 'Split?');
  const useless = KnowledgeProperty(id: 2, key: 'same', question: 'Same?');
  const entities = [
    KnowledgeEntity(
      id: 1,
      name: 'A',
      category: 'x',
      popularity: 1,
      properties: {1: 1, 2: 1},
    ),
    KnowledgeEntity(
      id: 2,
      name: 'B',
      category: 'x',
      popularity: 1,
      properties: {1: 0, 2: 1},
    ),
  ];
  final candidates = [
    Candidate(entity: entities[0], probability: 0.5),
    Candidate(entity: entities[1], probability: 0.5),
  ];
  const selector = QuestionSelector(EntropyCalculator(), CandidateRanker());

  test('selects high-information question deterministically', () {
    final first = selector.rankQuestions(
      candidates: candidates,
      properties: const [useless, split],
      askedPropertyIds: const {},
    );
    expect(first.first.property.id, split.id);
    expect(first.first.informationGain, closeTo(1, 1e-10));
  });

  test('does not repeat answered questions', () {
    final result = selector.rankQuestions(
      candidates: candidates,
      properties: const [split, useless],
      askedPropertyIds: const {1},
    );
    expect(result.every((score) => score.property.id != 1), isTrue);
  });
}
