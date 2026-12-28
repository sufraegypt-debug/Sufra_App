import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sufra_app/core/network/api_client.dart';
import 'package:sufra_app/features/onboarding/onboarding_store.dart';
import 'package:sufra_app/main.dart';

void main() {
  testWidgets('App boots to RTL shell with greeting, search and 4 nav tabs',
      (WidgetTester tester) async {
    final store = InMemoryOnboardingStore()..seen = true;
    await tester.pumpWidget(SufraApp(api: ApiClient(), onboardingStore: store));
    await tester.pumpAndSettle();

    expect(Directionality.of(tester.element(find.byType(Scaffold))),
        TextDirection.rtl);
    expect(find.byType(NavigationToolbar), findsNothing);
    expect(find.text('بتدور على إيه؟'), findsOneWidget);
    expect(find.byIcon(Icons.search_outlined), findsOneWidget);
    expect(find.byIcon(Icons.shopping_cart_outlined), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsNWidgets(2));
    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('المحفظة'), findsOneWidget);
    expect(find.text('حسابي'), findsOneWidget);
  });
}
