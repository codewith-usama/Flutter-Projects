// Builds assets/knowledge/knowledge.json with a local LLM served by Ollama.
//
//   ollama serve &                 # if not already running
//   ollama pull gemma3:4b
//   dart run tool/generate_knowledge.dart              # generate + build
//   dart run tool/generate_knowledge.dart --limit 10   # try a few first
//   dart run tool/generate_knowledge.dart --only "Tiger,Sushi"
//   dart run tool/generate_knowledge.dart --build-only # rebuild from cache
//
// Inputs live in tool/knowledge/: entities.tsv (name, category) and
// properties.tsv (key, question, scope). Each entity is asked only the
// questions whose scope includes its category. Answers are cached per model
// in tool/knowledge/cache/<model>.jsonl, so the run can be stopped and
// resumed at any time. Hand-curated facts in lib/data/seed_knowledge.dart
// win over generated ones.

import 'dart:convert';
import 'dart:io';

import 'package:_20q/data/knowledge_bundle.dart';
import 'package:_20q/data/seed_knowledge.dart';
import 'package:_20q/engine/models.dart';

// ignore_for_file: avoid_print

/// Bumped on every build (yyyyMMddHHmm) so installed apps resync.
int _knowledgeVersion() {
  final now = DateTime.now().toUtc();
  String two(int v) => v.toString().padLeft(2, '0');
  return int.parse(
    '${now.year}${two(now.month)}${two(now.day)}${two(now.hour)}${two(now.minute)}',
  );
}

const _dir = 'tool/knowledge';
const _output = 'assets/knowledge/knowledge.json';

/// Category questions answered from the entity's category, not the LLM,
/// because these categories never overlap.
const _exclusiveCategories = {
  'animal',
  'plant',
  'place',
  'person',
  'sport',
  'character',
};

/// Seed facts that were set by category exclusivity rather than judged per
/// entity (the seed says a smartphone is not a "physical object"). The LLM's
/// answer replaces these for curated entities.
const _seedFlagsToReplace = {
  'object',
  'technology',
  'vehicle',
  'food',
  'nature',
};

/// Answer letter -> (probability, confidence).
const _answerScale = {
  'Y': (0.97, 0.9),
  'U': (0.8, 0.8),
  'S': (0.5, 0.5),
  'R': (0.2, 0.8),
  'N': (0.03, 0.9),
};

class _Property {
  _Property(this.id, this.key, this.question, this.scope);
  final int id;
  final String key;
  final String question;
  final Set<String> scope;
  bool appliesTo(String category) =>
      scope.contains('all') || scope.contains(category);
}

Future<void> main(List<String> args) async {
  String? option(String name) {
    final index = args.indexOf(name);
    return index >= 0 && index + 1 < args.length ? args[index + 1] : null;
  }

  final model = option('--model') ?? 'gemma3:4b';
  final host = option('--host') ?? 'http://localhost:11434';
  final limit = int.tryParse(option('--limit') ?? '');
  final only = option('--only')?.split(',').map((s) => s.trim()).toSet();
  final buildOnly = args.contains('--build-only');

  final properties = _readProperties();
  final entities = _readEntities();
  final cacheFile = File('$_dir/cache/${model.replaceAll(':', '_')}.jsonl');
  final cache = _readCache(cacheFile);

  if (!buildOnly) {
    var todo = entities
        .where((e) => !cache.containsKey(e.$1))
        .where((e) => only == null || only.contains(e.$1))
        .toList();
    if (limit != null) todo = todo.take(limit).toList();
    print('Model $model: ${cache.length} cached, ${todo.length} to generate.');
    cacheFile.parent.createSync(recursive: true);
    final sink = cacheFile.openWrite(mode: FileMode.append);
    final client = HttpClient();
    final started = DateTime.now();
    for (var i = 0; i < todo.length; i++) {
      final (name, category) = todo[i];
      final asked = properties
          .where((p) => p.appliesTo(category))
          .where((p) => !_exclusiveCategories.contains(p.key))
          .toList();
      try {
        final answers = await _ask(client, host, model, name, category, asked);
        cache[name] = answers;
        sink.writeln(jsonEncode({'name': name, 'answers': answers}));
        await sink.flush();
        final elapsed = DateTime.now().difference(started);
        final eta = elapsed * ((todo.length - i - 1) / (i + 1));
        print(
          '[${i + 1}/${todo.length}] $name (${asked.length} questions) '
          'eta ${eta.inMinutes}m',
        );
      } catch (error) {
        print('[${i + 1}/${todo.length}] $name FAILED: $error');
      }
    }
    await sink.close();
    client.close();
  }

  final bundle = _build(properties, entities, cache);
  File(_output)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(jsonEncode(bundle.toJson()));
  final facts = bundle.entities.fold<int>(0, (n, e) => n + e.properties.length);
  print(
    'Wrote $_output: ${bundle.entities.length} entities, '
    '${bundle.properties.length} properties, $facts facts.',
  );
  _reportAgreement(bundle, cache, properties);
}

