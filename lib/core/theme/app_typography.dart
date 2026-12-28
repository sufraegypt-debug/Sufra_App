import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Font families loaded from assets/fonts (§4.2).
abstract final class AppFonts {
  static const String arabic = 'Almarai';
  static const String latin = 'Poppins';
}

/// Typography rules from §4.2:
/// - Arabic: Almarai 400/700, line height ~1.8x, no letter spacing.
/// - Latin and numerals: Poppins 400..800, line height ~1.5x,
///   slight negative letter spacing on ExtraBold headings only.
abstract final class AppTypography {
  static TextStyle arabic(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.inkSoft,
  }) {
    return TextStyle(
      fontFamily: AppFonts.arabic,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.8,
      letterSpacing: 0,
    );
  }

  static TextStyle latin(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    bool heading = false,
  }) {
    return TextStyle(
      fontFamily: AppFonts.latin,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.5,
      letterSpacing: heading ? -0.3 : 0,
    );
  }

  static TextTheme get textTheme => TextTheme(
        displayLarge: arabic(34, weight: FontWeight.w700, color: AppColors.sufraRed),
        displayMedium: arabic(30, weight: FontWeight.w700, color: AppColors.sufraRed),
        headlineLarge: arabic(24, weight: FontWeight.w700, color: AppColors.inkSoft),
        headlineMedium: arabic(20, weight: FontWeight.w700),
        titleLarge: arabic(20, weight: FontWeight.w700),
        titleMedium: arabic(16, weight: FontWeight.w700),
        bodyLarge: arabic(16),
        bodyMedium: arabic(13, color: AppColors.muted),
        bodySmall: arabic(12, color: AppColors.mutedLight),
        labelLarge: arabic(14, weight: FontWeight.w700),
        labelMedium: arabic(12, weight: FontWeight.w700),
        labelSmall: arabic(11, color: AppColors.mutedLight),
      );
}
