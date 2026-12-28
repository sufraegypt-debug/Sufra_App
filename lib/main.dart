import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';

void main() {
  runApp(const SufraApp());
}

class SufraApp extends StatelessWidget {
  const SufraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'سفرة / Sufra',
      locale: const Locale('ar'),
      theme: AppTheme.light,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      ),
      home: const Scaffold(body: SizedBox.expand()),
    );
  }
}
