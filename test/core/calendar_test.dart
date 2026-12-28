import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/core/calendar.dart';

void main() {
  test('T-09: ISO weeks across year ends', () {
    expect(isoWeekKey(DateTime(2026, 12, 28)), '2026-W53');
    expect(isoWeekKey(DateTime(2027, 1, 3)), '2026-W53');
    expect(isoWeekKey(DateTime(2027, 1, 4)), '2027-W01');
    expect(isoWeekKey(DateTime(2024, 12, 30)), '2025-W01');
  });

  test('T-09: month, leap day and year bounds', () {
    final feb = Period.containing(PeriodKind.month, DateTime(2028, 2, 29));
    expect((feb.startKey, feb.endKey), ('2028-02-01', '2028-03-01'));
    final dec = Period.containing(PeriodKind.month, DateTime(2026, 12, 31));
    expect(dec.endKey, '2027-01-01');
    expect(dec.next.startKey, '2027-01-01');
    expect(dec.previous.startKey, '2026-11-01');
    expect(previousMonth('2027-01'), '2026-12');
  });

  test('a week is Monday to Monday', () {
    final w = Period.containing(PeriodKind.week, DateTime(2027, 1, 1, 23, 59));
    expect((w.startKey, w.endKey), ('2026-12-28', '2027-01-04'));
  });
}
