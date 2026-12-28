const _days = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String _two(int value) => value.toString().padLeft(2, '0');

/// 07:00
String formatTime(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

/// 07:00 - 19:00
String formatRange(DateTime start, DateTime end) =>
    '${formatTime(start)} - ${formatTime(end)}';

/// 23 Nov
String formatShortDate(DateTime d) =>
    '${_two(d.day)} ${_months[d.month - 1].substring(0, 3)}';

/// 23 Nov 2026
String formatDate(DateTime d) => '${formatShortDate(d)} ${d.year}';

/// Mon 23 Nov
String formatDay(DateTime d) =>
    '${_days[d.weekday - 1].substring(0, 3)} ${formatShortDate(d)}';

/// Monday, 23 November
String formatLongDay(DateTime d) =>
    '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';

/// 11 h 34 min, or 30 min
String formatDuration(Duration d) {
  final hours = d.inHours;
  final minutes = d.inMinutes.remainder(60);
  if (hours == 0) return '$minutes min';
  return '$hours h ${_two(minutes)} min';
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
