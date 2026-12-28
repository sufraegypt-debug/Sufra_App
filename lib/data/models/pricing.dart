import '../../core/network/money_parser.dart';

/// Per-ingredient pricing state returned by POST /pricing/calculate (§7.3).
class IngredientPricingLine {
  const IngredientPricingLine({
    required this.ingredientId,
    required this.clampedQuantity,
    required this.disabled,
    this.disabledReasonAr,
    this.effectiveMaxQuantity,
  });

  factory IngredientPricingLine.fromJson(Map<String, dynamic> json) =>
      IngredientPricingLine(
        ingredientId:
            (json['ingredientId'] ?? json['id'] ?? '').toString(),
        clampedQuantity: MoneyParser.parseOrZero(json['clampedQuantity']),
        disabled: json['disabled'] == true,
        disabledReasonAr: json['disabledReasonAr'] as String?,
        effectiveMaxQuantity:
            MoneyParser.parse(json['effectiveMaxQuantity']),
      );

  final String ingredientId;
  final double clampedQuantity;
  final bool disabled;
  final String? disabledReasonAr;
  final double? effectiveMaxQuantity;
}

/// Authoritative pricing response from POST /pricing/calculate (§7.3).
class PricingResult {
  const PricingResult({
    required this.finalUnitPiasters,
    required this.finalUnitEgpExact,
    required this.displayEgp,
    required this.ingredientLines,
  });

  factory PricingResult.fromJson(Map<String, dynamic> json) => PricingResult(
        finalUnitPiasters:
            MoneyParser.parseInt(json['finalUnitPiasters']) ?? 0,
        finalUnitEgpExact: MoneyParser.parseOrZero(json['finalUnitEgpExact']),
        displayEgp: MoneyParser.parseOrZero(json['displayEgp']),
        ingredientLines: (json['ingredientLines'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(IngredientPricingLine.fromJson)
            .toList(growable: false),
      );

  final int finalUnitPiasters;
  final double finalUnitEgpExact;
  final double displayEgp;
  final List<IngredientPricingLine> ingredientLines;
}
