import 'package:expiry_box/domain/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocalDate', () {
    test('counts calendar days across DST-length days', () {
      const before = LocalDate(2026, 3, 7);
      const after = LocalDate(2026, 3, 9);
      expect(after.daysFrom(before), 2);
    });

    test('handles leap years and year boundaries', () {
      expect(
        const LocalDate(2028, 3, 1).daysFrom(const LocalDate(2028, 2, 28)),
        2,
      );
      expect(
        const LocalDate(2027, 1, 1).daysFrom(const LocalDate(2026, 12, 31)),
        1,
      );
    });

    test('round trips stable date-only storage', () {
      const value = LocalDate(2026, 9, 19);
      expect(LocalDate.parse(value.toString()), value);
      expect(value.toString(), '2026-09-19');
    });
  });
}
