extension DateTimeExtensions on DateTime {
  int get yearMonth => year * 100 + month;

  String toYearMonthLabel() {
    return '$year年${month.toString().padLeft(2, '0')}月';
  }

  String toDateLabel() {
    return '$year年${month.toString().padLeft(2, '0')}月${day.toString().padLeft(2, '0')}日';
  }

  String toShortDateLabel() {
    return '${month.toString().padLeft(2, '0')}/${day.toString().padLeft(2, '0')}';
  }

  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  DateTime get startOfMonth => DateTime(year, month, 1);
  DateTime get endOfMonth => DateTime(year, month + 1, 0, 23, 59, 59);

  static DateTime fromYearMonth(int yearMonth) {
    return DateTime(yearMonth ~/ 100, yearMonth % 100);
  }
}

extension YearMonthExtension on int {
  DateTime get asDateTime => DateTime(this ~/ 100, this % 100);
  String get asLabel {
    final y = this ~/ 100;
    final m = this % 100;
    return '$y年${m.toString().padLeft(2, '0')}月';
  }

  int get prevMonth {
    final y = this ~/ 100;
    final m = this % 100;
    if (m == 1) return (y - 1) * 100 + 12;
    return y * 100 + (m - 1);
  }

  int get nextMonth {
    final y = this ~/ 100;
    final m = this % 100;
    if (m == 12) return (y + 1) * 100 + 1;
    return y * 100 + (m + 1);
  }
}
