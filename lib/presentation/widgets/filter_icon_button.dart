/// lib\presentation\widgets\filter_icon_button.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';

/// FilterIconButton.
class FilterIconButton extends StatelessWidget {
  final VoidCallback onPressed;
  final double size;

  /// FilterIconButton.
  const FilterIconButton({
    super.key,
    required this.onPressed,
    this.size = 52,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    /// InkWell.
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.outline),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Iconsax.setting_4,
          color: AppColors.primary,
          size: 20,
        ),
      ),
    );
  }
}
