/// Primary call-to-action button.
///
/// Use this in place of `FilledButton` to ensure consistent styling and
/// built-in loading state.
library;

import 'package:flutter/material.dart';
import 'package:flutter_starter/design_system/tokens/spacing.dart';

/// A loading-aware filled primary button.
class PrimaryButton extends StatelessWidget {
  /// Construct a [PrimaryButton].
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.expand = false,
    super.key,
  });

  /// Label text shown to the user.
  final String label;

  /// Tap callback. If null, button is disabled.
  ///
  /// Also disabled while [isLoading] is true.
  final VoidCallback? onPressed;

  /// When true, shows a spinner and ignores taps.
  final bool isLoading;

  /// Optional leading icon.
  final IconData? icon;

  /// When true, the button expands to fill available horizontal space.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(label),
            ],
          );

    final button = FilledButton(
      onPressed: isLoading ? null : onPressed,
      child: child,
    );

    return Semantics(
      button: true,
      enabled: onPressed != null && !isLoading,
      label: label,
      child: expand ? SizedBox(width: double.infinity, child: button) : button,
    );
  }
}
