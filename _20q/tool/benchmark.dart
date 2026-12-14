import 'dart:io';

import 'package:_20q/core/database/app_database.dart';
import 'package:_20q/engine/models.dart';
import 'package:_20q/engine/twenty_q_engine.dart';
import 'package:drift/native.dart';

import 'src/bundle_loader.dart';

// ignore_for_file: avoid_print

Future<void> main(List<String> arguments) async {
  final knowledge = loadBundle(arguments);
  final temp = await Directory.systemTemp.createTemp('twenty_q_benchmark_');
  final file = File('${temp.path}/twenty_q.sqlite');
  final database = AppDatabase(NativeDatabase(file));
  await database.initialize(knowledge);
  await database.close();

  final durations = <int>[];
  for (var i = 0; i < 250; i++) {
    final engine = TwentyQEngine(
      entities: knowledge.entities,
      properties: knowledge.properties,
    );
    final stopwatch = Stopwatch()..start();
    final action = engine.startGame(id: 'benchmark-$i');
    if (action is AskQuestion) {
      engine.submitAnswer(action.property.id, GameAnswer.yes);
    }
    stopwatch.stop();
    durations.add(stopwatch.elapsedMicroseconds);
  }
  durations.sort();
  final average = durations.reduce((a, b) => a + b) / durations.length / 1000;
  final p95 = durations[(durations.length * 0.95).floor()] / 1000;
  print('Database bytes: ${await file.length()}');
  print(
    'Relationships: ${knowledge.entities.fold<int>(0, (sum, entity) => sum + entity.properties.length)}',
  );
  print('Start + first update average: ${average.toStringAsFixed(3)} ms');
  print('Start + first update P95: ${p95.toStringAsFixed(3)} ms');
  await temp.delete(recursive: true);
}
