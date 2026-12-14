import '../../../engine/models.dart';
import 'local_llm.dart';

/// Fills in facts about a newly taught entity by asking the on-device model,
/// so it can be told apart from similar things in future games.
class EntityProfiler {
  const EntityProfiler(
    this.llm, {
    this.maxQuestions = 40,
    this.batchSize = 10,
    this.confidence = 0.6,
  });

  final LocalLlm llm;
  final int maxQuestions;
  final int batchSize;

  /// Confidence given to generated facts: below curated (1.0) and the
  /// generated knowledge base (0.8-0.9), so player answers outweigh them.
  final double confidence;

  /// Answer letter -> probability.
  static const scale = {'Y': 0.95, 'U': 0.8, 'S': 0.5, 'R': 0.2, 'N': 0.05};

  /// The questions worth asking about something in [category]: those that
  /// other entities of that category have confident facts for, most used
  /// first, skipping any already answered in [known].
  static List<KnowledgeProperty> questionsFor({
    required String category,
    required List<KnowledgeEntity> entities,
    required List<KnowledgeProperty> properties,
    required Set<int> known,
    required int limit,
  }) {
    final usage = <int, int>{};
    for (final entity in entities) {
      if (entity.category != category) continue;
      for (final id in entity.properties.keys) {
        if (entity.confidenceFor(id) >= 0.7) {
          usage.update(id, (n) => n + 1, ifAbsent: () => 1);
        }
      }
    }
    final candidates =
        properties
            .where((p) => !known.contains(p.id) && (usage[p.id] ?? 0) > 0)
            .toList()
          ..sort((a, b) => (usage[b.id]!).compareTo(usage[a.id]!));
    return candidates.take(limit).toList(growable: false);
  }

  static String prompt(String name, List<KnowledgeProperty> questions) {
    final buffer = StringBuffer()
      ..writeln('You are answering questions about "$name" for a game.')
      ..writeln(
        'For each line, reply with the key, a colon and one letter: '
        'Y = yes, U = usually, S = sometimes, R = rarely, N = no.',
      )
      ..writeln('Reply with only those lines.')
      ..writeln();
    for (final q in questions) {
      buffer.writeln('${q.key}: ${q.question}');
    }
    return buffer.toString();
  }

  /// Parses lines like `has_fur: Y` into probabilities by property id,
  /// ignoring anything malformed or not asked.
  static Map<int, double> parse(
    String reply,
    List<KnowledgeProperty> questions,
  ) {
    final idForKey = {for (final q in questions) q.key: q.id};
    final result = <int, double>{};
    final line = RegExp(r'([a-z_0-9]+)\s*[:=-]\s*\**\s*([YUSRN])\b');
    for (final match in line.allMatches(reply)) {
      final id = idForKey[match.group(1)];
      final probability = scale[match.group(2)];
      if (id != null && probability != null) result[id] = probability;
    }
    return result;
  }

  /// Asks the model about [name] and returns probabilities by property id.
  Future<Map<int, double>> profile({
    required String name,
    required String category,
    required List<KnowledgeEntity> entities,
    required List<KnowledgeProperty> properties,
    required Set<int> known,
  }) async {
    final questions = questionsFor(
      category: category,
      entities: entities,
      properties: properties,
      known: known,
      limit: maxQuestions,
    );
    final facts = <int, double>{};
    for (var i = 0; i < questions.length; i += batchSize) {
      final batch = questions.skip(i).take(batchSize).toList();
      facts.addAll(parse(await llm.generate(prompt(name, batch)), batch));
    }
    return facts;
  }
}
