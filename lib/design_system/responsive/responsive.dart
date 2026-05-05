/// Responsive layout helpers.
///
/// Use `context.responsive` extension to switch UI based on viewport width.
///
/// Breakpoints follow Material 3 window size classes:
///  - compact:  < 600  (phones, portrait)
///  - medium:   600–839 (tablets portrait, foldables)
///  - expanded: 840–1199 (tablets landscape, small desktops)
///  - large:    1200+   (desktops, web)
library;

import 'package:flutter/widgets.dart';

/// Window size class.
enum WindowSize {
  /// < 600 — phones.
  compact,

  /// 600–839 — large phones / small tablets.
  medium,

  /// 840–1199 — tablets / small desktops.
  expanded,

  /// 1200+ — desktops / web.
  large,
}

/// Convenience accessor for responsive layout.
extension ResponsiveContext on BuildContext {
  /// Current responsive helper for this context.
  Responsive get responsive => Responsive(MediaQuery.sizeOf(this).width);
}

/// Responsive helper bound to a width value.
final class Responsive {
  /// Construct from a [width] (logical pixels).
  const Responsive(this.width);

  /// Viewport width in logical pixels.
  final double width;

  /// Resolved window size class.
  WindowSize get size {
    if (width < 600) return WindowSize.compact;
    if (width < 840) return WindowSize.medium;
    if (width < 1200) return WindowSize.expanded;
    return WindowSize.large;
  }

  /// True for phones.
  bool get isCompact => size == WindowSize.compact;

  /// True for tablets and up.
  bool get isAtLeastMedium => size != WindowSize.compact;

  /// True for desktop-class viewports.
  bool get isAtLeastExpanded =>
      size == WindowSize.expanded || size == WindowSize.large;

  /// Pick a value based on size class.
  T pick<T>({
    required T compact,
    T? medium,
    T? expanded,
    T? large,
  }) =>
      switch (size) {
        WindowSize.compact => compact,
        WindowSize.medium => medium ?? compact,
        WindowSize.expanded => expanded ?? medium ?? compact,
        WindowSize.large => large ?? expanded ?? medium ?? compact,
      };
}
