/// Spacing tokens — 4px-based scale.
///
/// NEVER inline magic numbers in EdgeInsets / SizedBox.
/// If a needed step is missing, add it here.
library;

/// Application spacing scale.
abstract final class AppSpacing {
  /// 0px.
  static const double none = 0;

  /// 4px — micro padding (icon-text gap).
  static const double xs = 4;

  /// 8px — small padding (tight lists).
  static const double sm = 8;

  /// 12px — comfortable inline gap.
  static const double smPlus = 12;

  /// 16px — default padding (cards, screen edges on mobile).
  static const double md = 16;

  /// 24px — section gap.
  static const double lg = 24;

  /// 32px — large section gap.
  static const double xl = 32;

  /// 48px — major separator.
  static const double xxl = 48;

  /// 64px — hero spacing.
  static const double xxxl = 64;
}
