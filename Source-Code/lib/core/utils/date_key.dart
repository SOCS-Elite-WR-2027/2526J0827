/// Pure date helpers used for daily Word of the Day rotation and streaks.
String formatDateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Returns the date key for the calendar day immediately before [date].
String previousDateKey(DateTime date) {
  final localMidnight = DateTime(date.year, date.month, date.day);
  final yesterday = localMidnight.subtract(const Duration(days: 1));
  return formatDateKey(yesterday);
}

/// Returns a stable whole-day ordinal used to pick the Word of the Day.
int dayOrdinal(DateTime date) {
  final utcDate = DateTime.utc(date.year, date.month, date.day);
  return utcDate.difference(DateTime.utc(2026, 1, 1)).inDays;
}
