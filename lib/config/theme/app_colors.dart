import 'package:flutter/material.dart';

abstract final class AppColors {
  // Primary — CHRISTOne Green
  static const Color primary = Color(0xFF1DB954);
  static const Color onPrimary = Color(0xFF00210B);
  static const Color primaryContainer = Color(0xFF137736);
  static const Color onPrimaryContainer = Color(0xFFFFFFFF);
  static const Color primaryContainerDark = Color(0xFF0B4D22);

  // Secondary — Emerald
  static const Color secondary = Color(0xFF059669);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFD1FAE5);
  static const Color onSecondaryContainer = Color(0xFF064E3B);
  static const Color secondaryContainerDark = Color(0xFF064E3B);
  static const Color onSecondaryContainerDark = Color(0xFFA7F3D0);

  // Tertiary — Amber
  static const Color tertiary = Color(0xFFD97706);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFFEF3C7);
  static const Color onTertiaryContainer = Color(0xFF78350F);
  static const Color tertiaryContainerDark = Color(0xFF5A3A08);
  static const Color onTertiaryContainerDark = Color(0xFFFDE68A);

  // Error
  static const Color error = Color(0xFFDC2626);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color onErrorContainer = Color(0xFF7F1D1D);
  static const Color errorDark = Color(0xFFF87171);
  static const Color onErrorDark = Color(0xFF450A0A);
  static const Color errorContainerDark = Color(0xFF5B1A1A);
  static const Color onErrorContainerDark = Color(0xFFFECACA);

  // Light Surface
  static const Color surface = Color(0xFFFAFAFA);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF8FAFC);
  static const Color surfaceContainer = Color(0xFFF1F5F9);
  static const Color surfaceContainerHigh = Color(0xFFE2E8F0);
  static const Color surfaceContainerHighest = Color(0xFFCBD5E1);
  static const Color onSurface = Color(0xFF0F172A);
  static const Color onSurfaceVariant = Color(0xFF475569);
  static const Color outline = Color(0xFFCBD5E1);
  static const Color outlineVariant = Color(0xFFE2E8F0);
  static const Color shadow = Color(0xFF000000);
  static const Color scrim = Color(0xFF000000);
  static const Color inverseSurface = Color(0xFF1E293B);
  static const Color onInverseSurface = Color(0xFFF1F5F9);
  static const Color inversePrimary = Color(0xFF7EE2A0);

  // Dark Surface
  static const Color surfaceDark = Color(0xFF121212);
  static const Color surfaceVariantDark = Color(0xFF212121);
  static const Color surfaceContainerLowestDark = Color(0xFF0B0B0B);
  static const Color surfaceContainerLowDark = Color(0xFF181818);
  static const Color surfaceContainerDark = Color(0xFF1F1F1F);
  static const Color surfaceContainerHighDark = Color(0xFF2A2A2A);
  static const Color surfaceContainerHighestDark = Color(0xFF383838);
  static const Color onSurfaceDark = Color(0xFFF5F5F5);
  static const Color onSurfaceVariantDark = Color(0xFFB3B3B3);
  static const Color outlineDark = Color(0xFF535353);
  static const Color outlineVariantDark = Color(0xFF2E2E2E);
  static const Color inverseSurfaceDark = Color(0xFFE2E8F0);
  static const Color onInverseSurfaceDark = Color(0xFF0F172A);
  static const Color inversePrimaryDark = Color(0xFF137736);

  // Semantic (light)
  static const Color income = Color(0xFF059669);
  static const Color expense = Color(0xFFDC2626);
  static const Color savings = Color(0xFF2563EB);
  static const Color warning = Color(0xFFD97706);
  static const Color info = Color(0xFF0EA5E9);
  static const Color success = Color(0xFF059669);

  // Semantic (dark) — lighter tints for contrast on dark surfaces
  static const Color incomeDark = Color(0xFF34D399);
  static const Color expenseDark = Color(0xFFF87171);
  static const Color savingsDark = Color(0xFF60A5FA);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color infoDark = Color(0xFF38BDF8);
  static const Color successDark = Color(0xFF34D399);

  // Chart palette (categorical, ordered for contrast)
  static const List<Color> chartPalette = [
    Color(0xFF1DB954),
    Color(0xFF2563EB),
    Color(0xFFD97706),
    Color(0xFFDC2626),
    Color(0xFF0EA5E9),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
    Color(0xFF14B8A6),
  ];

  static const List<Color> chartPaletteDark = [
    Color(0xFF34D399),
    Color(0xFF60A5FA),
    Color(0xFFFBBF24),
    Color(0xFFF87171),
    Color(0xFF38BDF8),
    Color(0xFFA78BFA),
    Color(0xFFF472B6),
    Color(0xFF2DD4BF),
  ];

  // Light ColorScheme
  static ColorScheme get lightColorScheme => const ColorScheme(
        brightness: Brightness.light,
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: secondary,
        onSecondary: onSecondary,
        secondaryContainer: secondaryContainer,
        onSecondaryContainer: onSecondaryContainer,
        tertiary: tertiary,
        onTertiary: onTertiary,
        tertiaryContainer: tertiaryContainer,
        onTertiaryContainer: onTertiaryContainer,
        error: error,
        onError: onError,
        errorContainer: errorContainer,
        onErrorContainer: onErrorContainer,
        surface: surface,
        onSurface: onSurface,
        onSurfaceVariant: onSurfaceVariant,
        outline: outline,
        outlineVariant: outlineVariant,
        shadow: shadow,
        scrim: scrim,
        inverseSurface: inverseSurface,
        onInverseSurface: onInverseSurface,
        inversePrimary: inversePrimary,
        surfaceContainerLowest: surfaceContainerLowest,
        surfaceContainerLow: surfaceContainerLow,
        surfaceContainer: surfaceContainer,
        surfaceContainerHigh: surfaceContainerHigh,
        surfaceContainerHighest: surfaceContainerHighest,
      );

  // Dark ColorScheme
  static ColorScheme get darkColorScheme => const ColorScheme(
        brightness: Brightness.dark,
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: incomeDark,
        onSecondary: Color(0xFF00210B),
        secondaryContainer: secondaryContainerDark,
        onSecondaryContainer: onSecondaryContainerDark,
        tertiary: warningDark,
        onTertiary: Color(0xFF3B2A00),
        tertiaryContainer: tertiaryContainerDark,
        onTertiaryContainer: onTertiaryContainerDark,
        error: errorDark,
        onError: onErrorDark,
        errorContainer: errorContainerDark,
        onErrorContainer: onErrorContainerDark,
        surface: surfaceDark,
        onSurface: onSurfaceDark,
        onSurfaceVariant: onSurfaceVariantDark,
        outline: outlineDark,
        outlineVariant: outlineVariantDark,
        shadow: Color(0xFF000000),
        scrim: Color(0xFF000000),
        inverseSurface: inverseSurfaceDark,
        onInverseSurface: onInverseSurfaceDark,
        inversePrimary: inversePrimaryDark,
        surfaceContainerLowest: surfaceContainerLowestDark,
        surfaceContainerLow: surfaceContainerLowDark,
        surfaceContainer: surfaceContainerDark,
        surfaceContainerHigh: surfaceContainerHighDark,
        surfaceContainerHighest: surfaceContainerHighestDark,
      );
}
