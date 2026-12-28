import '../../core/network/money_parser.dart';
import 'ingredient.dart';
import 'recipe.dart';

/// Product category reference embedded in the product DTO (§4.1).
class ProductCategory {
  const ProductCategory({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.slug,
  });

  factory ProductCategory.fromJson(Map<String, dynamic> json) =>
      ProductCategory(
        id: (json['id'] ?? '').toString(),
        name: (json['name'] ?? '').toString(),
        nameAr: (json['nameAr'] ?? '').toString(),
        slug: (json['slug'] ?? '').toString(),
      );

  final String id;
  final String name;
  final String nameAr;
  final String slug;
}

/// Customization option (§4.1).
class CustomizationOption {
  const CustomizationOption({
    required this.id,
    required this.name,
    required this.priceModifier,
  });

  factory CustomizationOption.fromJson(Map<String, dynamic> json) =>
      CustomizationOption(
        id: (json['id'] ?? '').toString(),
        name: (json['name'] ?? '').toString(),
        priceModifier: MoneyParser.parseOrZero(json['priceModifier']),
      );

  final String id;
  final String name;
  final double priceModifier;
}

/// Customization group (§4.1).
class CustomizationGroup {
  const CustomizationGroup({
    required this.id,
    required this.name,
    required this.type,
    required this.isRequired,
    required this.options,
  });

  factory CustomizationGroup.fromJson(Map<String, dynamic> json) =>
      CustomizationGroup(
        id: (json['id'] ?? '').toString(),
        name: (json['name'] ?? '').toString(),
        type: (json['type'] ?? '').toString(),
        isRequired: json['isRequired'] == true,
        options: (json['options'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(CustomizationOption.fromJson)
            .toList(growable: false),
      );

  final String id;
  final String name;
  final String type;
  final bool isRequired;
  final List<CustomizationOption> options;
}

/// Product shape from GET /products (§7.1) and GET /products/{idOrSlug} (§7.2).
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.slug,
    required this.description,
    required this.descriptionAr,
    required this.shortDescriptionAr,
    required this.basePrice,
    required this.discountedPrice,
    required this.discountBadge,
    required this.imageUrl,
    required this.imageAltAr,
    required this.prepTime,
    required this.servingsDefault,
    required this.isOutOfStock,
    required this.category,
    required this.ingredients,
    required this.customizationGroups,
    this.images = const [],
    this.recipe,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: (json['id'] ?? '').toString(),
        name: (json['name'] ?? '').toString(),
        nameAr: (json['nameAr'] ?? '').toString(),
        slug: (json['slug'] ?? '').toString(),
        description: (json['description'] ?? '').toString(),
        descriptionAr: (json['descriptionAr'] ?? '').toString(),
        shortDescriptionAr: json['shortDescriptionAr'] as String?,
        basePrice: MoneyParser.parseOrZero(json['basePrice']),
        discountedPrice: MoneyParser.parseOrZero(json['discountedPrice']),
        discountBadge: json['discountBadge'] as String?,
        imageUrl: json['imageUrl'] as String?,
        imageAltAr: json['imageAltAr'] as String?,
        prepTime: MoneyParser.parseInt(json['prepTime']) ?? 0,
        servingsDefault: MoneyParser.parseInt(json['servingsDefault']) ?? 0,
        isOutOfStock: json['isOutOfStock'] == true,
        category: json['category'] is Map<String, dynamic>
            ? ProductCategory.fromJson(json['category'] as Map<String, dynamic>)
            : null,
        ingredients: (json['ingredients'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(Ingredient.fromJson)
            .toList(growable: false),
        customizationGroups: (json['customizationGroups'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(CustomizationGroup.fromJson)
            .toList(growable: false),
        images: (json['images'] as List? ?? const [])
            .map((e) => e.toString())
            .toList(growable: false),
        recipe: json['recipe'] is Map<String, dynamic>
            ? Recipe.fromJson(json['recipe'] as Map<String, dynamic>)
            : null,
      );

  final String id;
  final String name;
  final String nameAr;
  final String slug;
  final String description;
  final String descriptionAr;
  final String? shortDescriptionAr;
  final double basePrice;
  final double discountedPrice;
  final String? discountBadge;
  final String? imageUrl;
  final String? imageAltAr;
  final int prepTime;
  final int servingsDefault;
  final bool isOutOfStock;
  final ProductCategory? category;
  final List<Ingredient> ingredients;
  final List<CustomizationGroup> customizationGroups;
  final List<String> images;
  final Recipe? recipe;

  /// Gallery from detail endpoint, falling back to [imageUrl] (§7.2).
  List<String> galleryImages() {
    if (images.isNotEmpty) return images;
    if (imageUrl != null && imageUrl!.isNotEmpty) return [imageUrl!];
    return const [];
  }

  double get displayPrice =>
      discountedPrice > 0 ? discountedPrice : basePrice;

  bool get hasDiscount => discountedPrice > 0 && discountedPrice < basePrice;

  String displayName(bool isArabic) =>
      isArabic ? (nameAr.isNotEmpty ? nameAr : name) : (name.isNotEmpty ? name : nameAr);

  String displayDescription(bool isArabic) => isArabic
      ? (descriptionAr.isNotEmpty ? descriptionAr : description)
      : (description.isNotEmpty ? description : descriptionAr);

  String? displayShortDescription(bool isArabic) =>
      isArabic ? shortDescriptionAr : null;
}
