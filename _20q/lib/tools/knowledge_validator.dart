import '../engine/models.dart';

class KnowledgeValidationReport {
  const KnowledgeValidationReport({
    required this.entityCount,
    required this.propertyCount,
    required this.relationshipCount,
    required this.errors,
    required this.warnings,
  });

  final int entityCount;
  final int propertyCount;
  final int relationshipCount;
  final List<String> errors;
  final List<String> warnings;
  bool get isValid => errors.isEmpty;
}

class KnowledgeValidator {
  const KnowledgeValidator();

  KnowledgeValidationReport validate({
    required List<KnowledgeEntity> entities,
    required List<KnowledgeProperty> properties,
  }) {
    final errors = <String>[];
    final warnings = <String>[];
    _duplicates(entities.map((item) => item.id), 'entity IDs', errors);
    _duplicates(
      entities.map((item) => item.name.toLowerCase()),
      'entity names',
      errors,
    );
    _duplicates(properties.map((item) => item.id), 'property IDs', errors);
    _duplicates(properties.map((item) => item.key), 'property keys', errors);

    final propertyIds = properties.map((item) => item.id).toSet();
    final usage = {for (final id in propertyIds) id: 0};
    for (final property in properties) {
      if (property.question.trim().isEmpty) {
        errors.add('Property ${property.key} has no question.');
      }
    }
    for (final entity in entities) {
      if (entity.properties.length < 10) {
        warnings.add('${entity.name} has fewer than 10 known properties.');
      }
      for (final entry in entity.properties.entries) {
        if (!propertyIds.contains(entry.key)) {
          errors.add(
            '${entity.name} references missing property ${entry.key}.',
          );
        } else {
          usage[entry.key] = usage[entry.key]! + 1;
        }
        if (!entry.value.isFinite || entry.value < 0 || entry.value > 1) {
          errors.add('${entity.name} has invalid probability ${entry.value}.');
        }
      }
    }
    for (final property in properties) {
      if (usage[property.id] == 0) {
        warnings.add('${property.key} is unused.');
      } else if (usage[property.id] == 1) {
        warnings.add('${property.key} is used by only one entity.');
      }
    }
    final profiles = <String, String>{};
    for (final entity in entities) {
      final entries = entity.properties.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key));
      final signature = entries
          .map((item) => '${item.key}:${item.value}')
          .join('|');
      final previous = profiles[signature];
      if (previous != null) {
        warnings.add('$previous and ${entity.name} have identical profiles.');
      } else {
        profiles[signature] = entity.name;
      }
    }
    return KnowledgeValidationReport(
      entityCount: entities.length,
      propertyCount: properties.length,
      relationshipCount: entities.fold(
        0,
        (sum, entity) => sum + entity.properties.length,
      ),
      errors: errors,
      warnings: warnings,
    );
  }

  void _duplicates<T>(Iterable<T> values, String label, List<String> errors) {
    final seen = <T>{};
    for (final value in values) {
      if (!seen.add(value)) errors.add('Duplicate $label: $value.');
    }
  }
}
