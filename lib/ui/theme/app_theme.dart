import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppStatusColors extends ThemeExtension<AppStatusColors> {
  const AppStatusColors({
    required this.reviewDue,
    required this.newCards,
    required this.learned,
    required this.hidden,
  });

  final Color reviewDue;
  final Color newCards;
  final Color learned;
  final Color hidden;

  @override
  ThemeExtension<AppStatusColors> copyWith({
    Color? reviewDue,
    Color? newCards,
    Color? learned,
    Color? hidden,
  }) {
    return AppStatusColors(
      reviewDue: reviewDue ?? this.reviewDue,
      newCards: newCards ?? this.newCards,
      learned: learned ?? this.learned,
      hidden: hidden ?? this.hidden,
    );
  }

  @override
  ThemeExtension<AppStatusColors> lerp(
      covariant ThemeExtension<AppStatusColors>? other, double t) {
    if (other is! AppStatusColors) {
      return this;
    }
    return AppStatusColors(
      reviewDue: Color.lerp(reviewDue, other.reviewDue, t)!,
      newCards: Color.lerp(newCards, other.newCards, t)!,
      learned: Color.lerp(learned, other.learned, t)!,
      hidden: Color.lerp(hidden, other.hidden, t)!,
    );
  }
}

class ThaiLinguisticColors extends ThemeExtension<ThaiLinguisticColors> {
  const ThaiLinguisticColors({
    required this.highClass,
    required this.midClass,
    required this.lowClass,
    required this.liveSyllable,
    required this.deadSyllable,
    required this.implicitNote,
    required this.correctBg,
    required this.correctFg,
    required this.correctBorder,
    required this.wrongBg,
    required this.wrongFg,
    required this.wrongBorder,
  });

  final Color highClass;
  final Color midClass;
  final Color lowClass;
  final Color liveSyllable;
  final Color deadSyllable;
  final Color implicitNote;
  final Color correctBg;
  final Color correctFg;
  final Color correctBorder;
  final Color wrongBg;
  final Color wrongFg;
  final Color wrongBorder;

  @override
  ThemeExtension<ThaiLinguisticColors> copyWith({
    Color? highClass,
    Color? midClass,
    Color? lowClass,
    Color? liveSyllable,
    Color? deadSyllable,
    Color? implicitNote,
    Color? correctBg,
    Color? correctFg,
    Color? correctBorder,
    Color? wrongBg,
    Color? wrongFg,
    Color? wrongBorder,
  }) {
    return ThaiLinguisticColors(
      highClass: highClass ?? this.highClass,
      midClass: midClass ?? this.midClass,
      lowClass: lowClass ?? this.lowClass,
      liveSyllable: liveSyllable ?? this.liveSyllable,
      deadSyllable: deadSyllable ?? this.deadSyllable,
      implicitNote: implicitNote ?? this.implicitNote,
      correctBg: correctBg ?? this.correctBg,
      correctFg: correctFg ?? this.correctFg,
      correctBorder: correctBorder ?? this.correctBorder,
      wrongBg: wrongBg ?? this.wrongBg,
      wrongFg: wrongFg ?? this.wrongFg,
      wrongBorder: wrongBorder ?? this.wrongBorder,
    );
  }

  @override
  ThemeExtension<ThaiLinguisticColors> lerp(
      covariant ThemeExtension<ThaiLinguisticColors>? other, double t) {
    if (other is! ThaiLinguisticColors) {
      return this;
    }
    return ThaiLinguisticColors(
      highClass: Color.lerp(highClass, other.highClass, t)!,
      midClass: Color.lerp(midClass, other.midClass, t)!,
      lowClass: Color.lerp(lowClass, other.lowClass, t)!,
      liveSyllable: Color.lerp(liveSyllable, other.liveSyllable, t)!,
      deadSyllable: Color.lerp(deadSyllable, other.deadSyllable, t)!,
      implicitNote: Color.lerp(implicitNote, other.implicitNote, t)!,
      correctBg: Color.lerp(correctBg, other.correctBg, t)!,
      correctFg: Color.lerp(correctFg, other.correctFg, t)!,
      correctBorder: Color.lerp(correctBorder, other.correctBorder, t)!,
      wrongBg: Color.lerp(wrongBg, other.wrongBg, t)!,
      wrongFg: Color.lerp(wrongFg, other.wrongFg, t)!,
      wrongBorder: Color.lerp(wrongBorder, other.wrongBorder, t)!,
    );
  }
}

extension ThemeContextX on BuildContext {
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  AppStatusColors get statusColors =>
      Theme.of(this).extension<AppStatusColors>()!;
  ThaiLinguisticColors get thaiColors =>
      Theme.of(this).extension<ThaiLinguisticColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppTheme.thaiDark
          : AppTheme.thaiLight);

  Color get themePrimary => colorScheme.primary;
  Color get themeBackground => Theme.of(this).scaffoldBackgroundColor;
  Color get themeSurface => colorScheme.surface;
  Color get themeTextPrimary =>
      textTheme.bodyLarge?.color ??
      (Theme.of(this).brightness == Brightness.dark
          ? Colors.white
          : const Color(0xFF1E293B));
  Color get themeTextSecondary => textTheme.bodyMedium?.color ?? Colors.grey;
}

