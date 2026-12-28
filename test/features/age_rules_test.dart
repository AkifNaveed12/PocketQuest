import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/core/database/tables.dart';
import 'package:pocketquest/features/age/age_rules.dart';

void main() {
  final now = DateTime(2026, 12, 28);
  AgeBand? band(int year, int month) =>
      ageBandFor(year: year, month: month, now: now);

  test('T-31: the birth month itself counts as the younger age', () {
    expect(band(2026, 12), AgeBand.under15);
    expect(band(2011, 12), AgeBand.under15);
    expect(band(2011, 11), AgeBand.from15);
    expect(band(1990, 1), AgeBand.from15);
  });

  test('T-31: rejects future and implausible months', () {
    expect(band(2027, 1), isNull);
    expect(band(1900, 1), isNull);
    expect(band(2000, 13), isNull);
  });

  test('T-31: only someone under 15 is asked again, after 12 months', () {
    expect(needsAgeScreen(null, null, now), isTrue);
    expect(needsAgeScreen(AgeBand.under15, '2025-12-29', now), isFalse);
    expect(needsAgeScreen(AgeBand.under15, '2025-12-28', now), isTrue);
    expect(needsAgeScreen(AgeBand.from15, '2020-01-01', now), isFalse);
  });
}
