import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/cost_math.dart';
import 'core/currency.dart';
import 'models.dart';

/// Everything the app knows, persisted locally. No account, no server.
class AppStore extends ChangeNotifier {
  AppStore._(this._prefs);

  static const String _stateKey = 'realcost.state.v1';
  static const String _historyKey = 'realcost.history.v1';
  static const int _historyLimit = 30;

  final SharedPreferences _prefs;

  String _currencyCode = 'NGN';
  double _monthlyIncome = 350000;
  double _hoursPerWeek = 40;
  double _price = 45000;
  String _label = 'New phone';
  List<Evaluation> _history = <Evaluation>[];

  // Opportunity-cost settings live in memory only; they are explorative.
  int _projectionYears = 10;
  double _annualReturn = 8;

  static Future<AppStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final store = AppStore._(prefs);
    store._restore();
    return store;
  }

  void _restore() {
    final raw = _prefs.getString(_stateKey);
    if (raw != null) {
      try {
        final map = jsonDecode(raw);
        if (map is Map) {
          final currency = map['currency'];
          if (currency is String && kCurrencies.any((c) => c.code == currency)) {
            _currencyCode = currency;
          }
          final income = map['income'];
          if (income is num && income > 0) _monthlyIncome = income.toDouble();
          final hours = map['hoursPerWeek'];
          if (hours is num && hours > 0 && hours <= 168) {
            _hoursPerWeek = hours.toDouble();
          }
          final price = map['price'];
          if (price is num && price >= 0) _price = price.toDouble();
          final label = map['label'];
          if (label is String && label.trim().isNotEmpty) _label = label;
        }
      } on FormatException {
        // Corrupt state is not worth crashing over; defaults are fine.
      }
    }

    final rawHistory = _prefs.getString(_historyKey);
    if (rawHistory != null) {
      try {
        final decoded = jsonDecode(rawHistory);
        if (decoded is List) {
          _history = decoded
              .map(Evaluation.fromJson)
              .whereType<Evaluation>()
              .toList(growable: false);
        }
      } on FormatException {
        _history = <Evaluation>[];
      }
    }
  }

  Currency get currency => currencyByCode(_currencyCode);
  String get currencyCode => _currencyCode;
  double get monthlyIncome => _monthlyIncome;
  double get hoursPerWeek => _hoursPerWeek;
  double get price => _price;
  String get label => _label;
  List<Evaluation> get history => List.unmodifiable(_history);
  int get projectionYears => _projectionYears;
  double get annualReturn => _annualReturn;

  Rate? get rate =>
      Rate.from(monthlyIncome: _monthlyIncome, hoursPerWeek: _hoursPerWeek);

  double get hours => rate?.hoursFor(_price) ?? 0;
  double get workDays => rate?.daysFor(_price) ?? 0;
  double get incomeShare => rate?.incomeShare(_price) ?? 0;
  double get weekShare {
    final r = rate;
    if (r == null || r.hoursPerWeek <= 0) return 0;
    return hours / r.hoursPerWeek;
  }

  double get projectedValue => futureValue(_price, _annualReturn, _projectionYears);
  double get projectedGain => projectedValue - _price;

  bool get hasHistory => _history.isNotEmpty;

  void setCurrency(String code) {
    if (code == _currencyCode) return;
    _currencyCode = kCurrencies.any((c) => c.code == code) ? code : 'NGN';
    _commit();
  }

  void setMonthlyIncome(double value) {
    if (value < 0 || !value.isFinite) return;
    _monthlyIncome = value;
    _commit();
  }

  void setHoursPerWeek(double value) {
    final clamped = value.clamp(5, 100).toDouble();
    if (clamped == _hoursPerWeek) return;
    _hoursPerWeek = clamped;
    _commit();
  }

  void setPrice(double value) {
    final next = value < 0 || !value.isFinite ? 0.0 : value;
    if (next == _price) return;
    _price = next;
    _commit();
  }

  void setLabel(String value) {
    if (value == _label) return;
    _label = value;
    _commit();
  }

  void setProjectionYears(int years) {
    if (years == _projectionYears) return;
    _projectionYears = years;
    notifyListeners();
  }

  void setAnnualReturn(double value) {
    final clamped = value.clamp(1, 20).toDouble();
    if (clamped == _annualReturn) return;
    _annualReturn = clamped;
    notifyListeners();
  }

  void saveCurrent() {
    if (_price <= 0 || hours <= 0) return;
    final entry = Evaluation(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      label: _label.trim().isEmpty ? 'Untitled' : _label.trim(),
      price: _price,
      currencyCode: _currencyCode,
      hours: hours,
      createdAt: DateTime.now(),
    );
    _history = <Evaluation>[entry, ..._history];
    if (_history.length > _historyLimit) {
      _history = _history.sublist(0, _historyLimit);
    }
    unawaited(_prefs.setString(_historyKey, jsonEncode(_history)));
    notifyListeners();
  }

  void removeEntry(String id) {
    final next = _history.where((entry) => entry.id != id).toList();
    if (next.length == _history.length) return;
    _history = next;
    unawaited(_prefs.setString(_historyKey, jsonEncode(_history)));
    notifyListeners();
  }

  void clearHistory() {
    if (_history.isEmpty) return;
    _history = <Evaluation>[];
    unawaited(_prefs.setString(_historyKey, jsonEncode(_history)));
    notifyListeners();
  }

  void resetEverything() {
    _currencyCode = 'NGN';
    _monthlyIncome = 350000;
    _hoursPerWeek = 40;
    _price = 45000;
    _label = 'New phone';
    _history = <Evaluation>[];
    _projectionYears = 10;
    _annualReturn = 8;
    unawaited(_prefs.remove(_stateKey));
    unawaited(_prefs.remove(_historyKey));
    notifyListeners();
  }

  void _commit() {
    final payload = jsonEncode(<String, Object?>{
      'currency': _currencyCode,
      'income': _monthlyIncome,
      'hoursPerWeek': _hoursPerWeek,
      'price': _price,
      'label': _label,
    });
    unawaited(_prefs.setString(_stateKey, payload));
    notifyListeners();
  }
}
