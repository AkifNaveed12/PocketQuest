import 'package:intl/intl.dart';

/// Ledger currencies. All four use two decimal places (ISO 4217).
enum Currency {
  pkr('PKR', 'PKR '),
  usd('USD', r'US$'),
  gbp('GBP', '£'),
  eur('EUR', '€');

  const Currency(this.code, this.prefix);

  final String code;
  final String prefix;

  static Currency fromCode(String code) =>
      values.firstWhere((c) => c.code == code);
}

enum AmountError { empty, invalid, notPositive, tooManyDecimals, tooLarge }

class AmountException implements Exception {
  const AmountException(this.error);
  final AmountError error;

  @override
  String toString() => 'AmountException(${error.name})';
}

/// Largest single amount: 10 billion units. Millions of such rows still fit in 64 bits.
const maxMinor = 1000000000000;

final _plain = RegExp(r'^(\d+)(?:\.(\d*))?$');

// Western (1,234,567) or South Asian (12,34,567) grouping. "3,50" is refused, never read as 350.
final _grouped = RegExp(
  r'^\d{1,3}(,\d{3})+(\.\d*)?$|^\d{1,2}(,\d{2})*,\d{3}(\.\d*)?$',
);

/// Parses typed text to minor units without ever using floating point.
int parseMinor(String input, {bool signed = false}) {
  var text = input.trim();
  if (text.isEmpty) throw const AmountException(AmountError.empty);
  final negative = text.startsWith('-') || text.startsWith('−');
  if (negative) text = text.substring(1);
  if (_grouped.hasMatch(text)) text = text.replaceAll(',', '');

  final match = _plain.firstMatch(text);
  if (match == null) throw const AmountException(AmountError.invalid);
  final decimals = match[2] ?? '';
  if (decimals.length > 2) {
    throw const AmountException(AmountError.tooManyDecimals);
  }
  final units = int.tryParse(match[1]!);
  if (units == null || units > maxMinor ~/ 100) {
    throw const AmountException(AmountError.tooLarge);
  }
  final minor = units * 100 + int.parse(decimals.padRight(2, '0'));
  if (minor > maxMinor) throw const AmountException(AmountError.tooLarge);
  if (!signed && (negative || minor == 0)) {
    throw const AmountException(AmountError.notPositive);
  }
  return negative ? -minor : minor;
}

/// "PKR 8,450.00", "−US$12.05". Pass [plus] to show + on positive amounts.
String formatMinor(int minor, Currency currency, {bool plus = false}) {
  final abs = minor.abs();
  final units = NumberFormat.decimalPattern('en').format(abs ~/ 100);
  final cents = (abs % 100).toString().padLeft(2, '0');
  final sign = minor < 0 ? '−' : (plus && minor > 0 ? '+' : '');
  return '$sign${currency.prefix}$units.$cents';
}

/// Text for an edit field: "350.25", "-5.00".
String editMinor(int minor) {
  final abs = minor.abs();
  return '${minor < 0 ? '-' : ''}${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}';
}
