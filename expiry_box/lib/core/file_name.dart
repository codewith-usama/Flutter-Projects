import 'package:path/path.dart' as path;

String sanitizeFileName(String value) {
  final base = path
      .basename(value)
      .replaceAll(RegExp(r'[^A-Za-z0-9._ -]'), '_');
  final compact = base.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (compact.isEmpty || compact == '.' || compact == '..') return 'attachment';
  return compact.length <= 100
      ? compact
      : compact.substring(compact.length - 100);
}
