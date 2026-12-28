import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sufra_app/core/network/api_client.dart';
import 'package:sufra_app/features/onboarding/onboarding_store.dart';
import 'package:sufra_app/main.dart';

void main() {
  testWidgets('App boots to RTL shell with top bar and home tab',
      (WidgetTester tester) async {
    final store = InMemoryOnboardingStore()..seen = true;
    await tester.pumpWidget(SufraApp(api: ApiClient(), onboardingStore: store));
    await tester.pumpAndSettle();

    expect(Directionality.of(tester.element(find.byType(Scaffold))),
        TextDirection.rtl);
    expect(find.byType(NavigationToolbar), findsOneWidget);
    expect(find.byIcon(Icons.search_outlined), findsOneWidget);
    expect(find.byIcon(Icons.shopping_cart_outlined), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    // D4: Menu, Wallet and Account tabs are hidden until their phase.
    // 'المنيو' appears as the home section heading, not as a nav tab.
    expect(find.text('المحفظة'), findsNothing);
    expect(find.text('حسابي'), findsNothing);
  });
}