Future<Map<String, String>> _ask(
  HttpClient client,
  String host,
  String model,
  String name,
  String category,
  List<_Property> questions,
) async {
  final prompt = StringBuffer()
    ..writeln('Thing: $name (category: $category)')
    ..writeln()
    ..writeln(
      'For each question, answer how a typical person who knows '
      '"$name" well would answer it in a game of Twenty Questions.',
    )
    ..writeln(
      'Use exactly one letter: Y = yes, U = usually / mostly yes, '
      'S = sometimes / it depends, R = rarely / mostly no, N = no.',
    )
    ..writeln()
    ..writeln('Questions:');
  for (final q in questions) {
    prompt.writeln('${q.key}: ${q.question}');
  }
  final schema = {
    'type': 'object',
    'properties': {
      'fame': {
        'type': 'integer',
        'description': 'How well known it is, 1 (obscure) to 5 (everyone)',
      },
      for (final q in questions)
        q.key: {'type': 'string', 'enum': _answerScale.keys.toList()},
    },
    'required': ['fame', ...questions.map((q) => q.key)],
  };
  final request = await client.postUrl(Uri.parse('$host/api/chat'));
  request.headers.contentType = ContentType.json;
  request.write(
    jsonEncode({
      'model': model,
      'stream': false,
      'format': schema,
      'options': {'temperature': 0, 'seed': 7, 'num_ctx': 8192},
      'messages': [
        {
          'role': 'system',
          'content':
              'You build the knowledge base for a Twenty Questions game. '
              'Answer factually and consistently. Also rate "fame" 1-5.',
        },
        {
          'role': 'user',
          'content':
              '$prompt\nAlso include "fame": how well known "$name" is, 1-5.',
        },
      ],
    }),
  );
  final response = await request.close();
  final body = await response.transform(utf8.decoder).join();
  if (response.statusCode != 200) {
    throw HttpException('HTTP ${response.statusCode}: $body');
  }
  final content = (jsonDecode(body) as Map)['message']['content'] as String;
  final parsed = jsonDecode(content) as Map<String, dynamic>;
  final answers = <String, String>{'fame': '${parsed['fame'] ?? 3}'};
  for (final q in questions) {
    final answer = parsed[q.key];
    if (answer is String && _answerScale.containsKey(answer)) {
      answers[q.key] = answer;
    }
  }
  return answers;
}

