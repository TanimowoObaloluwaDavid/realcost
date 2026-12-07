import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/cost_math.dart';
import '../core/format.dart';
import '../store.dart';
import '../theme.dart';
import 'animated_value.dart';
import 'common.dart';
import 'spark_chart.dart';

class OpportunityPanel extends StatelessWidget {
  const OpportunityPanel({super.key, required this.store, this.wide = false});

  final AppStore store;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final hasPrice = store.price > 0;

    if (!wide) {
      return Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SectionHeader(index: '03', title: 'If you kept it'),
            const SizedBox(height: 16),
            _Intro(store: store),
            const SizedBox(height: 20),
            _ValueBlock(store: store, hasPrice: hasPrice),
            const SizedBox(height: 16),
            _Chart(store: store),
            const SizedBox(height: 16),
            _Controls(store: store),
            const SizedBox(height: 6),
            _Caption(store: store, hasPrice: hasPrice),
          ],
        ),
      );
    }

    return Panel(
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 330,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionHeader(index: '03', title: 'If you kept it'),
                const SizedBox(height: 16),
                _Intro(store: store),
                const SizedBox(height: 22),
                _ValueBlock(store: store, hasPrice: hasPrice),
                const SizedBox(height: 18),
                _Controls(store: store),
              ],
            ),
          ),
          const SizedBox(width: 30),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('GROWTH PATH', style: AppText.label),
                const SizedBox(height: 10),
                _Chart(store: store, height: 150),
                const SizedBox(height: 14),
                _Caption(store: store, hasPrice: hasPrice),
                const SizedBox(height: 12),
                const Text(
                  'Not a reason to never spend. A reason to spend on purpose.',
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: Palette.faint,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text('The money you did not spend.', style: AppText.title),
        const SizedBox(height: 6),
        Text(
          'One lump sum, compounded at ${store.annualReturn.round()}% a year. Nothing added, nothing taken out.',
          style: const TextStyle(
            fontSize: 12.5,
            height: 1.5,
            color: Palette.muted,
          ),
        ),
      ],
    );
  }
}

class _ValueBlock extends StatelessWidget {
  const _ValueBlock({required this.store, required this.hasPrice});

  final AppStore store;
  final bool hasPrice;

  @override
  Widget build(BuildContext context) {
    final currency = store.currency;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'WORTH IN ${store.projectionYears} YEARS',
          style: AppText.label,
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: AnimatedValue(
            value: hasPrice ? store.projectedValue : 0,
            format: (double value) => hasPrice ? money(currency, value) : '—',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.4,
              color: Palette.text,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          hasPrice
              ? '+${money(currency, store.projectedGain)} of growth'
              : 'Set a price to see the alternative.',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Palette.lime,
          ),
        ),
      ],
    );
  }
}

class _Chart extends StatelessWidget {
  const _Chart({required this.store, this.height = 80});

  final AppStore store;
  final double height;

  @override
  Widget build(BuildContext context) {
    final series = growthSeries(
      principal: math.max(store.price, 1),
      annualPercent: store.annualReturn,
      years: store.projectionYears,
    );
    return SparkChart(data: series, color: Palette.violet, height: height);
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            for (final int years in <int>[10, 20, 30])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GhostChip(
                  label: '${years}y',
                  selected: store.projectionYears == years,
                  onTap: () => store.setProjectionYears(years),
                ),
              ),
            const Spacer(),
            Flexible(
              child: Text(
                '${store.annualReturn.round()}% a year',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Palette.muted,
                ),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: Palette.violet,
            thumbColor: Palette.violet,
            overlayColor: Palette.violet.withValues(alpha: 0.15),
          ),
          child: Slider(
            value: store.annualReturn,
            min: 1,
            max: 20,
            divisions: 19,
            onChanged: store.setAnnualReturn,
          ),
        ),
      ],
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.store, required this.hasPrice});

  final AppStore store;
  final bool hasPrice;

  @override
  Widget build(BuildContext context) {
    final currency = store.currency;
    return Text(
      hasPrice
          ? '${money(currency, store.price)} left alone at ${store.annualReturn.round()}% becomes ${money(currency, store.projectedValue)} in ${store.projectionYears} years.'
          : 'A lump sum like this, left alone, would grow into the number above.',
      style: const TextStyle(
        fontSize: 11.5,
        height: 1.5,
        color: Palette.faint,
      ),
    );
  }
}
