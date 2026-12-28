import '../../core/network/api_client.dart';
import '../../core/network/api_config.dart';
import '../../core/network/api_exception.dart';
import '../models/category.dart';
import '../models/product.dart';

/// Catalogue reads from GET /products and GET /products/{idOrSlug} (§7.1, §7.2).
class CatalogRepository {
  CatalogRepository(this._api);

  final ApiClient _api;

  /// Home logic mirroring the web (§7.1): request `featured=true`,
  /// fall back to all products when empty, take the first 4.
  Future<List<Product>> fetchHomeProducts() async {
    final featured = await _fetchProducts(featured: 'true');
    final source =
        featured.isNotEmpty ? featured : await _fetchProducts();
    return source.take(4).toList(growable: false);
  }

  Future<Product> fetchProduct(String idOrSlug) async {
    final data = await _api.get<dynamic>(ApiEndpoints.product(idOrSlug));
    if (data is! Map<String, dynamic>) {
      throw const ApiParseException('Expected a product object.');
    }
    return Product.fromJson(data);
  }

  /// Union of GET /categories and categories present on [products] so
  /// products whose category is missing from /categories are never dropped.
  Future<List<CategoryItem>> fetchCategories(List<Product> products) async {
    final bySlug = <String, CategoryItem>{};
    try {
      final data = await _api.get<dynamic>(ApiEndpoints.categories);
      if (data is List) {
        for (final item in data.whereType<Map<String, dynamic>>()) {
          final cat = CategoryItem.fromJson(item);
          if (cat.slug.isNotEmpty) bySlug[cat.slug] = cat;
        }
      }
    } catch (_) {
      // Fall back to product-embedded categories if /categories fails.
    }

    for (final p in products) {
      final c = p.category;
      if (c == null || c.slug.isEmpty) continue;
      final existing = bySlug[c.slug];
      if (existing == null) {
        bySlug[c.slug] = CategoryItem(
          id: c.id,
          name: c.name,
          nameAr: c.nameAr,
          slug: c.slug,
          imageUrl: p.imageUrl,
        );
      } else if (existing.imageUrl == null && p.imageUrl != null) {
        bySlug[c.slug] = CategoryItem(
          id: existing.id,
          name: existing.name,
          nameAr: existing.nameAr,
          slug: existing.slug,
          imageUrl: p.imageUrl,
        );
      }
    }
    return bySlug.values.toList(growable: false);
  }

  Future<List<Product>> _fetchProducts({String? featured}) async {
    final data = await _api.get<dynamic>(
      ApiEndpoints.products,
      queryParameters: featured == null ? null : {'featured': featured},
    );
    if (data is! List) {
      throw const ApiParseException('Expected a product list.');
    }
    return data
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList(growable: false);
  }
}
