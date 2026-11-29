import 'models.dart';

class VariableResolutionException implements Exception {
  const VariableResolutionException(this.message);

  final String message;

  @override
  String toString() => message;
}

class VariableResolver {
  const VariableResolver();

  static final RegExp _placeholder = RegExp(
    r'\{\{\s*([A-Za-z_][A-Za-z0-9_.-]*)\s*\}\}',
  );

  String resolve(String template, Map<String, String> variables) {
    return _resolve(template, variables, <String>[]);
  }

  String _resolve(
    String template,
    Map<String, String> variables,
    List<String> stack,
  ) {
    return template.replaceAllMapped(_placeholder, (match) {
      final name = match.group(1)!;
      if (!variables.containsKey(name)) {
        throw VariableResolutionException('Unresolved variable {{$name}}.');
      }
      if (stack.contains(name)) {
        final cycle = [...stack, name].join(' → ');
        throw VariableResolutionException('Variable cycle detected: $cycle.');
      }
      return _resolve(variables[name]!, variables, [...stack, name]);
    });
  }

  RequestDraft resolveDraft(
    RequestDraft draft,
    Map<String, String> variables,
  ) => draft.copyWith(
    url: resolve(draft.url, variables),
    query: [
      for (final item in draft.query)
        item.copyWith(
          key: resolve(item.key, variables),
          value: resolve(item.value, variables),
        ),
    ],
    headers: [
      for (final item in draft.headers)
        item.copyWith(
          key: resolve(item.key, variables),
          value: resolve(item.value, variables),
        ),
    ],
    body: resolve(draft.body, variables),
  );
}
