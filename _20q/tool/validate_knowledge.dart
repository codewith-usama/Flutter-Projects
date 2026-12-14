import 'package:_20q/tools/knowledge_validator.dart';

import 'src/bundle_loader.dart';

// ignore_for_file: avoid_print

void main(List<String> arguments) {
  final knowledge = loadBundle(arguments);
  final report = const KnowledgeValidator().validate(
    entities: knowledge.entities,
    properties: knowledge.properties,
  );
  print('Knowledge Base Validation');
  print('Entities: ${report.entityCount}');
  print('Properties: ${report.propertyCount}');
  print('Relationships: ${report.relationshipCount}');
  print('Errors: ${report.errors.length}');
  print('Warnings: ${report.warnings.length}');
  for (final error in report.errors) {
    print('ERROR: $error');
  }
  for (final warning in report.warnings) {
    print('WARNING: $warning');
  }
  if (!report.isValid) throw StateError('Knowledge base is invalid.');
}
