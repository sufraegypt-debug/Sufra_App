import '../../core/network/money_parser.dart';

/// Cart summary returned by GET /cart and POST /cart/items (§7.4).
class Cart {
  const Cart({
    required this.itemCount,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
  });

  factory Cart.fromJson(Map<String, dynamic> json) => Cart(
        itemCount: MoneyParser.parseInt(json['itemCount']) ?? 0,
        subtotal: MoneyParser.parseOrZero(json['subtotal']),
        deliveryFee: MoneyParser.parseOrZero(json['deliveryFee']),
        total: MoneyParser.parseOrZero(json['total']),
      );

  final int itemCount;
  final double subtotal;
  final double deliveryFee;
  final double total;
}
