/// lib\presentation\screens\home\widgets\home_drawer.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';

// HomeDrawer is a simple side menu used by the home area of the app.
//
// It does not perform navigation itself. Instead, it receives callbacks from
// the parent screen (usually the main app shell) so the parent can decide how
// to switch tabs / routes.
class HomeDrawer extends StatelessWidget {
  // Callbacks that the parent provides for each menu item.
  final VoidCallback onNavigateHome;
  final VoidCallback onNavigateAppointments;
  final VoidCallback onNavigateProfile;

  /// HomeDrawer.
  const HomeDrawer({
    super.key,
    required this.onNavigateHome,
    required this.onNavigateAppointments,
    required this.onNavigateProfile,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Drawer.
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            /// SizedBox.
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Menu',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
              ),
            ),
            /// SizedBox.
            const SizedBox(height: 8),
            /// Divider.
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Home'),
              // Ask the parent to navigate to Home.
              onTap: onNavigateHome,
            ),
            ListTile(
              leading: const Icon(Icons.event_note_outlined),
              title: const Text('Appointments'),
              // Ask the parent to navigate to Appointments.
              onTap: onNavigateAppointments,
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Profile'),
              // Ask the parent to navigate to Profile.
              onTap: onNavigateProfile,
            ),
          ],
        ),
      ),
    );
  }
}
