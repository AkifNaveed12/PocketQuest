import '../../core/calendar.dart';
import '../../core/database/tables.dart';

/// PocketQuest is for people aged 15 and over.
const minimumAge = 15;

/// Turns a birth month into an age band, or null when the input is not a plausible past month.
/// During the birth month itself the day is unknown, so the younger age is assumed.
AgeBand? ageBandFor({
  required int year,
  required int month,
  required DateTime now,
}) {
  final months = (now.year - year) * 12 + now.month - month;
  if (month < 1 || month > 12 || months < 0 || months > 120 * 12) return null;
  return (months - 1) ~/ 12 < minimumAge ? AgeBand.under15 : AgeBand.from15;
}

/// Asked on first launch. Someone under 15 is asked again a year later; no one else needs to be.
bool needsAgeScreen(AgeBand? band, String? setOn, DateTime now) {
  if (band == null || setOn == null) return true;
  if (band == AgeBand.from15) return false;
  final set = parseDay(setOn);
  return !DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).isBefore(DateTime.utc(set.year + 1, set.month, set.day));
}
