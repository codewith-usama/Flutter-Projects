import 'package:_20q/data/seed_knowledge.dart';
import 'package:_20q/tools/knowledge_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('knowledge base has valid unique records and relationships', () {
    final entities = SeedKnowledge.entities;
    final properties = SeedKnowledge.properties;
    expect(entities.length, inInclusiveRange(100, 300));
    expect(properties.length, inInclusiveRange(100, 200));
    expect(entities.map((item) => item.id).toSet().length, entities.length);
    expect(
      entities.map((item) => item.name.toLowerCase()).toSet().length,
      entities.length,
    );
    expect(properties.map((item) => item.id).toSet().length, properties.length);
    expect(
      properties.map((item) => item.key).toSet().length,
      properties.length,
    );
    expect(properties.every((item) => item.question.trim().isNotEmpty), isTrue);
    for (final entity in entities) {
      expect(
        entity.properties.length,
        greaterThanOrEqualTo(10),
        reason: entity.name,
      );
      for (final entry in entity.properties.entries) {
        expect(entry.key, inInclusiveRange(1, properties.length));
        expect(entry.value, inInclusiveRange(0, 1));
      }
    }
  });

  test('validation tool reports no knowledge errors', () {
    final report = const KnowledgeValidator().validate(
      entities: SeedKnowledge.entities,
      properties: SeedKnowledge.properties,
    );
    expect(report.errors, isEmpty);
    expect(report.relationshipCount, greaterThan(1900));
  });
}
