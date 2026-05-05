/// Color tokens for the application.
///
/// NEVER use raw `Color(0xFF...)` literals in feature code.
/// If a needed color is missing, add it here first and document it.
library;

import 'package:flutter/material.dart';

/// Application color palette.
///
/// Naming follows Material 3 semantic roles where applicable.
abstract final class AppColors {
  // ─── Brand ──────────────────────────────────────────────────
  /// Primary brand color (light & dark seed).
  static const Color brandSeed = Color(0xFF3D5AFE);

  // ─── Neutrals ───────────────────────────────────────────────
  /// Pure white.
  static const Color white = Color(0xFFFFFFFF);

  /// Pure black.
  static const Color black = Color(0xFF000000);

  /// Surface for cards / sheets in light theme.
  static const Color surfaceLight = Color(0xFFFAFAFA);

  /// Surface for cards / sheets in dark theme.
  static const Color surfaceDark = Color(0xFF121212);

  // ─── Status ─────────────────────────────────────────────────
  /// Success / positive indicator.
  static const Color success = Color(0xFF2E7D32);

  /// Warning / caution indicator.
  static const Color warning = Color(0xFFF9A825);

  /// Error / destructive indicator.
  static const Color error = Color(0xFFC62828);

  /// Informational indicator.
  static const Color info = Color(0xFF1976D2);

  // ─── Text ───────────────────────────────────────────────────
  /// High-emphasis text on light backgrounds.
  static const Color textPrimaryLight = Color(0xDE000000); // 87%

  /// Medium-emphasis text on light backgrounds.
  static const Color textSecondaryLight = Color(0x99000000); // 60%

  /// High-emphasis text on dark backgrounds.
  static const Color textPrimaryDark = Color(0xDEFFFFFF);

  /// Medium-emphasis text on dark backgrounds.
  static const Color textSecondaryDark = Color(0x99FFFFFF);
}
