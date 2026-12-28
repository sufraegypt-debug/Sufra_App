import '../../core/network/money_parser.dart';

/// Ingredient shape from GET /products and GET /products/{idOrSlug} (§4.1).
class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.imageUrl,
    required this.quantity,
    required this.defaultQuantity,
    required this.minQuantity,
    required this.maxQuantity,
    required this.step,
    required this.unitPricePiasters,
    required this.unit,
    required this.unitLabelAr,
    required this.isRequired,
    required this.shelfLifeDays,
    required this.stockQuantity,
    required this.isActive,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
        id: (json['id'] ?? '').toString(),
        name: (json['name'] ?? '').toString(),
        nameAr: (json['nameAr'] ?? '').toString(),
        imageUrl: json['imageUrl'] as String?,
        quantity: MoneyParser.parseOrZero(json['quantity']),
        defaultQuantity: MoneyParser.parseOrZero(json['defaultQuantity']),
        minQuantity: MoneyParser.parseOrZero(json['minQuantity']),
        maxQuantity: MoneyParser.parseOrZero(json['maxQuantity']),
        step: MoneyParser.parseOrZero(json['step']),
        unitPricePiasters: MoneyParser.parseOrZero(json['unitPricePiasters']),
        unit: (json['unit'] ?? '').toString(),
        unitLabelAr: json['unitLabelAr'] as String?,
        isRequired: json['isRequired'] == true,
        shelfLifeDays: MoneyParser.parseInt(json['shelfLifeDays']) ?? 0,
        stockQuantity: MoneyParser.parseOrZero(json['stockQuantity']),
        isActive: json['isActive'] != false,
      );

  final String id;
  final String name;
  final String nameAr;
  final String? imageUrl;
  final double quantity;
  final double defaultQuantity;
  final double minQuantity;
  final double maxQuantity;
  final double step;
  final double unitPricePiasters;
  final String unit;
  final String? unitLabelAr;
  final bool isRequired;
  final int shelfLifeDays;
  final double stockQuantity;
  final bool isActive;

  String displayName(bool isArabic) => isArabic
      ? (nameAr.isNotEmpty ? nameAr : name)
      : (name.isNotEmpty ? name : nameAr);
}
