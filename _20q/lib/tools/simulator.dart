import 'dart:math' as math;

import '../engine/engine_config.dart';
import '../engine/models.dart';
import '../engine/twenty_q_engine.dart';

class EntitySimulation {
  const EntitySimulation({
    required this.entity,
    required this.success,
    required this.turns,
  });
  final KnowledgeEntity entity;
  final bool success;
  final int turns;
}

class SimulationReport {
  const SimulationReport({required this.results, required this.questionUsage});
  final List<EntitySimulation> results;
  final Map<String, int> questionUsage;

  int get total => results.length;
  int get correct => results.where((result) => result.success).length;
  int get failed => total - correct;
  double get accuracy => total == 0 ? 0 : correct / total;
  double get averageTurns => total == 0
      ? 0
      : results.fold<int>(0, (sum, result) => sum + result.turns) / total;

  int percentile(double percentile) {
    if (results.isEmpty) return 0;
    final values = results.map((result) => result.turns).toList()..sort();
    final index = ((values.length - 1) * percentile).ceil();
    return values[index];
  }

  int get medianTurns => percentile(0.5);
  int get p90Turns => percentile(0.9);
  int get p95Turns => percentile(0.95);

  List<EntitySimulation> get hardest {
    final sorted = [...results]
      ..sort((a, b) {
        final success = a.success == b.success ? 0 : (a.success ? 1 : -1);
        return success != 0 ? success : b.turns.compareTo(a.turns);
      });
    return sorted.take(20).toList(growable: false);
  }
}

class EngineSimulator {
  const EngineSimulator({
    required this.entities,
    required this.properties,
    this.config = const EngineConfig(),
  });

  final List<KnowledgeEntity> entities;
  final List<KnowledgeProperty> properties;
  final EngineConfig config;

  SimulationReport runAll({double noiseRate = 0, int seed = 20}) {
    final random = math.Random(seed);
    final results = <EntitySimulation>[];
    final usage = <String, int>{};
    for (final target in entities) {
      final engine = TwentyQEngine(
        entities: entities,
        properties: properties,
        config: config,
        random: math.Random(seed * 1000 + target.id),
      );
      var action = engine.startGame(id: 'simulation-${target.id}');
      var success = false;
      while (true) {
        switch (action) {
          case AskQuestion():
            usage.update(
              action.property.key,
              (value) => value + 1,
              ifAbsent: () => 1,
            );
            var answer = _answerFor(target.probabilityFor(action.property.id));
            if (noiseRate > 0 && random.nextDouble() < noiseRate) {
              answer = _adjacentNoisyAnswer(answer, random.nextBool());
            }
            action = engine.submitAnswer(action.property.id, answer);
          case MakeGuess():
            final correct = action.candidate.entity.id == target.id;
            action = engine.submitGuessResult(
              action.candidate.entity.id,
              correct,
            );
          case GameWon():
            success = true;
            break;
          case GameLost():
            break;
        }
        if (action is GameWon) {
          success = true;
          break;
        }
        if (action is GameLost) break;
      }
      results.add(
        EntitySimulation(
          entity: target,
          success: success,
          turns: engine.session.turn,
        ),
      );
    }
    return SimulationReport(results: results, questionUsage: usage);
  }

  GameAnswer _answerFor(double probability) => switch (probability) {
    >= 0.85 => GameAnswer.yes,
    >= 0.6 => GameAnswer.probably,
    > 0.4 => GameAnswer.unknown,
    > 0.15 => GameAnswer.probablyNot,
    _ => GameAnswer.no,
  };

  GameAnswer _adjacentNoisyAnswer(GameAnswer answer, bool towardYes) {
    final values = GameAnswer.values;
    final index = values.indexOf(answer);
    return values[(index + (towardYes ? -1 : 1)).clamp(0, values.length - 1)];
  }
}
