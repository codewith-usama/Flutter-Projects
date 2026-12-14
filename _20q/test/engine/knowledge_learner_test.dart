import 'dart:math' as math;

import 'package:_20q/data/seed_knowledge.dart';
import 'package:_20q/engine/knowledge_learner.dart';
import 'package:_20q/engine/models.dart';
import 'package:_20q/engine/twenty_q_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const learner = KnowledgeLearner();

  test('unknown facts are learned quickly but with low confidence', () {
    final once = learner.learn(PropertyFact.unknown, GameAnswer.yes)!;
    expect(once.probability, 1);
    expect(once.confidence, closeTo(2 / 3, 1e-9));
    final twice = learner.learn(once, GameAnswer.yes)!;
    expect(twice.confidence, closeTo(0.8, 1e-9));
    final contradicted = learner.learn(twice, GameAnswer.no)!;
    expect(contradicted.probability, closeTo(2 / 3, 1e-9));
  });

  test('curated facts resist a single contradicting answer', () {
    const curated = PropertyFact(probability: 1, confidence: 1);
    final updated = learner.learn(curated, GameAnswer.no)!;
    expect(updated.probability, closeTo(8 / 9, 1e-9));
    expect(updated.confidence, 1);
    expect(updated.observations, 1);
  });

  test('"don\'t know" teaches nothing', () {
    expect(learner.learn(PropertyFact.unknown, GameAnswer.unknown), isNull);
    expect(
      learner.learnFromAnswers(const {}, const {1: GameAnswer.unknown}),
      isEmpty,
    );
  });

  test('a taught entity is guessed in the next game', () {
    var wins = 0;
    for (var seed = 0; seed < 20; seed++) {
      if (teachAndReplay('Tiger', seed)) wins++;
    }
    expect(wins, greaterThanOrEqualTo(18), reason: '$wins/20 seeds');
  });
}

bool teachAndReplay(String name, int seed) {
  const learner = KnowledgeLearner();
  {
    final target = SeedKnowledge.entities.firstWhere((e) => e.name == name);
    final others = SeedKnowledge.entities.where((e) => e != target).toList();

    GameAnswer answerFor(int propertyId) {
      final p = target.probabilityFor(propertyId);
      return p >= 0.85
          ? GameAnswer.yes
          : p <= 0.15
          ? GameAnswer.no
          : GameAnswer.unknown;
    }

    // Play until the engine wins or gives up; returns null on a win.
    TwentyQEngine? play(List<KnowledgeEntity> entities) {
      final engine = TwentyQEngine(
        entities: entities,
        properties: SeedKnowledge.properties,
        random: math.Random(seed),
      );
      var action = engine.startGame(id: 'learn');
      while (action is AskQuestion || action is MakeGuess) {
        action = switch (action) {
          AskQuestion() => engine.submitAnswer(
            action.property.id,
            answerFor(action.property.id),
          ),
          MakeGuess() => engine.submitGuessResult(
            action.candidate.entity.id,
            action.candidate.entity.id == target.id,
          ),
          _ => action,
        };
      }
      return action is GameWon ? null : engine;
    }

    final lost = play(others);
    if (lost == null) throw StateError('engine should lose without $name');

    // Teach it from that game's answers plus the follow-up questions, as the
    // app does.
    final answers = {
      ...lost.session.answers,
      for (final question in lost.followUpQuestions())
        question.id: answerFor(question.id),
    };
    final learned = learner.learnFromAnswers(const {}, answers);
    final taught = KnowledgeEntity(
      id: target.id,
      name: name,
      category: 'animal',
      popularity: 0.3,
      properties: {for (final e in learned.entries) e.key: e.value.probability},
      propertyConfidence: {
        for (final e in learned.entries) e.key: e.value.confidence,
      },
    );
    return play([...others, taught]) == null;
  }
}
