final class OutputNamingService {
  const OutputNamingService();

  static final _unsafe = RegExp(r'[\\/:*?"<>|\x00-\x1f\x7f]');
  static final _spaces = RegExp(r'\s+');

  String sanitizeStem(String input) {
    final leaf = input.split('/').last.split('\\').last;
    final dot = leaf.lastIndexOf('.');
    final raw = dot > 0 ? leaf.substring(0, dot) : leaf;
    final safe = raw
        .replaceAll(_unsafe, '_')
        .replaceAll(_spaces, ' ')
        .trim()
        .replaceAll(RegExp(r'[. ]+$'), '');
    final fallback = safe.isEmpty ? 'file' : safe;
    return fallback.length > 80
        ? fallback.substring(0, 80).trimRight()
        : fallback;
  }

  String forOperation(
    String sourceName, {
    required String suffix,
    required String extension,
  }) {
    final rawSuffix = suffix
        .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_')
        .replaceAll(_spaces, '_')
        .replaceAll(RegExp(r'[. ]+$'), '')
        .trim();
    final cleanSuffix = rawSuffix.isEmpty
        ? 'output'
        : rawSuffix.substring(0, rawSuffix.length.clamp(0, 40));
    final rawExtension = extension.toLowerCase().replaceAll(
      RegExp('[^a-z0-9]'),
      '',
    );
    final cleanExtension = rawExtension.substring(
      0,
      rawExtension.length.clamp(0, 10),
    );
    return '${sanitizeStem(sourceName)}_$cleanSuffix.${cleanExtension.isEmpty ? 'bin' : cleanExtension}';
  }
}
