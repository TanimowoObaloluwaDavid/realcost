import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets/backdrop.dart';
import '../widgets/common.dart';
import '../widgets/cost_panel.dart';
import '../widgets/currency_menu.dart';
import '../widgets/history_panel.dart';
import '../widgets/opportunity_panel.dart';
import '../widgets/rate_panel.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          const Positioned.fill(child: Backdrop()),
          SafeArea(
            child: ListenableBuilder(
              listenable: store,
              builder: (BuildContext context, Widget? _) {
                return LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final wide = constraints.maxWidth >= 1020;
                    final horizontal = wide ? 30.0 : 18.0;
                    return SingleChildScrollView(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1180),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              horizontal,
                              16,
                              horizontal,
                              44,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                _Nav(store: store, wide: wide),
                                SizedBox(height: wide ? 54 : 34),
                                _Hero(wide: wide),
                                SizedBox(height: wide ? 40 : 28),
                                if (wide)
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      SizedBox(
                                        width: 366,
                                        child: RatePanel(store: store),
                                      ),
                                      const SizedBox(width: 18),
                                      Expanded(
                                        child: CostPanel(store: store, wide: true),
                                      ),
                                    ],
                                  )
                                else ...<Widget>[
                                  RatePanel(store: store),
                                  const SizedBox(height: 16),
                                  CostPanel(store: store, wide: false),
                                ],
                                const SizedBox(height: 18),
                                OpportunityPanel(store: store, wide: wide),
                                const SizedBox(height: 18),
                                HistoryPanel(store: store),
                                const SizedBox(height: 30),
                                _Footer(wide: wide),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Nav extends StatelessWidget {
  const _Nav({required this.store, required this.wide});

  final AppStore store;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Palette.lime,
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Text(
            'r',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              height: 1.1,
              color: Palette.bg,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Text('realcost', style: AppText.wordmark),
        const Spacer(),
        if (wide)
          TextButton(
            onPressed: () => _showHowItWorks(context),
            style: TextButton.styleFrom(
              foregroundColor: Palette.muted,
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: const Text(
              'How it works',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          )
        else
          IconButton(
            onPressed: () => _showHowItWorks(context),
            icon: const Icon(Icons.info_outline_rounded, size: 19),
            tooltip: 'How it works',
            color: Palette.muted,
          ),
        const SizedBox(width: 8),
        CurrencyMenu(
          selected: store.currencyCode,
          onSelected: store.setCurrency,
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final base = (wide ? AppText.hero : AppText.heroMobile);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Palette.line),
            color: const Color(0xFF0B0D10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Palette.lime,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              const Text(
                'PRICE ≠ COST',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                  color: Palette.muted,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: wide ? 22 : 16),
        Text.rich(
          TextSpan(
            children: <TextSpan>[
              TextSpan(text: 'Price is the number.\n', style: base),
              TextSpan(
                text: 'Cost is ',
                style: base,
              ),
              TextSpan(
                text: 'your time.',
                style: base.copyWith(color: Palette.lime),
              ),
            ],
          ),
        ),
        SizedBox(height: wide ? 18 : 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Text(
            'RealCost turns any price tag into hours of your working life — then shows what that money could have become if you simply kept it.',
            style: TextStyle(
              fontSize: wide ? 15.5 : 14,
              height: 1.6,
              color: Palette.muted,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const <Widget>[
            GhostChip(label: 'No accounts', icon: Icons.person_off_outlined),
            GhostChip(label: 'Stays on your device', icon: Icons.lock_outline),
            GhostChip(label: 'Open source', icon: Icons.code),
          ],
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    const muted = TextStyle(fontSize: 11.5, color: Palette.faint);
    final children = <Widget>[
      const Text('© 2026 RealCost', style: muted),
      const Text('·', style: muted),
      const Text('Built with Flutter by Tanimowo Obaloluwa David', style: muted),
    ];
    return Container(
      padding: const EdgeInsets.only(top: 18),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Palette.line)),
      ),
      child: wide
          ? Row(
              children: <Widget>[
                ...children.expand(
                  (Widget child) => <Widget>[child, const SizedBox(width: 8)],
                ),
                const Spacer(),
                const Text(
                  'Nothing here is financial advice. Just arithmetic.',
                  style: muted,
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ...children,
                const SizedBox(height: 6),
                const Text(
                  'Nothing here is financial advice. Just arithmetic.',
                  style: muted,
                ),
              ],
            ),
    );
  }
}

void _showHowItWorks(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: Palette.raised,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Palette.line),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('How RealCost thinks', style: AppText.title),
                const SizedBox(height: 16),
                const _Rule(
                  number: '01',
                  text:
                      'Your hourly rate is your monthly take-home divided by the hours you work in a month (hours a week × 52 ÷ 12).',
                ),
                const _Rule(
                  number: '02',
                  text:
                      'The cost of anything is its price divided by that rate. A ₦40,000 dinner on a ₦2,000 hour is twenty hours.',
                ),
                const _Rule(
                  number: '03',
                  text:
                      'The projection compounds the price at the return you choose. It is a lump sum, untouched, with no contributions.',
                ),
                _Rule(
                  number: '04',
                  text:
                      'Everything stays in this browser. No account, no server, no analytics — clearing site data clears the app.',
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: Palette.lime,
                    ),
                    child: const Text(
                      'Got it',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _Rule extends StatelessWidget {
  const _Rule({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            number,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: Palette.lime,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                height: 1.55,
                color: Palette.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
