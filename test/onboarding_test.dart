import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sufra_app/core/network/api_client.dart';
import 'package:sufra_app/features/onboarding/onboarding_slides.dart';
import 'package:sufra_app/features/onboarding/onboarding_store.dart';
import 'package:sufra_app/main.dart';

void main() {
  testWidgets('Fresh install opens onboarding with all 4 Arabic slides and CTA',
      (WidgetTester tester) async {
    final store = InMemoryOnboardingStore();
    await tester.pumpWidget(SufraApp(api: ApiClient(), onboardingStore: store));
    await tester.pumpAndSettle();

    expect(Directionality.of(tester.element(find.byType(Scaffold))),
        TextDirection.rtl);
    // No top bar or bottom nav on onboarding.
    expect(find.byType(NavigationToolbar), findsNothing);
    expect(find.text('الرئيسية'), findsNothing);

    for (var i = 0; i < OnboardingCopy.slides.length; i++) {
      final slide = OnboardingCopy.slides[i];
      expect(find.text(slide.headline), findsOneWidget);
      expect(find.text(slide.body), findsOneWidget);
      expect(find.byType(SvgPicture), findsAtLeastNWidgets(1));

      if (i < OnboardingCopy.slides.length - 1) {
        expect(find.text(OnboardingCopy.skip), findsOneWidget);
        expect(find.text(OnboardingCopy.next), findsOneWidget);
        await tester.tap(find.text(OnboardingCopy.next));
        await tester.pumpAndSettle();
      } else {
        expect(find.text(OnboardingCopy.skip), findsNothing);
        expect(find.text(OnboardingCopy.start), findsOneWidget);
        expect(find.text(OnboardingCopy.haveAccount), findsOneWidget);
      }
    }

    await tester.tap(find.text(OnboardingCopy.start));
    await tester.pumpAndSettle();
    expect(store.seen, isTrue);
    expect(find.text('بوكس الوجبات اللي يناسب ميزانيتك'), findsOneWidget);
  });

  testWidgets('Skip exits onboarding and marks onboarding_seen_v1',
      (WidgetTester tester) async {
    final store = InMemoryOnboardingStore();
    await tester.pumpWidget(SufraApp(api: ApiClient(), onboardingStore: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text(OnboardingCopy.skip));
    await tester.pumpAndSettle();

    expect(store.seen, isTrue);
    expect(find.text('بوكس الوجبات اللي يناسب ميزانيتك'), findsOneWidget);
  });

  testWidgets('RTL PageView swipe advances and goes back',
      (WidgetTester tester) async {
    final store = InMemoryOnboardingStore();
    await tester.pumpWidget(SufraApp(api: ApiClient(), onboardingStore: store));
    await tester.pumpAndSettle();

    await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text(OnboardingCopy.slides[1].headline), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text(OnboardingCopy.slides[0].headline), findsOneWidget);
  });

  testWidgets('Second launch skips onboarding and opens home',
      (WidgetTester tester) async {
    final store = InMemoryOnboardingStore()..seen = true;
    await tester.pumpWidget(SufraApp(api: ApiClient(), onboardingStore: store));
    await tester.pumpAndSettle();

    expect(find.text(OnboardingCopy.slides[0].headline), findsNothing);
    expect(find.text('بوكس الوجبات اللي يناسب ميزانيتك'), findsOneWidget);
  });

  testWidgets('Deep link bypasses onboarding on fresh install',
      (WidgetTester tester) async {
    final store = InMemoryOnboardingStore();
    await tester.pumpWidget(SufraApp(
      api: ApiClient(),
      onboardingStore: store,
      initialLocation: '/product/hawawshi',
    ));
    await tester.pumpAndSettle();

    expect(find.text(OnboardingCopy.slides[0].headline), findsNothing);
    expect(store.seen, isFalse);
    expect(find.text('الرئيسية'), findsOneWidget);
  });

  testWidgets('Respects reduce-motion (no Transform.scale on entrance)',
      (WidgetTester tester) async {
    final store = InMemoryOnboardingStore();
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: SufraApp(api: ApiClient(), onboardingStore: store),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.descendant(
        of: find.byType(AnimatedSwitcher),
        matching: find.byType(SlideTransition),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(AnimatedSwitcher),
        matching: find.byType(TweenAnimationBuilder<double>),
      ),
      findsNothing,
    );
    expect(find.text(OnboardingCopy.slides[0].headline), findsOneWidget);
  });
}
