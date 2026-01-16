/// lib\presentation\widgets\service_card.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';

/// ServiceCard.
class ServiceCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color? iconColor;
  final Color? cardColor;
  final VoidCallback onTap;

  /// ServiceCard.
  const ServiceCard({
    super.key,
    required this.title,
    required this.icon,
    this.iconColor,
    this.cardColor,
    required this.onTap,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    /// Card.
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: cardColor ?? theme.colorScheme.surface,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (iconColor ?? theme.colorScheme.primary).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: iconColor ?? theme.colorScheme.primary,
                ),
              ),
              /// SizedBox.
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Example usage:
// ServiceCard(
//   title: 'Book Appointment',
//   icon: Icons.calendar_today,
//   onTap: () {
//     // Handle tap
//   },
// )
