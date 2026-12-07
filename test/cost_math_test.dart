import 'package:flutter_test/flutter_test.dart';
import 'package:realcost/core/cost_math.dart';

void main() {
  group('Rate', () {
    test('derives an hourly rate from pay and hours', () {
      final rate = Rate.from(monthlyIncome: 350000, hoursPerWeek: 40);
      expect(rate, isNotNull);
      // 40 h/week * 52 / 12 = 173.33 hours a month.
      expect(rate!.hourly, closeTo(350000 / (40 * 52 / 12), 0.001));
      expect(rate.hoursPerDay, 8);
      expect(rate.hoursPerWeek, 40);
    });

    test('rejects a life with no pay or no hours', () {
      expect(Rate.from(monthlyIncome: 0, hoursPerWeek: 40), isNull);
      expect(Rate.from(monthlyIncome: -1, hoursPerWeek: 40), isNull);
      expect(Rate.from(monthlyIncome: 1000, hoursPerWeek: 0), isNull);
      expect(
        Rate.from(monthlyIncome: double.infinity, hoursPerWeek: 40),
        isNull,
      );
    });

    test('converts prices into hours, days and income share', () {
      final rate = Rate.from(monthlyIncome: 200000, hoursPerWeek: 40)!;
      final hours = rate.hoursFor(20000);
      expect(hours, closeTo(20000 / rate.hourly, 0.0001));
      expect(rate.daysFor(20000), closeTo(hours / 8, 0.0001));
      expect(rate.incomeShare(20000), closeTo(0.1, 0.0001));
    });

    test('never reports negative hours for free things', () {
      final rate = Rate.from(monthlyIncome: 200000, hoursPerWeek: 40)!;
      expect(rate.hoursFor(0), 0);
      expect(rate.hoursFor(-500), 0);
      expect(rate.incomeShare(0), 0);
    });

    test('earningsFor inverts hoursFor', () {
      final rate = Rate.from(monthlyIncome: 120000, hoursPerWeek: 30)!;
      expect(rate.hoursFor(rate.earningsFor(9)), closeTo(9, 0.0001));
    });
  });

  group('futureValue', () {
    test('compounds a lump sum annually', () {
      expect(futureValue(100000, 10, 10), closeTo(259374.2464, 0.01));
    });

    test('is the principal for zero years or zero rate', () {
      expect(futureValue(5000, 10, 0), 0);
      expect(futureValue(5000, 0, 10), closeTo(5000, 0.0001));
      expect(futureValue(0, 10, 10), 0);
    });
  });

  group('growthSeries', () {
    test('starts at the principal and ends at the future value', () {
      final series = growthSeries(
        principal: 45000,
        annualPercent: 8,
        years: 10,
      );
      expect(series.first, closeTo(45000, 0.001));
      expect(series.last, closeTo(futureValue(45000, 8, 10), 0.001));
      expect(series.length, greaterThan(10));
    });

    test('caps the number of plotted points', () {
      final series = growthSeries(
        principal: 1000,
        annualPercent: 6,
        years: 30,
        maxPoints: 24,
      );
      expect(series.length, lessThanOrEqualTo(26));
      expect(series.length, greaterThanOrEqualTo(2));
    });

    test('handles a zero principal without throwing', () {
      final series = growthSeries(
        principal: 0,
        annualPercent: 8,
        years: 10,
      );
      expect(series, isNotEmpty);
      expect(series.every((double value) => value == 0), isTrue);
    });
  });
}
