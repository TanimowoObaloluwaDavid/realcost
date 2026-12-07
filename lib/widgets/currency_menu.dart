import 'package:flutter/material.dart';

import '../core/currency.dart';
import '../theme.dart';

class CurrencyMenu extends StatelessWidget {
  const CurrencyMenu({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final currency = currencyByCode(selected);
    return PopupMenuButton<String>(
      tooltip: 'Currency',
      onSelected: onSelected,
      offset: const Offset(0, 44),
      color: Palette.raised,
      itemBuilder: (BuildContext context) => kCurrencies
          .map(
            (Currency item) => PopupMenuItem<String>(
              value: item.code,
              height: 40,
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 42,
                    child: Text(
                      item.symbol,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Palette.text,
                      ),
                    ),
                  ),
                  Text(
                    item.code,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: item.code == selected
                          ? Palette.lime
                          : Palette.muted,
                    ),
                  ),
                  const Spacer(),
                  if (item.code == selected)
                    const Icon(Icons.check, size: 14, color: Palette.lime),
                ],
              ),
            ),
          )
          .toList(),
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF0B0D10),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: Palette.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              currency.symbol,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: Palette.muted,
              ),
            ),
            const SizedBox(width: 7),
            Text(
              currency.code,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
                color: Palette.text,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down_rounded,
                size: 16, color: Palette.muted),
          ],
        ),
      ),
    );
  }
}
