class SecretRedactor {
  const SecretRedactor._();

  static const mask = '••••••••';

  static final RegExp _sensitiveName = RegExp(
    r'(^authorization$|^proxy-authorization$|^cookie$|^set-cookie$|api[-_]?key|token|secret|password|passwd|session)',
    caseSensitive: false,
  );

  static bool isSensitiveName(String name) =>
      _sensitiveName.hasMatch(name.trim());

  static String redactSecretValue(String input) {
    final placeholder = RegExp(r'\{\{\s*[A-Za-z_][A-Za-z0-9_.-]*\s*\}\}');
    if (!placeholder.hasMatch(input)) return mask;
    final remainder = input.replaceAll(placeholder, '').trim().toLowerCase();
    if (remainder.isEmpty || remainder == 'bearer' || remainder == 'basic') {
      return input;
    }
    return mask;
  }

  static String redactUrl(String input) {
    final uri = Uri.tryParse(input);
    if (uri == null || !uri.hasQuery) return input;
    final redacted = <String, List<String>>{};
    for (final entry in uri.queryParametersAll.entries) {
      redacted[entry.key] = isSensitiveName(entry.key)
          ? [for (final _ in entry.value) mask]
          : entry.value;
    }
    return uri.replace(queryParameters: redacted).toString();
  }

  /// Best-effort masking for bodies. Structured header/environment values use
  /// explicit secret metadata and do not rely on these heuristics.
  static String redactText(String input) {
    var value = input;
    value = value.replaceAllMapped(
      RegExp(
        r'''(["']?(?:password|passwd|token|secret|api[-_]?key)["']?\s*[:=]\s*)["']?([^"'&,\s}]+)["']?''',
        caseSensitive: false,
      ),
      (match) => '${match.group(1)}$mask',
    );
    value = value.replaceAllMapped(
      RegExp(r'(bearer\s+)[A-Za-z0-9._~+/=-]+', caseSensitive: false),
      (match) => '${match.group(1)}$mask',
    );
    return value;
  }
}
