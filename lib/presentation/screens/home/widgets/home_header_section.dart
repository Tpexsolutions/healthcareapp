/// lib\presentation\screens\home\widgets\home_header_section.dart
///
/// Auto-generated documentation comments.
import 'dart:typed_data';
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

  final Uint8List? profilePhotoBytes;

  final VoidCallback onProfileTap;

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
    required this.profilePhotoBytes,
    required this.onProfileTap,
    required this.onConsultDoctor,
    required this.specialities,
    required this.onSpecialityTap,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final name = displayName.trim().isEmpty ? 'User' : displayName.trim();
    final location = locationText.trim().isEmpty ? 'Location' : locationText.trim();

    // Currently this header shows greeting + location.
    return Row(
      children: [
        Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkResponse(
            onTap: onProfileTap,
            radius: 24,
            child: CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.surfaceVariant,
              backgroundImage:
                  profilePhotoBytes == null ? null : MemoryImage(profilePhotoBytes!),
              child: profilePhotoBytes == null
                  ? const Icon(
                      Icons.person_outline,
                      color: AppColors.textSecondary,
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                // If name is missing, show a generic "User".
                'Namaste $name',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  height: 1.1,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              /// SizedBox.
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        location,
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                          height: 1.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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

