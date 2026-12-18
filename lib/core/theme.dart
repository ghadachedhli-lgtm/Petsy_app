import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Tokens taken from the Figma file (ink/*, brand/*, line/*, bg/*).
class AppColors {
  static const ink = Color(0xFF151515);
  static const inkSecondary = Color(0xFF6E6E78);
  static const inkInverse = Colors.white;
  static const surface = Colors.white;
  static const surfaceMuted = Color(0xFFF7F8FA);
  static const line = Color(0xFFE4E4EA);
  static const blue = Color(0xFF1473F5);
  static const blueDark = Color(0xFF0E54B5);
  static const skyLight = Color(0xFFDDF0FB);
  static const sky = Color(
    0xFF97D4F1,
  ); // onboarding & profile header background
  static const danger = Color(0xFFD64545);
  static const success = Color(0xFF2E9E6B);
  static const warning = Color(0xFFF59E0B);

  // Exact service brand colors matching Figma pins
  static const vetBlue = Color(0xFF1473F5);
  static const sittingOrange = Color(0xFFF5A524);
  static const groomingGreen = Color(0xFF2FBF71);
}

class AppRadii {
  static const card = 20.0;
  static const heroCard = 24.0;
  static const sheet = 28.0;
  static const pill = 24.0;
  static const input = 18.0;
}

class AppSpacing {
  static const pageHorizontal = 20.0;
  static const sectionGap = 24.0;
  static const cardGap = 12.0;
}

class AppShadows {
  static const soft = [
    BoxShadow(color: Color(0x0F000000), blurRadius: 20, offset: Offset(0, 6)),
  ];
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
    textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme)
        .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
  );
}
