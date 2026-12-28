import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_radii.dart';
import 'app_typography.dart';

/// Single application theme (§4). RTL is applied by the app's Directionality.
abstract final class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: AppColors.sufraRed,
          onPrimary: AppColors.surface,
          secondary: AppColors.sufraYellow,
          onSecondary: AppColors.ink,
          surface: AppColors.surface,
          onSurface: AppColors.inkSoft,
          error: AppColors.sufraRed,
          onError: AppColors.surface,
          outline: AppColors.line,
        ),
        scaffoldBackgroundColor: AppColors.surface,
        textTheme: AppTypography.textTheme,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.ink,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.sufraRed,
          unselectedItemColor: AppColors.mutedLight,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.sufraRed,
            foregroundColor: AppColors.surface,
            disabledBackgroundColor: AppColors.line,
            disabledForegroundColor: AppColors.mutedLight,
            shape: AppRadii.pill,
            textStyle: AppTypography.arabic(
              16,
              weight: FontWeight.w700,
              color: AppColors.surface,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.sufraRed,
            side: const BorderSide(color: AppColors.sufraRed),
            shape: AppRadii.pill,
            textStyle: AppTypography.arabic(
              16,
              weight: FontWeight.w700,
              color: AppColors.sufraRed,
            ),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.line,
          thickness: 1,
          space: 0,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.inkSoft,
          contentTextStyle: AppTypography.arabic(
            13,
            color: AppColors.surface,
          ),
          behavior: SnackBarBehavior.floating,
          shape: AppRadii.chipShape,
        ),
      );
}
