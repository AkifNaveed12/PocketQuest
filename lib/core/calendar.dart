/// Calendar rules. Days are stored as local "YYYY-MM-DD" text fixed when recorded, so travel or a
/// time zone change never moves an old entry. Arithmetic uses UTC to stay clear of daylight saving.
library;

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

String monthKey(DateTime d) => dayKey(d).substring(0, 7);

DateTime parseDay(String key) => DateTime.parse('${key}T00:00:00Z');

String previousMonth(String month) {
  final d = parseDay('$month-01');
  return monthKey(DateTime.utc(d.year, d.month - 1));
}

/// ISO 8601 week, e.g. "2026-W53".
String isoWeekKey(DateTime d) {
  final day = DateTime.utc(d.year, d.month, d.day);
  final thursday = day.add(Duration(days: 4 - day.weekday));
  final firstDay = DateTime.utc(thursday.year);
  final week = 1 + thursday.difference(firstDay).inDays ~/ 7;
  return '${thursday.year}-W${_two(week)}';
}

enum PeriodKind { week, month, year }

/// Day range with an inclusive [start] and exclusive [end].
class Period {
  const Period(this.kind, this.start, this.end);

  factory Period.containing(PeriodKind kind, DateTime d) {
    final day = DateTime.utc(d.year, d.month, d.day);
    final (start, end) = switch (kind) {
      PeriodKind.week => _week(day),
      PeriodKind.month => (
        DateTime.utc(d.year, d.month),
        DateTime.utc(d.year, d.month + 1),
      ),
      PeriodKind.year => (DateTime.utc(d.year), DateTime.utc(d.year + 1)),
    };
    return Period(kind, start, end);
  }

  static (DateTime, DateTime) _week(DateTime day) {
    final monday = day.subtract(Duration(days: day.weekday - 1));
    return (monday, monday.add(const Duration(days: 7)));
  }

  final PeriodKind kind;
  final DateTime start, end;

  String get startKey => dayKey(start);
  String get endKey => dayKey(end);

  Period get previous =>
      Period.containing(kind, start.subtract(const Duration(days: 1)));
  Period get next => Period.containing(kind, end);

  @override
  bool operator ==(Object other) =>
      other is Period && other.kind == kind && other.start == start;

  @override
  int get hashCode => Object.hash(kind, start);
}

String _two(int n) => n.toString().padLeft(2, '0');