class AppTheme {
  // Core Colors Light
  static const Color primary = Color(0xFF00897B); // Teal
  static const Color background = Color(0xFFF8FAFC); // Soft Neutral Off-White
  static const Color surface = Color(0xFFFFFFFF); // Pure White

  // Status Colors Light
  static const Color reviewDue = Color(0xFFF97316); // Soft Orange
  static const Color newCards = Color(0xFF3B82F6); // Calm Blue
  static const Color learned = Color(0xFF10B981); // Subtle Green
  static const Color hidden = Color(0xFF94A3B8); // Light Slate

  // Text Colors Light
  static const Color textPrimary = Color(0xFF1E293B); // Dark Slate
  static const Color textSecondary = Color(0xFF64748B); // Soft Gray

  static const statusLight = AppStatusColors(
    reviewDue: reviewDue,
    newCards: newCards,
    learned: learned,
    hidden: hidden,
  );

  static const thaiLight = ThaiLinguisticColors(
    highClass: Color(0xFF0369A1),
    midClass: Color(0xFF1B6B46),
    lowClass: Color(0xFFB45309),
    liveSyllable: Color(0xFF1B6B46),
    deadSyllable: Color(0xFFB45309),
    implicitNote: Color(0xFFB45309),
    correctBg: Color(0xFFECFDF5),
    correctFg: Color(0xFF065F46),
    correctBorder: Color(0xFF10B981),
    wrongBg: Color(0xFFFEF2F2),
    wrongFg: Color(0xFF991B1B),
    wrongBorder: Color(0xFFEF4444),
  );

  static const thaiDark = ThaiLinguisticColors(
    highClass: Color(0xFF38BDF8),
    midClass: Color(0xFF34D399),
    lowClass: Color(0xFFFBBF24),
    liveSyllable: Color(0xFF34D399),
    deadSyllable: Color(0xFFFBBF24),
    implicitNote: Color(0xFFFCD34D),
    correctBg: Color(0xFF064E3B),
    correctFg: Color(0xFFA7F3D0),
    correctBorder: Color(0xFF34D399),
    wrongBg: Color(0xFF7F1D1D),
    wrongFg: Color(0xFFFECACA),
    wrongBorder: Color(0xFFF87171),
  );

  // Core Colors Dark
  static const Color backgroundDark = Color(0xFF0F172A); // Slate 900
  static const Color surfaceDark = Color(0xFF1E293B); // Slate 800

  // Status Colors Dark (slightly brighter/desaturated for contrast)
  static const Color reviewDueDark = Color(0xFFFB923C); // Light Orange
  static const Color newCardsDark = Color(0xFF60A5FA); // Light Blue
  static const Color learnedDark = Color(0xFF34D399); // Light Green
  static const Color hiddenDark = Color(0xFF64748B); // Slate 500

  // Text Colors Dark
  static const Color textPrimaryDark = Color(0xFFF8FAFC); // Slate 50
  static const Color textSecondaryDark = Color(0xFF94A3B8); // Slate 400

  static const statusDark = AppStatusColors(
    reviewDue: reviewDueDark,
    newCards: newCardsDark,
    learned: learnedDark,
    hidden: hiddenDark,
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      extensions: const [statusLight, thaiLight],
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        surface: surface,
      ),
      scaffoldBackgroundColor: background,
      textTheme: GoogleFonts.interTextTheme().copyWith(
        displayLarge: GoogleFonts.inter(
          color: textPrimary,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        displayMedium: GoogleFonts.inter(
          color: textPrimary,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
        displaySmall: GoogleFonts.inter(
          color: textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: GoogleFonts.inter(
          color: textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: GoogleFonts.inter(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: GoogleFonts.inter(
          color: textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: GoogleFonts.inter(
          color: textPrimary,
          fontSize: 16,
        ),
        bodyMedium: GoogleFonts.inter(
          color: textSecondary,
          fontSize: 14,
        ),
        bodySmall: GoogleFonts.inter(
          color: textSecondary,
          fontSize: 12,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: 0.05),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      extensions: const [statusDark, thaiDark],
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: Brightness.dark,
        primary: primary,
        surface: surfaceDark,
      ),
      scaffoldBackgroundColor: backgroundDark,
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.inter(
          color: textPrimaryDark,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        displayMedium: GoogleFonts.inter(
          color: textPrimaryDark,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
        displaySmall: GoogleFonts.inter(
          color: textPrimaryDark,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: GoogleFonts.inter(
          color: textPrimaryDark,
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: GoogleFonts.inter(
          color: textPrimaryDark,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: GoogleFonts.inter(
          color: textPrimaryDark,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: GoogleFonts.inter(
          color: textPrimaryDark,
          fontSize: 16,
        ),
        bodyMedium: GoogleFonts.inter(
          color: textSecondaryDark,
          fontSize: 14,
        ),
        bodySmall: GoogleFonts.inter(
          color: textSecondaryDark,
          fontSize: 12,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceDark,
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: 0.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
