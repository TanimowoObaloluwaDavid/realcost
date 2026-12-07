/// A price the user chose to remember, frozen at the rate it was judged by.
class Evaluation {
  const Evaluation({
    required this.id,
    required this.label,
    required this.price,
    required this.currencyCode,
    required this.hours,
    required this.createdAt,
  });

  final String id;
  final String label;
  final double price;
  final String currencyCode;
  final double hours;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'label': label,
    'price': price,
    'currency': currencyCode,
    'hours': hours,
    'at': createdAt.toIso8601String(),
  };

  static Evaluation? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final label = raw['label'];
    final price = raw['price'];
    final currency = raw['currency'];
    final hours = raw['hours'];
    final at = raw['at'];
    if (id is! String || price is! num || hours is! num) return null;
    return Evaluation(
      id: id,
      label: label is String && label.trim().isNotEmpty ? label : 'Untitled',
      price: price.toDouble(),
      currencyCode: currency is String ? currency : 'NGN',
      hours: hours.toDouble(),
      createdAt:
          DateTime.tryParse(at is String ? at : '') ?? DateTime.now(),
    );
  }
}
