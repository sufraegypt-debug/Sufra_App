import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sufra_app/core/network/api_client.dart';
import 'package:sufra_app/core/network/session_store.dart';
import 'package:sufra_app/core/widgets/app_shell.dart';
import 'package:sufra_app/features/onboarding/onboarding_store.dart';
import 'package:sufra_app/main.dart';

import 'helpers/fake_dio_adapter.dart';

Map<String, dynamic> _hawawshiDetail() => {
      'id': 'prod_1',
      'name': 'Hawawshi',
      'nameAr': 'حواوشي',
      'slug': 'hawawshi',
      'description': 'Egyptian Hawawshi box',
      'descriptionAr': 'بوكس حواوشي مصري أصيل باللحم المتبل والعيش البلدي الطازج.',
      'shortDescriptionAr': 'بوكس حواوشي مصري أصيل',
      'basePrice': 130,
      'discountedPrice': 110,
      'discountBadge': '15%',
      'prepTime': 20,
      'servingsDefault': 1,
      'isOutOfStock': false,
      'ingredients': [
        {
          'id': 'ing_1',
          'name': 'Minced Meat',
          'nameAr': 'لحم مفروم متبل',
          'quantity': 250,
          'defaultQuantity': 250,
          'minQuantity': 150,
          'maxQuantity': 500,
          'step': 50,
          'unitPricePiasters': 0,
          'unit': 'g',
          'unitLabelAr': 'جم',
          'isRequired': true,
          'shelfLifeDays': 3,
          'stockQuantity': 100,
          'isActive': true,
        },
      ],
      'recipe': {
        'stepsAr': [
          'سخن الفرن على ٢٠٠ درجة.',
          'افرد اللحم جوه العيش البلدي وحمّره ٢٠ دقيقة.',
        ],
      },
    };

void main() {
  testWidgets('Product detail renders API fields and adds to guest cart',
      (WidgetTester tester) async {
    final sessionStore = InMemorySessionStore();
    final dio = Dio();
    dio.httpClientAdapter = FakeDioAdapter((options) {
      if (options.path == '/cart') {
        return jsonResponse(options, {
          'success': true,
          'data': {'itemCount': 0, 'subtotal': 0, 'deliveryFee': 0, 'total': 0},
        });
      }
      if (options.path == '/products/hawawshi') {
        return jsonResponse(options, {
          'success': true,
          'data': _hawawshiDetail(),
        });
      }
      if (options.path == '/cart/items' && options.method == 'POST') {
        return jsonResponse(
          options,
          {
            'success': true,
            'data': {'itemCount': 2, 'subtotal': 220, 'deliveryFee': 0, 'total': 220},
          },
          headers: Headers.fromMap({
            'x-session-id': ['guest_sess_42'],
          }),
        );
      }
      return jsonResponse(options, {'success': false}, statusCode: 404);
    });

    final onboarding = InMemoryOnboardingStore();
    await onboarding.markSeen();
    await tester.pumpWidget(SufraApp(
      api: ApiClient(dio: dio, sessionStore: sessionStore),
      onboardingStore: onboarding,
      initialLocation: '/product/hawawshi',
    ));
    await tester.pumpAndSettle();

    expect(find.text('حواوشي'), findsOneWidget);
    expect(find.text('110'), findsOneWidget);
    expect(find.text('130'), findsOneWidget);
    expect(find.text('عدّلها على مزاجك'), findsOneWidget);
    expect(find.text('لحم مفروم متبل'), findsOneWidget);
    expect(find.text('خطوات الطبخ'), findsOneWidget);

    await tester.tap(find.text('+  ضيف للسلة'));
    await tester.pumpAndSettle();

    expect(sessionStore.readSync(), 'guest_sess_42');
    expect(
      find.descendant(of: find.byType(CartIconButton), matching: find.text('2')),
      findsOneWidget,
    );
    expect(find.textContaining('اتضاف للسلة!'), findsOneWidget);
  });

  testWidgets('Product detail renders 404 copy and back button',
      (WidgetTester tester) async {
    final dio = Dio();
    dio.httpClientAdapter = FakeDioAdapter((options) {
      if (options.path == '/cart') {
        return jsonResponse(options, {
          'success': true,
          'data': {'itemCount': 0, 'subtotal': 0, 'deliveryFee': 0, 'total': 0},
        });
      }
      return jsonResponse(
        options,
        {'success': false, 'error': 'NOT_FOUND', 'message': 'Not found'},
        statusCode: 404,
      );
    });

    final onboarding = InMemoryOnboardingStore();
    await onboarding.markSeen();
    await tester.pumpWidget(SufraApp(
      api: ApiClient(dio: dio),
      onboardingStore: onboarding,
      initialLocation: '/product/missing-slug',
    ));
    await tester.pumpAndSettle();

    expect(find.text('المنتج مش موجود.'), findsOneWidget);
    expect(find.text('رجوع للمنيو'), findsOneWidget);
  });
}
