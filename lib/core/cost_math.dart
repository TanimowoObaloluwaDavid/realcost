import 'dart:math' as math;

/// The exchange rate that actually matters: money per hour of your life.
class Rate {
  const Rate({
    required this.hourly,
    required this.hoursPerDay,
    required this.hoursPerWeek,
    required this.monthlyIncome,
  });

  final double hourly;
  final double hoursPerDay;
  final double hoursPerWeek;
  final double monthlyIncome;

  /// Returns `null` when the inputs cannot describe a real working life.
  static Rate? from({
    required double monthlyIncome,
    required double hoursPerWeek,
  }) {
    if (!monthlyIncome.isFinite || monthlyIncome <= 0) return null;
    if (!hoursPerWeek.isFinite || hoursPerWeek <= 0) return null;
    final monthlyHours = hoursPerWeek * 52 / 12;
    final hourly = monthlyIncome / monthlyHours;
    return Rate(
      hourly: hourly,
      hoursPerDay: hoursPerWeek / 5,
      hoursPerWeek: hoursPerWeek,
      monthlyIncome: monthlyIncome,
    );
  }

  /// Hours of work a price represents.
  double hoursFor(double amount) {
    if (amount <= 0 || !amount.isFinite) return 0;
    return amount / hourly;
  }

  /// The same thing measured in 8-to-5 days.
  double daysFor(double amount) => hoursFor(amount) / hoursPerDay;

  /// Share of one month's take-home pay.
  double incomeShare(double amount) {
    if (amount <= 0 || monthlyIncome <= 0) return 0;
    return amount / monthlyIncome;
  }

  /// What you'd earn in [hours].
  double earningsFor(double hours) => hourly * hours;
}

/// Compound growth of a single lump sum, no extra contributions.
double futureValue(double principal, double annualPercent, int years) {
  if (principal <= 0 || years <= 0 || !annualPercent.isFinite) return 0;
  return principal * math.pow(1 + annualPercent / 100, years);
}

/// Monthly samples of [futureValue], for plotting.
List<double> growthSeries({
  required double principal,
  required double annualPercent,
  required int years,
  int maxPoints = 96,
}) {
  if (principal <= 0 || years <= 0) return <double>[0, 0];
  final months = years * 12;
  final step = math.max(1, (months / maxPoints).ceil());
  final growth = 1 + annualPercent / 100;
  final series = <double>[];
  for (var month = 0; month <= months; month += step) {
    series.add(principal * math.pow(growth, month / 12));
  }
  if (series.length < 2) series.add(principal);
  return series;
}
