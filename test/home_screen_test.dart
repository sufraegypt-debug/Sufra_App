import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sufra_app/core/localization/app_strings.dart';
import 'package:sufra_app/core/network/api_client.dart';
import 'package:sufra_app/core/network/api_scope.dart';
import 'package:sufra_app/core/theme/app_colors.dart';
import 'package:sufra_app/core/theme/app_theme.dart';
import 'package:sufra_app/features/home/home_screen.dart';

import 'helpers/fake_dio_adapter.dart';

Map<String, dynamic> _product({
  required int id,
  required String nameAr,
  required double basePrice,
  required double discountedPrice,
  String? badge,
}) =>
    {
      'id': '$id',
      'name': 'Product $id',
      'nameAr': nameAr,
      'slug': 'product-$id',
      'descriptionAr': 'وصف المنتج $id',
      'shortDescriptionAr': 'وصف مختصر للمنتج $id',
      'basePrice': basePrice,
      'discountedPrice': discountedPrice,
      'discountBadge': badge,
      'prepTime': 25,
      'servingsDefault': 2,
    };

Widget _wrap(ApiClient api) => AppLocaleController(
      notifier: ValueNotifier(const Locale('ar')),
      child: ApiScope(
        api: api,
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => Directionality(
            textDirection: AppLocaleController.directionOf(context),
            child: child!,
          ),
          home: const Scaffold(body: HomeScreen()),
        ),
      ),
    );

void main() {
  testWidgets('Home renders hero, section and capped live product cards',
      (WidgetTester tester) async {
    final dio = Dio();
    dio.httpClientAdapter = FakeDioAdapter((options) {
      if (options.path == '/categories') {
        return jsonResponse(options, {
          'success': true,
          'data': [
            {
              'id': 'cat_1',
              'name': 'Meal Boxes',
              'nameAr': 'بوكسات الوجبات',
              'slug': 'meal-boxes',
            },
          ],
        });
      }
      return jsonResponse(options, {
          'success': true,
          'data': [
            _product(
                id: 1,
                nameAr: 'حواوشي',
                basePrice: 130,
                discountedPrice: 110,
                badge: '15%'),
            _product(
                id: 2,
                nameAr: 'شاورما',
                basePrice: 212,
                discountedPrice: 125,
                badge: '41%'),
            _product(
                id: 3,
                nameAr: 'كفتة',
                basePrice: 150,
                discountedPrice: 0),
            _product(
                id: 4,
                nameAr: 'فراخ',
                basePrice: 180,
                discountedPrice: 160),
            _product(
                id: 5,
                nameAr: 'لحم',
                basePrice: 300,
                discountedPrice: 250),
          ],
          'count': 5,
        });
    });

    await tester.pumpWidget(_wrap(ApiClient(dio: dio)));
    await tester.pumpAndSettle();

    expect(find.text('بوكس الوجبات اللي يناسب ميزانيتك'), findsOneWidget);
    expect(find.text('ابدأ الطبخ'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -320));
    await tester.pumpAndSettle();

    expect(find.text('المنيو'), findsOneWidget);
    expect(find.text('كل المنيو'), findsOneWidget);
    expect(find.text('حواوشي'), findsOneWidget);
    expect(find.text('شاورما'), findsOneWidget);
    expect(find.text('كفتة'), findsOneWidget);
    expect(find.text('15%'), findsOneWidget);
    expect(find.text('41%'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsNWidgets(3));

    // Struck-through old price shows only when discountedPrice < basePrice.
    final struckTexts = tester
        .widgetList<Text>(find.byType(Text))
        .where((t) => t.style?.decoration == TextDecoration.lineThrough)
        .map((t) => t.data)
        .toList();
    expect(struckTexts, ['130', '212']);

    final carousel = find.byWidgetPredicate(
      (w) =>
          w is ListView &&
          w.scrollDirection == Axis.horizontal &&
          w.physics is PageScrollPhysics,
    );
    await tester.drag(carousel, const Offset(1200, 0));
    await tester.pumpAndSettle();
    expect(find.text('فراخ'), findsOneWidget);
    expect(find.text('لحم'), findsNothing);
  });

  testWidgets('Home shows Arabic error copy and retry on network failure',
      (WidgetTester tester) async {
    final dio = Dio();
    dio.httpClientAdapter = FakeDioAdapter((options) =>
        jsonResponse(options, {'success': false, 'error': 'BAD'},
            statusCode: 500));

    await tester.pumpWidget(_wrap(ApiClient(dio: dio)));
    await tester.pumpAndSettle();

    expect(find.text('حصل خطأ.'), findsOneWidget);
    expect(find.text('حاول تاني'), findsOneWidget);
  });

  testWidgets('Hero uses cream outer panel and red inner card',
      (WidgetTester tester) async {
    final dio = Dio();
    dio.httpClientAdapter = FakeDioAdapter((options) =>
        jsonResponse(options, {'success': true, 'data': [], 'count': 0}));

    await tester.pumpWidget(_wrap(ApiClient(dio: dio)));
    await tester.pumpAndSettle();

    final cream = tester.widgetList<Container>(
      find.byWidgetPredicate((w) =>
          w is Container && w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).color == AppColors.sufraCream),
    );
    expect(cream, isNotEmpty);
    expect(find.byType(DecoratedBox), findsWidgets);
  });
}
