import 'dart:convert';
import 'dart:io';

import 'package:_20q/data/knowledge_bundle.dart';

// ignore_for_file: avoid_print

/// The generated knowledge base if it exists, else the curated seed.
/// Pass `--seed` to force the curated seed.
KnowledgeBundle loadBundle(List<String> args) {
  final file = File('assets/knowledge/knowledge.json');
  if (args.contains('--seed') || !file.existsSync()) {
    print('Knowledge: curated seed');
    return KnowledgeBundle.seed();
  }
  final bundle = KnowledgeBundle.fromJson(
    jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
  );
  print('Knowledge: ${file.path} (version ${bundle.version})');
  return bundle;
}
