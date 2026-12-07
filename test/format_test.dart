import 'package:flutter_test/flutter_test.dart';
import 'package:realcost/core/currency.dart';
import 'package:realcost/core/format.dart';

void main() {
  final naira = currencyByCode('NGN');
  final dollar = currencyByCode('USD');
  final shilling = currencyByCode('KES');

  group('groupDigits', () {
    test('groups thousands', () {
      expect(groupDigits(0), '0');
      expect(groupDigits(999), '999');
      expect(groupDigits(1000), '1,000');
      expect(groupDigits(1234567), '1,234,567');
    });

    test('keeps requested decimals', () {
      expect(groupDigits(1234.5, decimals: 2), '1,234.50');
      expect(groupDigits(-2500), '-2,500');
    });

    test('never prints NaN', () {
      expect(groupDigits(double.nan), '—');
    });
  });

  group('money', () {
    test('prepends the symbol without a gap when the currency has none', () {
      expect(money(naira, 45000), '₦45,000');
      expect(money(dollar, 4.5), r'$4.50');
    });

    test('respects currencies that space their symbol', () {
      expect(money(shilling, 1200), 'KSh 1,200');
    });

    test('drops cents when asked', () {
      expect(money(dollar, 4.4, allowCents: false), r'$4');
    });
  });

  group('compactMoney', () {
    test('shortens large amounts', () {
      expect(compactMoney(naira, 1200000), '₦1.2m');
      expect(compactMoney(naira, 2500000), '₦2.5m');
      expect(compactMoney(naira, 45000), '₦45k');
      expect(compactMoney(naira, 2500), '₦2,500');
    });
  });

  group('time text', () {
    test('formats hours', () {
      expect(hoursText(0), '0');
      expect(hoursText(0.75), '0.75');
      expect(hoursText(3.44), '3.4');
      expect(hoursText(42.6), '43');
    });

    test('formats durations', () {
      expect(durationText(0.5), '30m');
      expect(durationText(3.5), '3h 30m');
      expect(durationText(2), '2h');
      expect(durationText(0), '0m');
    });

    test('formats percentages', () {
      expect(percentText(0.072), '7.2%');
      expect(percentText(0.0004), '<0.1%');
      expect(percentText(1.2), '120%');
    });
  });

  group('parseAmount', () {
    test('reads messy user input', () {
      expect(parseAmount('45,000'), 45000);
      expect(parseAmount('45 000.50'), 45000.5);
      expect(parseAmount(r'$1,200'), 1200);
      expect(parseAmount(''), 0);
      expect(parseAmount('abc'), 0);
    });
  });
}
