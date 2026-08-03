/// Pure date helpers used across the nutrition feature.
///
/// Centralising date formatting avoids the "every file reimplements
/// substring(0,10)" anti-pattern that was in the previous codebase.
library;

/// Format a DateTime as the storage key yyyy-MM-dd.
String dateIso(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

/// Today's storage key.
String todayIso() => dateIso(DateTime.now());

/// Yesterday's storage key.
String yesterdayIso() =>
    dateIso(DateTime.now().subtract(const Duration(days: 1)));

/// Parse a yyyy-MM-dd string back to a DateTime (midnight local time).
/// Returns null if [iso] is null or malformed.
DateTime? parseDateIso(String? iso) {
  if (iso == null || iso.length < 10) return null;
  final y = int.tryParse(iso.substring(0, 4));
  final m = int.tryParse(iso.substring(5, 7));
  final d = int.tryParse(iso.substring(8, 10));
  if (y == null || m == null || d == null) return null;
  return DateTime(y, m, d);
}

/// Format as "Jul 31".
String formatShortDate(DateTime d) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[d.month - 1]} ${d.day}';
}

/// Format as "5:30 PM".
String formatTime(DateTime d) {
  final h = d.hour > 12 ? d.hour - 12 : (d.hour == 0 ? 12 : d.hour);
  final ampm = d.hour >= 12 ? 'PM' : 'AM';
  return '$h:${d.minute.toString().padLeft(2, '0')} $ampm';
}

/// Return the start of the week (Monday) for [d].
DateTime startOfWeek(DateTime d) {
  final daysFromMonday = (d.weekday - 1) % 7;
  return DateTime(d.year, d.month, d.day - daysFromMonday);
}

/// Return an iterable of [count] consecutive dates ending at [end] (inclusive),
/// oldest first.
Iterable<DateTime> lastNDays(DateTime end, int count) sync* {
  for (var i = count - 1; i >= 0; i--) {
    yield end.subtract(Duration(days: i));
  }
}
