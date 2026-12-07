import 'package:flutter_test/flutter_test.dart';
import 'package:realcost/core/verdict.dart';

void main() {
  test('nothing costs nothing', () {
    expect(verdictFor(0).title, 'Nothing yet');
  });

  test('under an hour is pocket change', () {
    expect(verdictFor(0.9).tone, VerdictTone.easy);
    expect(verdictFor(0.9).title, 'Pocket change');
  });

  test('small costs stay easy', () {
    expect(verdictFor(3.9).title, 'Easy yes');
  });

  test('a couple of workdays deserves a pause', () {
    expect(verdictFor(4).title, 'Worth a second look');
    expect(verdictFor(15.9).tone, VerdictTone.consider);
  });

  test('a work week and beyond reads heavy', () {
    expect(verdictFor(16).tone, VerdictTone.heavy);
    expect(verdictFor(39.9).title, 'A full work week');
    expect(verdictFor(40).title, 'A month of work');
    expect(verdictFor(500).tone, VerdictTone.heavy);
  });

  test('every verdict carries a note', () {
    for (final hours in <double>[0, 0.5, 2, 8, 30, 80, 1000]) {
      expect(verdictFor(hours).note, isNotEmpty);
    }
  });
}
