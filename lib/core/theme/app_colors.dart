import 'package:material_ui/material_ui.dart';

/// Brand palette from §4.1. No green exists in Sufra's identity.
abstract final class AppColors {
  static const Color sufraRed = Color(0xFFEC1C24);
  static const Color sufraRedDark = Color(0xFFD0161D);
  static const Color sufraYellow = Color(0xFFFFEB3B);
  static const Color sufraYellowPressed = Color(0xFFF3DF32);
  static const Color sufraCream = Color(0xFFFEF9C3);
  static const Color ink = Color(0xFF111111);
  static const Color inkSoft = Color(0xFF333333);
  static const Color muted = Color(0xFF494949);
  static const Color mutedLight = Color(0xFF6B6B6B);
  static const Color line = Color(0xFFE8E8E8);
  static const Color surface = Color(0xFFFFFFFF);

  /// Idle page dot from the task 7 onboarding spec (§4).
  static const Color onboardingDotIdle = Color(0xFFD9D9D9);
}