KnowledgeBundle _build(
  List<_Property> properties,
  List<(String, String)> entities,
  Map<String, Map<String, String>> cache,
) {
  final curated = {for (final e in SeedKnowledge.entities) e.name: e};
  final idForKey = {for (final p in properties) p.key: p.id};
  final replaceIds = _seedFlagsToReplace.map((k) => idForKey[k]!).toSet();
  var nextId = curated.values.fold<int>(0, (m, e) => e.id > m ? e.id : m) + 1;

  final result = <KnowledgeEntity>[];
  final sources = <int, String>{};
  for (final (name, category) in entities) {
    final answers = cache[name];
    final seed = curated[name];
    if (answers == null && seed == null) continue; // Not generated yet.

    final probabilities = <int, double>{};
    final confidences = <int, double>{};
    for (final key in _exclusiveCategories) {
      probabilities[idForKey[key]!] = key == category ? 1 : 0;
      confidences[idForKey[key]!] = 1;
    }
    answers?.forEach((key, letter) {
      final id = idForKey[key];
      final scale = _answerScale[letter];
      if (id == null || scale == null) return;
      if (_exclusiveCategories.contains(key)) return;
      probabilities[id] = scale.$1;
      confidences[id] = scale.$2;
    });
    if (seed != null) {
      for (final entry in seed.properties.entries) {
        if (replaceIds.contains(entry.key) && answers != null) continue;
        probabilities[entry.key] = entry.value;
        confidences[entry.key] = seed.confidenceFor(entry.key);
      }
    }

    final fame = int.tryParse(answers?['fame'] ?? '') ?? 3;
    final id = seed?.id ?? nextId++;
    result.add(
      KnowledgeEntity(
        id: id,
        name: name,
        category: category,
        popularity: seed?.popularity ?? (0.2 + 0.15 * fame.clamp(1, 5)),
        properties: probabilities,
        propertyConfidence: confidences,
      ),
    );
    sources[id] = seed != null ? 'seed' : 'llm';
  }
  return KnowledgeBundle(
    version: _knowledgeVersion(),
    properties: [
      for (final p in properties)
        KnowledgeProperty(id: p.id, key: p.key, question: p.question),
    ],
    entities: result,
    sources: sources,
  );
}

/// How often the LLM agrees with the hand-curated facts: a quality check.
void _reportAgreement(
  KnowledgeBundle bundle,
  Map<String, Map<String, String>> cache,
  List<_Property> properties,
) {
  final keyForId = {for (final p in properties) p.id: p.key};
  var agree = 0;
  var total = 0;
  final disagreements = <String>[];
  for (final seed in SeedKnowledge.entities) {
    final answers = cache[seed.name];
    if (answers == null) continue;
    for (final entry in seed.properties.entries) {
      final key = keyForId[entry.key]!;
      if (_exclusiveCategories.contains(key) ||
          _seedFlagsToReplace.contains(key)) {
        continue;
      }
      final letter = answers[key];
      if (letter == null || letter == 'S') continue;
      total++;
      final llmYes = letter == 'Y' || letter == 'U';
      if (llmYes == (entry.value >= 0.5)) {
        agree++;
      } else {
        disagreements.add('${seed.name}.$key=$letter');
      }
    }
  }
  if (total == 0) return;
  print(
    'Agreement with curated facts: $agree/$total '
    '(${(agree / total * 100).toStringAsFixed(1)}%)',
  );
  if (disagreements.isNotEmpty) {
    print('Sample disagreements: ${disagreements.take(25).join(', ')}');
  }
}

List<_Property> _readProperties() {
  final lines = _rows('$_dir/properties.tsv');
  return [
    for (var i = 0; i < lines.length; i++)
      _Property(
        i + 1,
        lines[i][0],
        lines[i][1],
        lines[i][2].split(',').map((s) => s.trim()).toSet(),
      ),
  ];
}

List<(String, String)> _readEntities() => [
  for (final row in _rows('$_dir/entities.tsv')) (row[0], row[1]),
];

List<List<String>> _rows(String path) => File(path)
    .readAsLinesSync()
    .where((line) => line.trim().isNotEmpty && !line.startsWith('#'))
    .map((line) => line.split('\t'))
    .toList();

Map<String, Map<String, String>> _readCache(File file) {
  final cache = <String, Map<String, String>>{};
  if (!file.existsSync()) return cache;
  for (final line in file.readAsLinesSync()) {
    if (line.trim().isEmpty) continue;
    final item = jsonDecode(line) as Map<String, dynamic>;
    cache[item['name'] as String] = (item['answers'] as Map)
        .cast<String, String>();
  }
  return cache;
}
