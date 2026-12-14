import 'dart:async';
import 'dart:math' as math;

import 'package:_20q/data/seed_knowledge.dart';
import 'package:_20q/engine/models.dart';
import 'package:_20q/features/ai/domain/entity_profiler.dart';
import 'package:_20q/features/ai/domain/personality.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_llm.dart';

void main() {
  final properties = SeedKnowledge.properties;
  final ids = {for (final p in properties) p.key: p.id};

  test('profiler asks only questions relevant to the category', () {
    final questions = EntityProfiler.questionsFor(
      category: 'animal',
      entities: SeedKnowledge.entities,
      properties: properties,
      known: {ids['mammal']!},
      limit: 40,
    );
    final keys = questions.map((q) => q.key).toSet();
    expect(keys, contains('has_fur'));
    expect(keys, isNot(contains('mammal')));
    expect(keys, isNot(contains('uses_racket')));
    expect(keys, isNot(contains('has_screen')));
  });

  test('parser accepts messy replies and ignores unknown keys', () {
    final questions = properties
        .where((p) => ['has_fur', 'can_fly', 'nocturnal'].contains(p.key))
        .toList();
    final parsed = EntityProfiler.parse(
      'Sure!\nhas_fur: Y\n- can_fly = **N**\nnocturnal: U\nbogus: Y',
      questions,
    );
    expect(parsed, {
      ids['has_fur']: 0.95,
      ids['can_fly']: 0.05,
      ids['nocturnal']: 0.8,
    });
  });

  test('profile batches questions and merges answers', () async {
    final llm = FakeLlm((prompt) {
      final keys = RegExp(
        r'^([a-z_0-9]+): ',
        multiLine: true,
      ).allMatches(prompt).map((m) => m.group(1)).toList();
      return keys.map((k) => '$k: Y').join('\n');
    });
    final facts = await EntityProfiler(llm, maxQuestions: 25).profile(
      name: 'Hedgehog',
      category: 'animal',
      entities: SeedKnowledge.entities,
      properties: properties,
      known: const {},
    );
    expect(llm.prompts, hasLength(3));
    expect(facts, hasLength(25));
    expect(facts.values.every((p) => p == 0.95), isTrue);
  });

  test('personality uses the model and falls back when it fails', () async {
    final good = Personality(llm: FakeLlm((_) => '"Easy peasy!"\nMore text'));
    expect(await good.line(Moment.won, subject: 'Lion'), 'Easy peasy!');

    final broken = Personality(
      llm: FakeLlm((_) => throw StateError('no model')),
      random: math.Random(1),
    );
    expect(
      Personality.fallback[Moment.lost],
      contains(await broken.line(Moment.lost)),
    );

    final slow = Personality(
      llm: FakeLlm((_) => Completer<String>().future),
      timeout: const Duration(milliseconds: 10),
    );
    expect(
      Personality.fallback[Moment.won],
      contains(await slow.line(Moment.won)),
    );
    expect(await Personality().line(Moment.guessUnsure), isNotEmpty);
  });

  test('a known entity list ignores unrelated categories', () {
    const entity = KnowledgeEntity(
      id: 1,
      name: 'X',
      category: 'sport',
      popularity: 1,
      properties: {1: 1},
    );
    expect(
      EntityProfiler.questionsFor(
        category: 'animal',
        entities: const [entity],
        properties: properties,
        known: const {},
        limit: 5,
      ),
      isEmpty,
    );
  });
}
