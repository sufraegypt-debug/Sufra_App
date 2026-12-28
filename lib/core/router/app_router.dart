import 'package:go_router/go_router.dart';

import '../../features/home/home_screen.dart';
import '../../features/placeholder/coming_soon_screen.dart';
import '../widgets/app_shell.dart';

/// Phase 1 routes (§9 task 3). Screens are replaced as their tasks land.
final GoRouter appRouter = GoRouter(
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
          builder: (context, state) => const ComingSoonScreen(),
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
      builder: (context, state) => const ComingSoonScreen(),
    ),
  ],
);
