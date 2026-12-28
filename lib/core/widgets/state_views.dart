import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Shared states using only verbatim copy from §5.
abstract final class StateViews {
  static const Widget loading = _LoadingView();

  static Widget error({required VoidCallback onRetry}) =>
      _ErrorView(onRetry: onRetry);

  static const Widget empty = _EmptyView();
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          AppStrings.of(context).loading,
          style: AppTypography.arabic(14, color: AppColors.mutedLight),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              strings.genericError,
              style: AppTypography.arabic(
                16,
                weight: FontWeight.w700,
                color: AppColors.inkSoft,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(strings.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        AppStrings.of(context).comingSoon,
        style: AppTypography.arabic(16, color: AppColors.mutedLight),
      ),
    );
  }
}
