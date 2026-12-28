import '../../core/calendar.dart';
import '../../core/database/tables.dart';

/// Turns a birth month into an age band, or null when the input is not a plausible past month.
/// During the birth month itself the day is unknown, so the younger age is assumed.
AgeBand? ageBandFor({
  required int year,
  required int month,
  required DateTime now,
}) {
  final months = (now.year - year) * 12 + now.month - month;
  if (month < 1 || month > 12 || months < 0 || months > 120 * 12) return null;
  final age = (months - 1) ~/ 12;
  if (age < 13) return AgeBand.under13;
  if (age < 16) return AgeBand.from13to15;
  if (age < 18) return AgeBand.from16to17;
  return AgeBand.adult;
}

/// Asked on first launch and again a year after the last answer.
bool needsAgeScreen(AgeBand? band, String? setOn, DateTime now) {
  if (band == null || setOn == null) return true;
  final set = parseDay(setOn);
  return !DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).isBefore(DateTime.utc(set.year + 1, set.month, set.day));
}
