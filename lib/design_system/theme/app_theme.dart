/// Light & dark themes built from the design tokens.
library;

import 'package:flutter/material.dart';
import 'package:flutter_starter/design_system/tokens/colors.dart';
import 'package:flutter_starter/design_system/tokens/radius.dart';
import 'package:flutter_starter/design_system/tokens/spacing.dart';
import 'package:flutter_starter/design_system/tokens/typography.dart';

/// Theme builder.
abstract final class AppTheme {
  /// Light theme.
  static ThemeData light() => _build(Brightness.light);

  /// Dark theme.
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.brandSeed,
      brightness: brightness,
      error: AppColors.error,
    );

    final textTheme = const TextTheme(
      displayLarge: AppTypography.displayLarge,
      headlineLarge: AppTypography.headlineLarge,
      headlineMedium: AppTypography.headlineMedium,
      titleLarge: AppTypography.titleLarge,
      titleMedium: AppTypography.titleMedium,
      bodyLarge: AppTypography.bodyLarge,
      bodyMedium: AppTypography.bodyMedium,
      bodySmall: AppTypography.bodySmall,
      labelLarge: AppTypography.labelLarge,
    ).apply(
      bodyColor: brightness == Brightness.light
          ? AppColors.textPrimaryLight
          : AppColors.textPrimaryDark,
      displayColor: brightness == Brightness.light
          ? AppColors.textPrimaryLight
          : AppColors.textPrimaryDark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: brightness,
      textTheme: textTheme,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? AppColors.surfaceLight
          : AppColors.surfaceDark,
      cardTheme: CardThemeData(
        elevation: 1,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.allMd),
        margin: const EdgeInsets.all(AppSpacing.sm),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48), // a11y touch target
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.smPlus,
          ),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.allSm),
          textStyle: AppTypography.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.smPlus,
        ),
        border: const OutlineInputBorder(borderRadius: AppRadius.allSm),
      ),
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }
}
