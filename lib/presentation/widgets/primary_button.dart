// primary_button.dart
// - Primary button widget
// - Centralized styling for primary actions

import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';

/// PrimaryButton.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool fullWidth;

  /// PrimaryButton.
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.fullWidth = true,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final buttonChild = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Colors.white),
              backgroundColor: AppColors.primary.withValues(alpha: 0.2),
            ),
          )
        : Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          );

    final button = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: theme.elevatedButtonTheme.style,
      child: buttonChild,
    );

    if (!fullWidth) return button;

    /// SizedBox.
    return SizedBox(
      width: double.infinity,
      child: button,
    );
  }
}


