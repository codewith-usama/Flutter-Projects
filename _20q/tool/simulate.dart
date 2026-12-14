import 'package:_20q/tools/simulator.dart';

import 'src/bundle_loader.dart';

// ignore_for_file: avoid_print

void main(List<String> arguments) {
  final knowledge = loadBundle(arguments);
  final noise = arguments.contains('--noisy') ? 0.05 : 0.0;
  final report = EngineSimulator(
    entities: knowledge.entities,
    properties: knowledge.properties,
  ).runAll(noiseRate: noise);

  print('20Q simulation${noise > 0 ? ' (5% adjacent-answer noise)' : ''}');
  print('Entities: ${report.total}');
  print('Correct: ${report.correct}');
  print('Failed: ${report.failed}');
  print('Accuracy: ${(report.accuracy * 100).toStringAsFixed(1)}%');
  print('Average turns: ${report.averageTurns.toStringAsFixed(2)}');
  print('Median turns: ${report.medianTurns}');
  print('P90 turns: ${report.p90Turns}');
  print('P95 turns: ${report.p95Turns}');
  print(
    'Hardest: ${report.hardest.map((item) => '${item.entity.name} (${item.turns}${item.success ? '' : ', failed'})').join(', ')}',
  );
  final usage = report.questionUsage.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  print(
    'Most used: ${usage.take(10).map((item) => '${item.key} (${item.value})').join(', ')}',
  );
  print(
    'Least used: ${usage.reversed.take(10).map((item) => '${item.key} (${item.value})').join(', ')}',
  );
}
