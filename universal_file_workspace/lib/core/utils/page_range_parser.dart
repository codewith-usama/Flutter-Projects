import '../errors/app_failure.dart';

final class PageRangeParser {
  const PageRangeParser();

  List<int> parse(String input, {required int pageCount}) {
    if (pageCount <= 0 || input.trim().isEmpty) {
      throw const AppFailure(
        FailureCode.invalidConfiguration,
        'Select at least one page.',
      );
    }
    final pages = <int>{};
    for (final rawPart in input.split(',')) {
      final part = rawPart.trim();
      if (part.isEmpty) _invalid();
      if (part.contains('-')) {
        final bounds = part.split('-');
        if (bounds.length != 2) _invalid();
        final start = int.tryParse(bounds[0].trim());
        final end = int.tryParse(bounds[1].trim());
        if (start == null || end == null || start > end) _invalid();
        _validatePage(start, pageCount);
        _validatePage(end, pageCount);
        for (var page = start; page <= end; page++) {
          pages.add(page);
        }
      } else {
        final page = int.tryParse(part);
        if (page == null) _invalid();
        _validatePage(page, pageCount);
        pages.add(page);
      }
    }
    if (pages.isEmpty) _invalid();
    return pages.toList()..sort();
  }

  Never _invalid() => throw const AppFailure(
    FailureCode.invalidConfiguration,
    'Use page numbers such as 1-3, 5, 8-10.',
  );

  void _validatePage(int page, int pageCount) {
    if (page <= 0 || page > pageCount) {
      throw AppFailure(
        FailureCode.invalidConfiguration,
        'Page $page is outside this document.',
      );
    }
  }
}
