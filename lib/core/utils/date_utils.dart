import 'package:intl/intl.dart';

/// Shared date/time helpers used across the presentation and data layers.
///
/// All methods are pure functions — no side effects, no Flutter dependency.
abstract final class DateUtils {
  DateUtils._();

  static final _timeFormat = DateFormat('HH:mm');
  static final _shortDateFormat = DateFormat('d MMM');
  static final _fullDateFormat = DateFormat('d MMM yyyy');
  static final _isoFormat = DateFormat("yyyy-MM-dd'T'HH:mm:ss");

  // ── Relative label ────────────────────────────────────────────────────────

  /// Returns a human-readable relative label for [dt]:
  ///
  /// - Same minute  → "Just now"
  /// - Within 1 hour → "X minutes ago"
  /// - Same day      → "Today at HH:mm"
  /// - Yesterday     → "Yesterday at HH:mm"
  /// - Within 7 days → "Mon at HH:mm"
  /// - Same year     → "15 Jun at HH:mm"
  /// - Older         → "15 Jun 2023"
  static String relative(DateTime dt, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final diff = ref.difference(dt);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';

    final isToday = _isSameDay(dt, ref);
    final isYesterday = _isSameDay(dt, ref.subtract(const Duration(days: 1)));
    final isThisWeek = diff.inDays < 7;
    final isThisYear = dt.year == ref.year;

    final timeStr = _timeFormat.format(dt);

    if (isToday) return 'Today at $timeStr';
    if (isYesterday) return 'Yesterday at $timeStr';
    if (isThisWeek) return '${_weekdayName(dt.weekday)} at $timeStr';
    if (isThisYear) return '${_shortDateFormat.format(dt)} at $timeStr';
    return _fullDateFormat.format(dt);
  }

  // ── Group header label ────────────────────────────────────────────────────

  /// Returns a section-header string suitable for grouping inbox items
  /// by date bucket: "Today", "Yesterday", "This week", "This month", or
  /// "Month Year" for older items.
  static String groupHeader(DateTime dt, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final diff = ref.difference(dt);

    if (_isSameDay(dt, ref)) return 'Today';
    if (_isSameDay(dt, ref.subtract(const Duration(days: 1)))) {
      return 'Yesterday';
    }
    if (diff.inDays < 7) return 'This week';
    if (dt.year == ref.year && dt.month == ref.month) return 'This month';
    return DateFormat('MMMM yyyy').format(dt);
  }

  // ── Formatting helpers ────────────────────────────────────────────────────

  /// "HH:mm" — e.g. "14:30"
  static String timeOnly(DateTime dt) => _timeFormat.format(dt);

  /// "d MMM" — e.g. "15 Jun"
  static String shortDate(DateTime dt) => _shortDateFormat.format(dt);

  /// "d MMM yyyy" — e.g. "15 Jun 2024"
  static String fullDate(DateTime dt) => _fullDateFormat.format(dt);

  /// ISO 8601 without fractional seconds — e.g. "2024-06-15T14:30:05"
  static String toIso(DateTime dt) => _isoFormat.format(dt);

  // ── Duration formatting ───────────────────────────────────────────────────

  /// Formats a [Duration] as `HH:MM:SS` or `MM:SS` when under an hour.
  static String formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _weekdayName(int weekday) => const {
        1: 'Mon',
        2: 'Tue',
        3: 'Wed',
        4: 'Thu',
        5: 'Fri',
        6: 'Sat',
        7: 'Sun',
      }[weekday]!;
}
