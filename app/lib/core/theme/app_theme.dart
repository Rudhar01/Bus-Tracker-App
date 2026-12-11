import 'package:flutter/material.dart';

/// Clean Scandi-transit palette inspired by the reference UI:
/// - Soft mist canvas (#EDF3F5), pure white elevated cards (#FFFFFF)
/// - Deep charcoal-teal ink (#0F1E24), transit gold highlight (#F7C625)
/// - Soft mint live badges (#D1FAE5 / #047857)
class AppColors {
  // Primary Ink & Brand Accents
  static const Color primaryLight = Color(0xFF0F1E24); // Deep Charcoal-Teal
  static const Color primaryDark = Color(0xFFF7C625); // Transit Gold on dark
  static const Color secondaryLight = Color(0xFF059669); // Mint-Emerald
  static const Color secondaryDark = Color(0xFF34D399);
  static const Color busAmber = Color(0xFFF7C625); // Signature Transit Gold
  static const Color busAmberDark = Color(0xFFFBBF24);

  // Pastel Route Badge Fills
  static const Color badgeGold = Color(0xFFFCD34D);
  static const Color badgeSky = Color(0xFFBFDBFE);
  static const Color badgeMint = Color(0xFF86EFAC);
  static const Color badgeLavender = Color(0xFFDDD6FE);

  // Live Mint Pill
  static const Color livePillBg = Color(0xFFD1FAE5);
  static const Color livePillFg = Color(0xFF047857);

  // Hero & Nav Capsule
  static const Color heroNavy = Color(0xFF0F1E24);
  static const Color heroCobalt = Color(0xFF172C35);
  static const Color heroTeal = Color(0xFF134E4A);

  // Surfaces
  static const Color canvasLight = Color(0xFFEDF3F5);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE2EBEF);

  static const Color canvasDark = Color(0xFF0B1318);
  static const Color surfaceDark = Color(0xFF132028);
  static const Color borderDark = Color(0xFF1F323D);

  // Status semantics
  static const Color running = Color(0xFF10B981);
  static const Color delayed = Color(0xFFF97316);
  static const Color notStarted = Color(0xFF64748B);
  static const Color offline = Color(0xFFEF4444);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [heroNavy, heroCobalt, heroTeal],
  );
}

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryLight,
      brightness: Brightness.light,
      primary: AppColors.primaryLight,
      onPrimary: Colors.white,
      secondary: AppColors.secondaryLight,
      tertiary: AppColors.busAmber,
      surface: AppColors.surfaceLight,
      error: AppColors.offline,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.canvasLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.canvasLight,
        foregroundColor: AppColors.primaryLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceLight,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceLight,
        hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 15),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(
            color: AppColors.primaryLight,
            width: 1.5,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryLight,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.busAmberDark,
      brightness: Brightness.dark,
      primary: AppColors.busAmberDark,
      onPrimary: const Color(0xFF0F1E24),
      secondary: AppColors.secondaryDark,
      tertiary: AppColors.busAmberDark,
      surface: AppColors.surfaceDark,
      error: const Color(0xFFF87171),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.canvasDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.canvasDark,
        foregroundColor: Color(0xFFF8FAFC),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceDark,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.borderDark),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceDark,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AppColors.borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AppColors.borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(
            color: AppColors.busAmberDark,
            width: 1.5,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    );
  }
}
