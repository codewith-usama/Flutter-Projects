import '../engine/models.dart';
import 'seed_knowledge.dart';

/// A versioned, serialisable knowledge base: the properties the engine can
/// ask about and everything it knows about each entity.
///
/// The app ships one as `assets/knowledge/knowledge.json` (built by
/// `tool/generate_knowledge.dart`) and falls back to the hand-curated
/// [SeedKnowledge] when no asset is bundled.
class KnowledgeBundle {
  const KnowledgeBundle({
    required this.version,
    required this.properties,
    required this.entities,
    this.sources = const {},
  });

  /// The hand-curated knowledge in `seed_knowledge.dart`.
  factory KnowledgeBundle.seed() => KnowledgeBundle(
    version: 1,
    properties: SeedKnowledge.properties,
    entities: SeedKnowledge.entities,
  );

  factory KnowledgeBundle.fromJson(Map<String, dynamic> json) {
    final properties = [
      for (final item in json['properties'] as List)
        KnowledgeProperty(
          id: item['id'] as int,
          key: item['key'] as String,
          question: item['question'] as String,
        ),
    ];
    final idForKey = {for (final p in properties) p.key: p.id};
    final entities = <KnowledgeEntity>[];
    final sources = <int, String>{};
    for (final item in json['entities'] as List) {
      final probabilities = <int, double>{};
      final confidences = <int, double>{};
      (item['facts'] as Map<String, dynamic>).forEach((key, value) {
        final id = idForKey[key];
        if (id == null) return;
        final fact = value as List;
        probabilities[id] = (fact[0] as num).toDouble();
        confidences[id] = (fact[1] as num).toDouble();
      });
      final id = item['id'] as int;
      entities.add(
        KnowledgeEntity(
          id: id,
          name: item['name'] as String,
          category: item['category'] as String,
          popularity: (item['popularity'] as num).toDouble(),
          properties: probabilities,
          propertyConfidence: confidences,
        ),
      );
      sources[id] = item['source'] as String? ?? 'seed';
    }
    return KnowledgeBundle(
      version: json['version'] as int,
      properties: properties,
      entities: entities,
      sources: sources,
    );
  }

  final int version;
  final List<KnowledgeProperty> properties;
  final List<KnowledgeEntity> entities;

  /// Where each entity's facts came from, by entity id: seed or llm.
  final Map<int, String> sources;

  String sourceOf(int entityId) => sources[entityId] ?? 'seed';

  Map<String, dynamic> toJson() {
    final keyForId = {for (final p in properties) p.id: p.key};
    double round(double value) => (value * 100).roundToDouble() / 100;
    return {
      'version': version,
      'properties': [
        for (final p in properties)
          {'id': p.id, 'key': p.key, 'question': p.question},
      ],
      'entities': [
        for (final e in entities)
          {
            'id': e.id,
            'name': e.name,
            'category': e.category,
            'popularity': round(e.popularity),
            'source': sourceOf(e.id),
            'facts': {
              for (final entry in e.properties.entries)
                keyForId[entry.key]!: [
                  round(entry.value),
                  round(e.confidenceFor(entry.key)),
                ],
            },
          },
      ],
    };
  }
}
