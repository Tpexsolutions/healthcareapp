/// lib\presentation\screens\home\widgets\home_header_section.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';

// HomeHeaderSection is the top header area shown on the home dashboard.
//
// It focuses on:
// - Greeting the user (based on the resolved display name)
// - Showing a short location text (if available)
//
// The parent screen passes in the strings to display and callbacks for actions.
class HomeHeaderSection extends StatelessWidget {
  final String displayName;
  final String locationText;

  // Triggered when the user wants to consult/book a doctor.
  final VoidCallback onConsultDoctor;

  // Optional list of speciality chips/tiles (currently passed as empty list).
  final List<String> specialities;

  // Called when the user taps a speciality.
  final ValueChanged<String> onSpecialityTap;

  /// HomeHeaderSection.
  const HomeHeaderSection({
    super.key,
    required this.displayName,
    required this.locationText,
    required this.onConsultDoctor,
    required this.specialities,
    required this.onSpecialityTap,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // Currently this header shows greeting + location.
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                // If name is missing, show a generic "User".
                'Namaste ${displayName.trim().isEmpty ? 'User' : displayName.trim()}',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              /// SizedBox.
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// Icon.
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    /// SizedBox.
                    const SizedBox(width: 6),
                    Text(
                      // If location is missing, show a generic placeholder.
                      locationText.trim().isEmpty ? 'Location' : locationText.trim(),
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
