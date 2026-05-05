/// Border radius tokens.
library;

import 'package:flutter/material.dart';

/// Application border radius values.
abstract final class AppRadius {
  /// 4px — subtle rounding (chips, small inputs).
  static const Radius xs = Radius.circular(4);

  /// 8px — default (buttons, cards on desktop).
  static const Radius sm = Radius.circular(8);

  /// 12px — comfortable (cards on mobile, sheets).
  static const Radius md = Radius.circular(12);

  /// 16px — soft (large cards, dialogs).
  static const Radius lg = Radius.circular(16);

  /// 24px — pronounced (modal sheets).
  static const Radius xl = Radius.circular(24);

  /// Fully circular (avatars, FABs).
  static const Radius full = Radius.circular(9999);

  /// Convenience: BorderRadius.all variants.
  static const BorderRadius allXs = BorderRadius.all(xs);

  /// All-corners small.
  static const BorderRadius allSm = BorderRadius.all(sm);

  /// All-corners medium.
  static const BorderRadius allMd = BorderRadius.all(md);

  /// All-corners large.
  static const BorderRadius allLg = BorderRadius.all(lg);

  /// All-corners extra large.
  static const BorderRadius allXl = BorderRadius.all(xl);
}
