import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/verdict.dart';
import '../store.dart';
import '../theme.dart';
import 'amount_field.dart';
import 'animated_value.dart';
import 'common.dart';

class CostPanel extends StatelessWidget {
  const CostPanel({super.key, required this.store, this.wide = true});

  final AppStore store;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final currency = store.currency;
    final rate = store.rate;
    final hours = store.hours;
    final hasPrice = store.price > 0 && rate != null;
    final verdict = verdictFor(hours);
    final tone = Palette.toneColor(verdict.tone);

    final presets = <String, double>{
      'an hour': 1,
      'a day': rate?.hoursPerDay ?? 8,
      'a week': rate?.hoursPerWeek ?? 40,
      'a month': (rate?.hoursPerWeek ?? 40) * 52 / 12,
    };

    return Panel(
      padding: EdgeInsets.all(wide ? 30 : 22),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[Color(0xFF15181F), Color(0xFF0A0C10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(
            index: '02',
            title: 'The price',
            trailing: store.price > 0
                ? GhostChip(
                    label: 'Clear',
                    icon: Icons.close_rounded,
                    onTap: () => store.setPrice(0),
                  )
                : null,
          ),
          const SizedBox(height: 18),

          // Name
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: const Color(0xFF090B0E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Palette.line),
            ),
            child: Row(
              children: <Widget>[
                const Icon(Icons.edit_outlined, size: 15, color: Palette.faint),
                const SizedBox(width: 9),
                Expanded(
                  child: NameField(
                    value: store.label,
                    onChanged: store.setLabel,
                    hint: 'What are you buying?',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Price
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Text(
                currency.symbol,
                style: TextStyle(
                  fontSize: wide ? 34 : 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                  color: Palette.muted,
                  height: 1,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AmountField(
                  value: store.price,
                  onChanged: store.setPrice,
                  hint: '0',
                  style: TextStyle(
                    fontSize: wide ? 48 : 40,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -2.2,
                    color: Palette.text,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Presets: "what you earn in ..." — a price people can feel.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: presets.entries.map((MapEntry<String, double> entry) {
              final amount = rate == null
                  ? 0.0
                  : rate.earningsFor(entry.value);
              return Tooltip(
                message: money(currency, amount),
                child: GhostChip(
                  label: entry.key,
                  icon: Icons.bolt_rounded,
                  onTap: rate == null
                      ? null
                      : () => store.setPrice((amount / 10).round() * 10),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 22),
          const Divider(height: 1),
          const SizedBox(height: 22),

          const Text('THIS COSTS YOU', style: AppText.label),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: AnimatedValue(
                    value: hours,
                    format: hoursText,
                    style: wide ? AppText.giant : AppText.giantMobile,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 10, bottom: 9),
                child: const Text(
                  'hours',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Palette.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            hasPrice
                ? '${durationText(hours)} at your desk — not ${money(currency, store.price)} out of thin air.'
                : 'Set a price to see the hours behind it.',
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Palette.muted,
            ),
          ),
          const SizedBox(height: 20),

          // Work-week bar
          _WorkWeekBar(share: store.weekShare, enabled: hasPrice),
          const SizedBox(height: 18),

          // Stats
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: StatCell(
                  label: 'Work days',
                  value: hasPrice ? '${store.workDays.toStringAsFixed(1)} d' : '—',
                ),
              ),
              Expanded(
                child: StatCell(
                  label: 'Of pay',
                  value: hasPrice ? percentText(store.incomeShare) : '—',
                ),
              ),
              Expanded(
                child: StatCell(
                  label: 'Per hour',
                  value: rate == null
                      ? '—'
                      : money(currency, rate.hourly),
                  accent: Palette.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Verdict
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: tone.withValues(alpha: 0.28)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  margin: const EdgeInsets.only(top: 5),
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        verdict.title,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.1,
                          color: tone,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        verdict.note,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: Palette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          PrimaryButton(
            label: hasPrice ? 'Save this verdict' : 'Enter a price first',
            icon: Icons.bookmark_add_outlined,
            enabled: hasPrice,
            onPressed: hasPrice
                ? () {
                    store.saveCurrent();
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: Palette.raised,
                          elevation: 0,
                          margin: const EdgeInsets.all(18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: Palette.line),
                          ),
                          content: Row(
                            children: <Widget>[
                              const Icon(
                                Icons.check_circle_outline,
                                size: 16,
                                color: Palette.lime,
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  'Saved. It is at the bottom of the page.',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Palette.text,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

class _WorkWeekBar extends StatelessWidget {
  const _WorkWeekBar({required this.share, required this.enabled});

  final double share;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final capped = share.clamp(0.0, 1.0).toDouble();
    final over = share > 1.0001;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              over ? 'MORE THAN ONE WORK WEEK' : 'OF ONE WORK WEEK',
              style: AppText.label,
            ),
            const Spacer(),
            Text(
              enabled ? percentText(share) : '—',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Palette.muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Container(
            height: 7,
            color: const Color(0xFF1A1F26),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: capped == 0 ? 0.001 : capped,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: over
                        ? <Color>[Palette.amber, Palette.coral]
                        : <Color>[Palette.lime, const Color(0xFF8BD42E)],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
