import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Tokens taken from the Figma file (ink/*, brand/*, line/*, bg/*).
class AppColors {
  static const ink = Color(0xFF151515);
  static const inkSecondary = Color(0xFF6E6E78);
  static const inkInverse = Colors.white;
  static const surface = Colors.white;
  static const line = Color(0xFFE4E4EA);
  static const blue = Color(0xFF1473F5);
  static const skyLight = Color(0xFFDDF0FB);
  static const sky = Color(0xFF9ED3F0); // onboarding hero background
  static const danger = Color(0xFFD64545);
  static const success = Color(0xFF2E9E6B);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.surface,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      primary: AppColors.ink,
      surface: AppColors.surface,
    ),
  );
  return base.copyWith(
    textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
  );
}
