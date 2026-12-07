import 'currency.dart';

/// Inserts thousands separators into a fixed-decimal number.
String groupDigits(double value, {int decimals = 0}) {
  if (!value.isFinite) return '—';
  final negative = value < 0;
  final fixed = value.abs().toStringAsFixed(decimals);
  final parts = fixed.split('.');
  final digits = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  final head = buffer.toString();
  final tail = parts.length > 1 ? '.${parts[1]}' : '';
  return '${negative ? '-' : ''}$head$tail';
}

/// Small amounts keep their cents, big ones stay readable.
int smartDecimals(double value) {
  if (value == 0 || !value.isFinite) return 0;
  final isWhole = value == value.roundToDouble();
  if (!isWhole && value.abs() < 100) return 2;
  if (!isWhole && value.abs() < 1000) return 1;
  return 0;
}

/// `₦45,000` — the one formatter the whole app uses.
String money(Currency currency, double value, {bool allowCents = true}) {
  final decimals = allowCents ? smartDecimals(value) : 0;
  final gap = currency.spaceBeforeAmount ? ' ' : '';
  return '${currency.symbol}$gap${groupDigits(value, decimals: decimals)}';
}

/// Compact money for tight spaces: `₦1.2m`.
String compactMoney(Currency currency, double value) {
  final gap = currency.spaceBeforeAmount ? ' ' : '';
  final abs = value.abs();
  if (abs >= 1000000000) {
    return '${currency.symbol}$gap${_trim(value / 1000000000)}b';
  }
  if (abs >= 1000000) {
    return '${currency.symbol}$gap${_trim(value / 1000000)}m';
  }
  if (abs >= 10000) {
    return '${currency.symbol}$gap${_trim(value / 1000)}k';
  }
  return money(currency, value);
}

String _trim(double value) {
  final text = value.abs() < 10
      ? value.toStringAsFixed(1)
      : value.toStringAsFixed(0);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

/// Hours as a readable decimal: `0.8`, `3.4`, `42`.
String hoursText(double hours) {
  if (!hours.isFinite || hours <= 0) return '0';
  if (hours < 1) return hours.toStringAsFixed(2);
  if (hours < 10) return hours.toStringAsFixed(1);
  return hours.toStringAsFixed(0);
}

/// A human duration: `3h 20m`, `45m`, `2h`.
String durationText(double hours) {
  if (!hours.isFinite || hours <= 0) return '0m';
  final totalMinutes = (hours * 60).round();
  final h = totalMinutes ~/ 60;
  final m = totalMinutes % 60;
  if (h == 0) return '${m}m';
  if (m == 0) return '${h}h';
  return '${h}h ${m}m';
}

/// `7.2%`, `0.4%`, `112%`.
String percentText(double fraction) {
  if (!fraction.isFinite) return '—';
  final percent = fraction * 100;
  if (percent < 0.1 && percent > 0) return '<0.1%';
  if (percent < 10) return '${percent.toStringAsFixed(1)}%';
  return '${percent.toStringAsFixed(0)}%';
}

/// Parses user input like `45,000.50` or `45 000` into a number.
double parseAmount(String raw) {
  final cleaned = raw.replaceAll(RegExp(r'[^0-9.]'), '');
  if (cleaned.isEmpty) return 0;
  return double.tryParse(cleaned) ?? 0;
}
