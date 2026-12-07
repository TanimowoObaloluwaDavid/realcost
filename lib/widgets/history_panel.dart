import 'package:flutter/material.dart';

import '../core/currency.dart';
import '../core/format.dart';
import '../core/verdict.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import 'common.dart';

class HistoryPanel extends StatelessWidget {
  const HistoryPanel({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final entries = store.history;
    return Panel(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(
            index: '04',
            title: 'Saved verdicts',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  '${entries.length}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Palette.muted,
                  ),
                ),
                if (entries.isNotEmpty) ...<Widget>[
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: () => _confirmClear(context),
                    style: TextButton.styleFrom(
                      foregroundColor: Palette.faint,
                      minimumSize: const Size(0, 30),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Clear all',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (entries.isEmpty)
            const _EmptyHistory()
          else
            ...entries.map(
              (Evaluation entry) => _HistoryRow(
                entry: entry,
                onRemove: () => store.removeEntry(entry.id),
              ),
            ),
          if (entries.isNotEmpty) const SizedBox(height: 6),
        ],
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: Palette.raised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Palette.line),
        ),
        title: const Text('Clear every saved verdict?', style: AppText.title),
        content: const Text(
          'This only removes the list. Your rate and current price stay put.',
          style: AppText.body,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Keep them',
              style: TextStyle(color: Palette.muted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Clear',
              style: TextStyle(color: Palette.coral),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) store.clearHistory();
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.entry, required this.onRemove});

  final Evaluation entry;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final tone = Palette.toneColor(verdictFor(entry.hours).tone);
    final currency = currencyByCode(entry.currencyCode);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Palette.line)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  entry.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    color: Palette.text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${money(currency, entry.price, allowCents: false)} · ${relativeDay(entry.createdAt)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Palette.faint,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          RichText(
            text: TextSpan(
              children: <TextSpan>[
                TextSpan(
                  text: hoursText(entry.hours),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: Palette.text,
                  ),
                ),
                TextSpan(
                  text: ' h',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Palette.muted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: 'Remove',
            iconSize: 16,
            visualDensity: VisualDensity.compact,
            color: Palette.faint,
            splashRadius: 18,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 26),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Palette.line),
        color: const Color(0xFF090B0E),
      ),
      child: Column(
        children: <Widget>[
          const Icon(Icons.bookmark_border_rounded,
              size: 20, color: Palette.faint),
          const SizedBox(height: 10),
          const Text(
            'Nothing saved yet',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Palette.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Judge a price, then hit “Save this verdict” to keep it here.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              color: Palette.faint,
            ),
          ),
        ],
      ),
    );
  }
}

String relativeDay(DateTime when) {
  final now = DateTime.now();
  final days = DateTime(now.year, now.month, now.day)
      .difference(DateTime(when.year, when.month, when.day))
      .inDays;
  if (days <= 0) return 'today';
  if (days == 1) return 'yesterday';
  if (days < 30) return '$days days ago';
  return '${when.day}/${when.month}/${when.year % 100}';
}
