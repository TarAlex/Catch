import 'package:flutter_test/flutter_test.dart';
import 'package:drop_to_knowledge/core/utils/date_utils.dart';

void main() {
  final now = DateTime(2024, 6, 15, 14, 30, 0); // Saturday

  // ── relative() ────────────────────────────────────────────────────────────

  group('DateUtils.relative', () {
    test('within 1 minute → "Just now"', () {
      final dt = now.subtract(const Duration(seconds: 30));
      expect(DateUtils.relative(dt, now: now), 'Just now');
    });

    test('1–59 minutes → "Xm ago"', () {
      final dt = now.subtract(const Duration(minutes: 25));
      expect(DateUtils.relative(dt, now: now), '25m ago');
    });

    test('same day, more than 1 hour ago → "Today at HH:mm"', () {
      final dt = now.subtract(const Duration(hours: 3));
      expect(DateUtils.relative(dt, now: now), 'Today at 11:30');
    });

    test('yesterday → "Yesterday at HH:mm"', () {
      final dt = DateTime(2024, 6, 14, 9, 0);
      expect(DateUtils.relative(dt, now: now), 'Yesterday at 09:00');
    });

    test('within 7 days → weekday name', () {
      final dt = DateTime(2024, 6, 12, 10, 0); // Wednesday
      expect(DateUtils.relative(dt, now: now), 'Wed at 10:00');
    });

    test('same year, older than 7 days → "d MMM at HH:mm"', () {
      final dt = DateTime(2024, 5, 1, 8, 0);
      expect(DateUtils.relative(dt, now: now), '1 May at 08:00');
    });

    test('previous year → "d MMM yyyy"', () {
      final dt = DateTime(2023, 12, 31, 23, 59);
      expect(DateUtils.relative(dt, now: now), '31 Dec 2023');
    });
  });

  // ── groupHeader() ─────────────────────────────────────────────────────────

  group('DateUtils.groupHeader', () {
    test('same day → "Today"', () {
      expect(DateUtils.groupHeader(now, now: now), 'Today');
    });

    test('yesterday → "Yesterday"', () {
      final yesterday = now.subtract(const Duration(days: 1));
      expect(DateUtils.groupHeader(yesterday, now: now), 'Yesterday');
    });

    test('2–6 days ago → "This week"', () {
      final dt = now.subtract(const Duration(days: 4));
      expect(DateUtils.groupHeader(dt, now: now), 'This week');
    });

    test('same month, >7 days ago → "This month"', () {
      final dt = DateTime(2024, 6, 1);
      expect(DateUtils.groupHeader(dt, now: now), 'This month');
    });

    test('previous month → "Month Year"', () {
      final dt = DateTime(2024, 5, 10);
      expect(DateUtils.groupHeader(dt, now: now), 'May 2024');
    });

    test('previous year → "Month Year"', () {
      final dt = DateTime(2023, 11, 20);
      expect(DateUtils.groupHeader(dt, now: now), 'November 2023');
    });
  });

  // ── formatters ────────────────────────────────────────────────────────────

  group('DateUtils formatters', () {
    test('timeOnly → "14:30"', () {
      expect(DateUtils.timeOnly(now), '14:30');
    });

    test('shortDate → "15 Jun"', () {
      expect(DateUtils.shortDate(now), '15 Jun');
    });

    test('fullDate → "15 Jun 2024"', () {
      expect(DateUtils.fullDate(now), '15 Jun 2024');
    });

    test('toIso → ISO 8601 without milliseconds', () {
      expect(DateUtils.toIso(now), '2024-06-15T14:30:00');
    });
  });

  // ── formatDuration() ──────────────────────────────────────────────────────

  group('DateUtils.formatDuration', () {
    test('under 1 minute → "00:45"', () {
      expect(
          DateUtils.formatDuration(const Duration(seconds: 45)), '00:45');
    });

    test('1 minute 30 seconds → "01:30"', () {
      expect(
          DateUtils.formatDuration(const Duration(seconds: 90)), '01:30');
    });

    test('1 hour → "1:00:00"', () {
      expect(
          DateUtils.formatDuration(const Duration(hours: 1)), '1:00:00');
    });

    test('1 hour 5 min 3 sec → "1:05:03"', () {
      expect(
        DateUtils.formatDuration(
            const Duration(hours: 1, minutes: 5, seconds: 3)),
        '1:05:03',
      );
    });

    test('zero duration → "00:00"', () {
      expect(DateUtils.formatDuration(Duration.zero), '00:00');
    });
  });
}
