import 'package:material_ui/material_ui.dart';

import 'core/localization/app_strings.dart';
import 'core/router/app_router.dart';
import 'core/state/cart_count.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const SufraApp());
}

class SufraApp extends StatefulWidget {
  const SufraApp({super.key});

  @override
  State<SufraApp> createState() => _SufraAppState();
}

class _SufraAppState extends State<SufraApp> {
  final ValueNotifier<Locale> _locale = ValueNotifier(const Locale('ar'));
  final ValueNotifier<int> _cartCount = ValueNotifier(0);

  @override
  void dispose() {
    _locale.dispose();
    _cartCount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppLocaleController(
      notifier: _locale,
      child: CartCountController(
        notifier: _cartCount,
        child: MaterialApp.router(
          title: 'سفرة / Sufra',
          theme: AppTheme.light,
          routerConfig: appRouter,
          builder: (context, child) => Directionality(
            textDirection: AppLocaleController.directionOf(context),
            child: child!,
          ),
        ),
      ),
    );
  }
}
