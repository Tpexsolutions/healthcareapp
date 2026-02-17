// doctor_card.dart
// - Doctor card widget
// - Doctor information display
// - Card styling
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';

/// DoctorCard.
class DoctorCard extends StatelessWidget {
  final DoctorEntity doctor;
  final VoidCallback? onTap;

  /// DoctorCard.
  const DoctorCard({
    super.key,
    required this.doctor,
    this.onTap,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    /// Card.
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                Color(0xFFF2F8FD),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Doctor Image with border
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: doctor.photoUrl.isNotEmpty
                        ? Image.network(
                            doctor.photoUrl,
                            width: 90,
                            height: 90,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => _buildPlaceholderIcon(),
                          )
                        : _buildPlaceholderIcon(),
                  ),
                ),
                /// SizedBox.
                const SizedBox(width: 16),
                // Doctor Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name and Rating
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doctor.name,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (doctor.adminRating != null) ...[
                            /// SizedBox.
                            const SizedBox(height: 4),
                            _buildStarRating(rating: doctor.adminRating ?? 0),
                          ],
                        ],
                      ),
                      /// SizedBox.
                      const SizedBox(height: 6),
                      // Specialization
                      Text(
                        doctor.specialty,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 8),
                      // Experience and Education
                      _buildInfoRow(
                        icon: Icons.work_outline,
                        text: '${doctor.yearsOfExperience} years exp.',
                      ),
                      if (doctor.education.isNotEmpty) ...[
                        /// SizedBox.
                        const SizedBox(height: 4),
                        _buildInfoRow(
                          icon: Icons.school_outlined,
                          text: doctor.education,
                          maxLines: 1,
                        ),
                      ],
                      if (doctor.location.isNotEmpty) ...[
                        /// SizedBox.
                        const SizedBox(height: 4),
                        _buildInfoRow(
                          icon: Icons.location_on_outlined,
                          text: doctor.location,
                          maxLines: 1,
                        ),
                      ],
                      /// SizedBox.
                      const SizedBox(height: 4),
                      _buildInfoRow(
                        icon: Icons.currency_rupee,
                        text: doctor.consultationFee <= 0
                            ? 'Fee varies'
                            : '₹${doctor.consultationFee}',
                        maxLines: 1,
                      ),
                      /// SizedBox.
                      const SizedBox(height: 12),
                      // Availability
                      _AvailabilityChip(
                        isAvailable: doctor.isAvailable,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// _buildInfoRow.
  Widget _buildInfoRow({
    required IconData icon,
    required String text,
    int maxLines = 1,
  }) {
    /// Row.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2.0),
          child: Icon(
            icon,
            size: 16,
            color: Colors.grey[600],
          ),
        ),
        /// SizedBox.
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
            ),
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// _buildPlaceholderIcon.
  Widget _buildPlaceholderIcon() {
    /// Container.
    return Container(
      width: 90,
      height: 90,
      color: Colors.grey[200],
      child: const Icon(Icons.person, size: 40, color: Colors.grey),
    );
  }

  Widget _buildStarRating({required int rating}) {
    final safeRating = rating.clamp(0, 5);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final star = i + 1;
        final selected = safeRating >= star;
        return Icon(
          selected ? Icons.star : Icons.star_border,
          size: 16,
          color: selected ? Colors.amber : Colors.grey,
        );
      }),
    );
  }
}

/// _AvailabilityChip.
class _AvailabilityChip extends StatelessWidget {
  final bool isAvailable;

  /// _AvailabilityChip.
  const _AvailabilityChip({required this.isAvailable});

  @override
  /// build.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (isAvailable) {
      /// Container.
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondary.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          'Available',
          style: textTheme.bodySmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    /// Container.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.chipBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        'Unavailable',
        style: textTheme.bodySmall?.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
