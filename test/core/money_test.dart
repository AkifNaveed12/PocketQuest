import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/core/money.dart';

void main() {
  Matcher fails(AmountError e) =>
      throwsA(isA<AmountException>().having((x) => x.error, 'error', e));

  test('parses to exact minor units', () {
    expect(parseMinor('350.25'), 35025);
    expect(parseMinor(' 0.1 '), 10);
    expect(parseMinor('5.'), 500);
    expect(parseMinor('1,234,567.89'), 123456789);
    expect(parseMinor('12,34,567'), 123456700);
    expect(parseMinor('-20', signed: true), -2000);
    expect(parseMinor('0', signed: true), 0);
    expect(parseMinor('10000000000'), maxMinor);
  });

  test('T-02: 5,000 income less 350.25 expense is exact', () {
    final balance = parseMinor('5,000') - parseMinor('350.25');
    expect(formatMinor(balance, Currency.pkr), 'PKR 4,649.75');
  });

  test('T-03: rejects bad amounts', () {
    expect(() => parseMinor(''), fails(AmountError.empty));
    expect(() => parseMinor('0.00'), fails(AmountError.notPositive));
    expect(() => parseMinor('-5'), fails(AmountError.notPositive));
    expect(() => parseMinor('1.234'), fails(AmountError.tooManyDecimals));
    expect(() => parseMinor('10000000000.01'), fails(AmountError.tooLarge));
    expect(() => parseMinor('9' * 40), fails(AmountError.tooLarge));
    for (final bad in ['abc', '1e5', '1.2.3', '.', '--5', '1 000', '٣']) {
      expect(() => parseMinor(bad), fails(AmountError.invalid), reason: bad);
    }
  });

  test('a decimal comma is refused, never read as hundreds', () {
    expect(() => parseMinor('3,50'), fails(AmountError.invalid));
  });

  test('T-34: labels every currency and signs clearly', () {
    expect(formatMinor(845000, Currency.pkr), 'PKR 8,450.00');
    expect(formatMinor(-1205, Currency.usd), r'−US$12.05');
    expect(formatMinor(5, Currency.gbp, plus: true), '+£0.05');
    expect(formatMinor(0, Currency.eur, plus: true), '€0.00');
    for (final c in Currency.values) {
      expect(Currency.fromCode(c.code), c);
    }
  });

  test('edit text round-trips', () {
    for (final v in [1, 99, 100, 35025, -500, maxMinor]) {
      expect(parseMinor(editMinor(v), signed: true), v);
    }
  });
}
