import 'package:flutter_test/flutter_test.dart';
import 'package:realcost/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('starts from sensible defaults', () async {
    final store = await AppStore.load();
    expect(store.currencyCode, 'NGN');
    expect(store.monthlyIncome, 350000);
    expect(store.hoursPerWeek, 40);
    expect(store.price, 45000);
    expect(store.rate, isNotNull);
    expect(store.hours, greaterThan(0));
    expect(store.history, isEmpty);
  });

  test('keeps the last inputs after a reload', () async {
    final store = await AppStore.load();
    store.setMonthlyIncome(500000);
    store.setHoursPerWeek(32);
    store.setPrice(88000);
    store.setLabel('Desk chair');
    store.setCurrency('USD');
    await Future<void>.delayed(Duration.zero);

    final reloaded = await AppStore.load();
    expect(reloaded.monthlyIncome, 500000);
    expect(reloaded.hoursPerWeek, 32);
    expect(reloaded.price, 88000);
    expect(reloaded.label, 'Desk chair');
    expect(reloaded.currencyCode, 'USD');
  });

  test('clamps hours to a human range', () async {
    final store = await AppStore.load();
    store.setHoursPerWeek(500);
    expect(store.hoursPerWeek, 100);
    store.setHoursPerWeek(-4);
    expect(store.hoursPerWeek, 5);
  });

  test('saves, caps and clears history', () async {
    final store = await AppStore.load();
    store.setPrice(50000);
    store.saveCurrent();
    expect(store.history, hasLength(1));
    expect(store.history.first.label, 'New phone');
    expect(store.history.first.currencyCode, 'NGN');

    for (var i = 0; i < 40; i++) {
      store.setPrice(1000.0 + i);
      store.saveCurrent();
    }
    expect(store.history, hasLength(30));

    final id = store.history.first.id;
    store.removeEntry(id);
    expect(store.history.any((entry) => entry.id == id), isFalse);

    store.clearHistory();
    expect(store.history, isEmpty);
  });

  test('refuses to save a price of zero', () async {
    final store = await AppStore.load();
    store.setPrice(0);
    store.saveCurrent();
    expect(store.history, isEmpty);
  });

  test('projects growth from the current price', () async {
    final store = await AppStore.load();
    store.setPrice(100000);
    store.setProjectionYears(10);
    store.setAnnualReturn(8);
    expect(store.projectedValue, greaterThan(100000));
    expect(store.projectedGain, closeTo(store.projectedValue - 100000, 0.001));
  });
}
