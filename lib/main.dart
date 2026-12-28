import 'package:material_ui/material_ui.dart';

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
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      ),
      home: const Scaffold(body: SizedBox.expand()),
    );
  }
}
