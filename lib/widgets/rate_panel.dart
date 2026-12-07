import 'package:flutter/material.dart';

import '../core/format.dart';
import '../store.dart';
import '../theme.dart';
import 'amount_field.dart';
import 'animated_value.dart';
import 'common.dart';

class RatePanel extends StatelessWidget {
  const RatePanel({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final rate = store.rate;
    final currency = store.currency;
    final monthlyHours = (store.hoursPerWeek * 52 / 12).round();

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(index: '01', title: 'Your time'),
          const SizedBox(height: 16),
          const Text('What an hour of you is worth.', style: AppText.title),
          const SizedBox(height: 6),
          const Text(
            'Use take-home pay — not gross — and the hours you actually give up.',
            style: TextStyle(fontSize: 12.5, height: 1.5, color: Palette.muted),
          ),
          const SizedBox(height: 20),
          FieldShell(
            label: 'Take-home pay',
            child: AmountField(
              value: store.monthlyIncome,
              onChanged: store.setMonthlyIncome,
              prefix: currency.symbol,
              hint: '0',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.9,
                color: Palette.text,
              ),
            ),
          ),
          const SizedBox(height: 16),
          FieldShell(
            label: 'Hours per week',
            trailing: '${store.hoursPerWeek.round()} h',
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
            child: Column(
              children: <Widget>[
                Slider(
                  value: store.hoursPerWeek,
                  min: 5,
                  max: 100,
                  divisions: 95,
                  onChanged: store.setHoursPerWeek,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: <Widget>[
                      Text('5 h', style: _scaleStyle),
                      Spacer(),
                      Text('100 h', style: _scaleStyle),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Divider(height: 1),
          const SizedBox(height: 20),
          const Text('YOUR HOUR IS WORTH', style: AppText.label),
          const SizedBox(height: 6),
          if (rate == null)
            const Text(
              'Add a take-home pay above zero.',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Palette.coral,
              ),
            )
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: AnimatedValue(
                value: rate.hourly,
                format: (double value) => money(currency, value),
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.4,
                  color: Palette.lime,
                ),
              ),
            ),
          const SizedBox(height: 6),
          Text(
            rate == null
                ? 'An hourly rate appears once pay is set.'
                : 'After tax · $monthlyHours hours a month · ${durationText(store.hoursPerWeek)} a week',
            style: const TextStyle(
              fontSize: 11.5,
              height: 1.45,
              color: Palette.faint,
            ),
          ),
        ],
      ),
    );
  }
}

const TextStyle _scaleStyle = TextStyle(
  fontSize: 10.5,
  fontWeight: FontWeight.w500,
  color: Palette.faint,
);
