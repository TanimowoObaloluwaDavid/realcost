/// A tiny, dependency-free currency table.
///
/// RealCost is deliberately not a finance app: it needs a symbol, a code, and
/// sensible grouping. Anything more (exchange rates, locales) would be noise.
class Currency {
  const Currency({
    required this.code,
    required this.symbol,
    this.spaceBeforeAmount = false,
  });

  final String code;
  final String symbol;
  final bool spaceBeforeAmount;
}

const List<Currency> kCurrencies = <Currency>[
  Currency(code: 'NGN', symbol: '₦'),
  Currency(code: 'USD', symbol: r'$'),
  Currency(code: 'EUR', symbol: '€'),
  Currency(code: 'GBP', symbol: '£'),
  Currency(code: 'GHS', symbol: 'GH₵'),
  Currency(code: 'KES', symbol: 'KSh', spaceBeforeAmount: true),
  Currency(code: 'ZAR', symbol: 'R'),
  Currency(code: 'INR', symbol: '₹'),
  Currency(code: 'CAD', symbol: r'C$'),
];

Currency currencyByCode(String code) {
  for (final currency in kCurrencies) {
    if (currency.code == code) return currency;
  }
  return kCurrencies.first;
}
