// slot_chip.dart
// - Time slot chip widget
// - Slot selection UI
// - Visual feedback for selection
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';

/// SlotChip.
class SlotChip extends StatelessWidget {
  final String timeSlot;
  final bool isSelected;
  final bool isAvailable;
  final VoidCallback? onTap;

  /// SlotChip.
  const SlotChip({
    super.key,
    required this.timeSlot,
    this.isSelected = false,
    this.isAvailable = true,
    this.onTap,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    /// GestureDetector.
    return GestureDetector(
      onTap: isAvailable ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.secondary,
                  ],
                )
              : null,
          color: isSelected
              ? null
              : isAvailable
                  ? AppColors.primarySoft
                  : Colors.grey[200],
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : isAvailable
                    ? AppColors.primary
                    : Colors.grey[400]!,
            width: isSelected ? 2 : 1.5,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          timeSlot,
          style: TextStyle(
            fontSize: 15,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected
                ? Colors.white
                : isAvailable
                    ? AppColors.primary
                    : Colors.grey[600],
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
