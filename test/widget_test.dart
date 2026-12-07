import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realcost/app.dart';
import 'package:realcost/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('renders the headline and a result for the default price', (
    WidgetTester tester,
  ) async {
    final store = await AppStore.load();
    await tester.pumpWidget(RealCostApp(store: store));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Price is the number.', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('THIS COSTS YOU'), findsOneWidget);
    expect(find.textContaining('YOUR HOUR IS WORTH'), findsOneWidget);
    expect(find.text('Save this verdict'), findsOneWidget);
  });

  testWidgets('saving a verdict adds it to the list', (
    WidgetTester tester,
  ) async {
    final store = await AppStore.load();
    await tester.pumpWidget(RealCostApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Nothing saved yet'), findsOneWidget);

    final saveButton = find.text('Save this verdict');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Nothing saved yet'), findsNothing);
    expect(find.textContaining('New phone'), findsWidgets);
    expect(store.history, hasLength(1));
  });

  testWidgets('editing the price updates the hours shown', (
    WidgetTester tester,
  ) async {
    final store = await AppStore.load();
    await tester.pumpWidget(RealCostApp(store: store));
    await tester.pumpAndSettle();

    final before = store.hours;
    final field = find.byType(TextField).last;
    await tester.enterText(field, '900000');
    await tester.pumpAndSettle();

    expect(store.price, 900000);
    expect(store.hours, greaterThan(before));
  });

  testWidgets('changing currency updates the inputs', (
    WidgetTester tester,
  ) async {
    final store = await AppStore.load();
    await tester.pumpWidget(RealCostApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('NGN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('USD').last);
    await tester.pumpAndSettle();

    expect(store.currencyCode, 'USD');
    expect(find.text('USD'), findsOneWidget);
  });

  testWidgets('narrow layouts still render without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = await AppStore.load();
    await tester.pumpWidget(RealCostApp(store: store));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('THIS COSTS YOU'), findsOneWidget);
  });
}
