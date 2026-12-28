import 'package:go_router/go_router.dart';

import '../../features/home/home_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/onboarding/onboarding_store.dart';
import '../../features/placeholder/coming_soon_screen.dart';
import '../../features/product/product_detail_screen.dart';
import '../widgets/app_shell.dart';

/// Builds the app router with the per-install onboarding gate (task 7 §2–3).
/// Deep links (anything other than `/`) bypass onboarding.
GoRouter createAppRouter({
  required OnboardingStore onboardingStore,
  required OnboardingGate onboardingGate,
  String? initialLocation,
}) =>
    GoRouter(
      initialLocation: initialLocation ?? (onboardingGate.seen ? '/' : '/onboarding'),
      redirect: (context, state) {
        if (state.matchedLocation == '/' && !onboardingGate.seen) {
          return '/onboarding';
        }
        return null;
      },
      routes: [
        ShellRoute(
          builder: (context, state, child) => AppShell(child: child),
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const HomeScreen(),
            ),
            GoRoute(
              path: '/product/:slug',
              builder: (context, state) => ProductDetailScreen(
                slug: state.pathParameters['slug'] ?? '',
              ),
            ),
            GoRoute(
              path: '/menu',
              builder: (context, state) => const ComingSoonScreen(),
            ),
            GoRoute(
              path: '/wallet',
              builder: (context, state) => const ComingSoonScreen(),
            ),
            GoRoute(
              path: '/account',
              builder: (context, state) => const ComingSoonScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => OnboardingScreen(
            store: onboardingStore,
            gate: onboardingGate,
          ),
        ),
      ],
    );
