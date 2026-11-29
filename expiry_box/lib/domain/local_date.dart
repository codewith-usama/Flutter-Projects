import 'package:intl/intl.dart';

/// A calendar date without a time zone or time-of-day.
final class LocalDate implements Comparable<LocalDate> {
  const LocalDate(this.year, this.month, this.day)
    : assert(month >= 1 && month <= 12),
      assert(day >= 1 && day <= 31);

  factory LocalDate.fromDateTime(DateTime value) =>
      LocalDate(value.year, value.month, value.day);

  factory LocalDate.parse(String value) {
    final parts = value.split('-');
    if (parts.length != 3) throw const FormatException('Invalid date');
    return LocalDate(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  final int year;
  final int month;
  final int day;

  DateTime get asLocalDateTime => DateTime(year, month, day);

  /// UTC is intentional: this counts calendar boundaries, not DST hours.
  DateTime get _comparisonValue => DateTime.utc(year, month, day);

  int daysFrom(LocalDate other) =>
      _comparisonValue.difference(other._comparisonValue).inDays;

  LocalDate subtractDays(int days) =>
      LocalDate.fromDateTime(_comparisonValue.subtract(Duration(days: days)));

  String format([String pattern = 'd MMM y']) =>
      DateFormat(pattern).format(asLocalDateTime);

  @override
  int compareTo(LocalDate other) =>
      _comparisonValue.compareTo(other._comparisonValue);

  @override
  bool operator ==(Object other) =>
      other is LocalDate &&
      year == other.year &&
      month == other.month &&
      day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() =>
      '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}
