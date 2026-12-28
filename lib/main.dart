import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/localization/app_strings.dart';
import 'core/network/api_client.dart';
import 'core/network/api_scope.dart';
import 'core/network/session_store.dart';
import 'core/network/token_store.dart';
import 'core/router/app_router.dart';
import 'core/state/cart_count.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/cart_repository.dart';
import 'features/onboarding/onboarding_store.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sessionStore = PrefsSessionStore();
  await sessionStore.init();
  final tokenStore = SecureTokenStore();
  final hasToken = (await tokenStore.read())?.isNotEmpty == true;
  final OnboardingStore onboardingStore;
  if (hasToken) {
    final prefsOnboarding = PrefsOnboardingStore();
    await prefsOnboarding.init();
    onboardingStore = prefsOnboarding;
  } else {
    // Show onboarding on every launch until the user is logged in.
    onboardingStore = InMemoryOnboardingStore();
  }
  final api = ApiClient(
    tokenStore: tokenStore,
    sessionStore: sessionStore,
  );
  runApp(SufraApp(api: api, onboardingStore: onboardingStore));
}

class SufraApp extends StatefulWidget {
  const SufraApp({
    super.key,
    required this.api,
    this.onboardingStore,
    this.initialLocation,
  });

  final ApiClient api;
  final OnboardingStore? onboardingStore;
  final String? initialLocation;

  @override
  State<SufraApp> createState() => _SufraAppState();
}

class _SufraAppState extends State<SufraApp> {
  final ValueNotifier<Locale> _locale = ValueNotifier(const Locale('ar'));
  final ValueNotifier<int> _cartCount = ValueNotifier(0);
  late final OnboardingStore _onboardingStore;
  late final OnboardingGate _onboardingGate;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();

    _onboardingStore = widget.onboardingStore ?? InMemoryOnboardingStore();
    _onboardingGate = OnboardingGate(_onboardingStore.seen);
    _router = createAppRouter(
      onboardingStore: _onboardingStore,
      onboardingGate: _onboardingGate,
      initialLocation: widget.initialLocation,
    );
    _restoreCartCount();
  }

  Future<void> _restoreCartCount() async {
    try {
      final cart = await CartRepository(widget.api).fetchCart();
      if (mounted) _cartCount.value = cart.itemCount;
    } catch (_) {
      // Best-effort badge restore on launch; offline starts at 0.
    }
  }

  @override
  void dispose() {
    _locale.dispose();
    _cartCount.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ApiScope(
      api: widget.api,
      child: AppLocaleController(
        notifier: _locale,
        child: CartCountController(
          notifier: _cartCount,
          child: MaterialApp.router(
            title: 'سفرة / Sufra',
            theme: AppTheme.light,
            routerConfig: _router,
            builder: (context, child) => Directionality(
              textDirection: AppLocaleController.directionOf(context),
              child: child!,
            ),
          ),
        ),
      ),
    );
  }
}
