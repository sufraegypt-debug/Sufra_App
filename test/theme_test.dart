import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sufra_app/core/theme/app_colors.dart';
import 'package:sufra_app/core/theme/app_radii.dart';
import 'package:sufra_app/core/theme/app_theme.dart';
import 'package:sufra_app/core/theme/app_typography.dart';

void main() {
  testWidgets('Theme renders RTL heading, card, red pill and yellow pill',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          ),
          home: Scaffold(
            body: ListView(
              children: [
                Text('المنيو', style: AppTypography.arabic(24,
                    weight: FontWeight.w700, color: AppColors.inkSoft)),
                Card(
                  shape: AppRadii.cardShape,
                  child: const SizedBox(height: 80),
                ),
                FilledButton(
                  onPressed: () {},
                  child: const Text('اشتري دلوقتي'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.sufraYellow,
                    foregroundColor: AppColors.ink,
                  ),
                  onPressed: () {},
                  child: const Text('ابدأ الطبخ'),
                ),
              ],
            ),
          ),
      ),
    );

    expect(Directionality.of(tester.element(find.byType(Scaffold))),
        TextDirection.rtl);
    expect(find.text('المنيو'), findsOneWidget);
    expect(find.byType(Card), findsOneWidget);
    expect(find.byType(FilledButton), findsNWidgets(2));

    expect(AppTheme.light.colorScheme.primary, AppColors.sufraRed);
    expect(AppTheme.light.filledButtonTheme.style?.backgroundColor?.resolve({}),
        AppColors.sufraRed);
    final yellowButton =
        tester.widget<FilledButton>(find.byType(FilledButton).last);
    expect(yellowButton.style?.backgroundColor?.resolve({}),
        AppColors.sufraYellow);
  });
}
