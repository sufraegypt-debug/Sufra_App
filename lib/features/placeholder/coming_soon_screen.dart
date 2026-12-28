import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Placeholder for tabs and routes that belong to later phases (§10, D4).
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            strings.comingSoon,
            style: AppTypography.arabic(
              24,
              weight: FontWeight.w700,
              color: AppColors.sufraRed,
            ),
          ),
        ],
      ),
    );
  }
}
