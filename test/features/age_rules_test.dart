import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/core/database/tables.dart';
import 'package:pocketquest/features/age/age_rules.dart';

void main() {
  final now = DateTime(2026, 12, 28);
  AgeBand? band(int year, int month) =>
      ageBandFor(year: year, month: month, now: now);

  test('T-31: band edges use the younger age in the birth month', () {
    expect(band(2013, 12), AgeBand.under13);
    expect(band(2013, 11), AgeBand.from13to15);
    expect(band(2010, 12), AgeBand.from13to15);
    expect(band(2010, 11), AgeBand.from16to17);
    expect(band(2008, 12), AgeBand.from16to17);
    expect(band(2008, 11), AgeBand.adult);
    expect(band(2026, 12), AgeBand.under13);
  });

  test('T-31: rejects future and implausible months', () {
    expect(band(2027, 1), isNull);
    expect(band(1900, 1), isNull);
    expect(band(2000, 13), isNull);
  });

  test('T-31: asks again after 12 months', () {
    expect(needsAgeScreen(null, null, now), isTrue);
    expect(needsAgeScreen(AgeBand.adult, '2025-12-29', now), isFalse);
    expect(needsAgeScreen(AgeBand.adult, '2025-12-28', now), isTrue);
  });
}
