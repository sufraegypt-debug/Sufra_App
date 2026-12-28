import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sufra_app/core/network/api_client.dart';
import 'package:sufra_app/data/repositories/catalog_repository.dart';

import 'helpers/fake_dio_adapter.dart';

Map<String, dynamic> _product(int index) => {
      'id': 'p$index',
      'name': 'Product $index',
      'nameAr': 'منتج $index',
      'slug': 'product-$index',
      'basePrice': 130,
      'discountedPrice': 110,
      'discountBadge': '15%',
      'prepTime': 25,
      'servingsDefault': 2,
    };

void main() {
  group('CatalogRepository.fetchHomeProducts', () {
    test('uses featured=true and caps at 4', () async {
      final queries = <Map<String, dynamic>?>[];
      final dio = Dio();
      dio.httpClientAdapter = FakeDioAdapter((options) {
        queries.add(options.queryParameters);
        return jsonResponse(options, {
          'success': true,
          'data': List.generate(6, _product),
          'count': 6,
        });
      });
      final repo = CatalogRepository(ApiClient(dio: dio));

      final products = await repo.fetchHomeProducts();

      expect(products, hasLength(4));
      expect(products.first.nameAr, 'منتج 0');
      expect(queries, [
        {'featured': 'true'},
      ]);
    });

    test('falls back to all products when featured is empty', () async {
      final queries = <Map<String, dynamic>?>[];
      final dio = Dio();
      dio.httpClientAdapter = FakeDioAdapter((options) {
        queries.add(options.queryParameters);
        final isFeatured = options.queryParameters['featured'] == 'true';
        return jsonResponse(options, {
          'success': true,
          'data': isFeatured ? [] : List.generate(5, _product),
          'count': isFeatured ? 0 : 5,
        });
      });
      final repo = CatalogRepository(ApiClient(dio: dio));

      final products = await repo.fetchHomeProducts();

      expect(products, hasLength(4));
      expect(queries, [
        {'featured': 'true'},
        isEmpty,
      ]);
    });

    test('parses numeric and string money tolerantly', () async {
      final dio = Dio();
      dio.httpClientAdapter = FakeDioAdapter((options) => jsonResponse(options, {
            'success': true,
            'data': [
              {
                ..._product(1),
                'basePrice': '212',
                'discountedPrice': 125,
                'ingredients': [
                  {
                    'id': 'i1',
                    'name': 'Chicken',
                    'nameAr': 'فراخ',
                    'defaultQuantity': 1,
                    'minQuantity': 0.5,
                    'maxQuantity': 3,
                    'step': 0.5,
                    'unitPricePiasters': 500,
                    'unit': 'kg',
                    'isRequired': true,
                  }
                ],
              }
            ],
            'count': 1,
          }));
      final repo = CatalogRepository(ApiClient(dio: dio));

      final products = await repo.fetchHomeProducts();
      expect(products.single.basePrice, 212);
      expect(products.single.discountedPrice, 125);
      expect(products.single.hasDiscount, isTrue);
      expect(products.single.ingredients.single.nameAr, 'فراخ');
    });
  });
}
