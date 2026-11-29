import 'package:_20q/data/seed_knowledge.dart';
import 'package:_20q/tools/simulator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('curated knowledge base exceeds Phase 1 accuracy target', () {
    final report = EngineSimulator(
      entities: SeedKnowledge.entities,
      properties: SeedKnowledge.properties,
    ).runAll();
    expect(report.total, 100);
    expect(
      report.accuracy,
      greaterThanOrEqualTo(0.9),
      reason:
          'Failures: ${report.results.where((item) => !item.success).map((item) => item.entity.name).join(', ')}',
    );
    expect(report.p95Turns, lessThanOrEqualTo(20));
  });

  test('deterministic noisy simulation remains measurable', () {
    final simulator = EngineSimulator(
      entities: SeedKnowledge.entities,
      properties: SeedKnowledge.properties,
    );
    final first = simulator.runAll(noiseRate: 0.05, seed: 42);
    final second = simulator.runAll(noiseRate: 0.05, seed: 42);
    expect(first.correct, second.correct);
    expect(first.averageTurns, second.averageTurns);
  });
}
