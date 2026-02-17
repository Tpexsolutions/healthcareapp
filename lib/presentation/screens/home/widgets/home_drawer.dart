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
    final textTheme = Theme.of(context).textTheme;

    /// Drawer.
    return Drawer(
      backgroundColor: AppColors.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          children: [
            /// SizedBox.
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 14,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                    ),
                    child: const Icon(Icons.menu_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Menu',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            /// Divider.
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 10),
            _DrawerTile(
              icon: Icons.home_outlined,
              title: 'Home',
              onTap: onNavigateHome,
            ),
            const SizedBox(height: 8),
            _DrawerTile(
              icon: Icons.event_note_outlined,
              title: 'Appointments',
              onTap: onNavigateAppointments,
            ),
            const SizedBox(height: 8),
            _DrawerTile(
              icon: Icons.person_outline,
              title: 'Profile',
              onTap: onNavigateProfile,
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _DrawerTile({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
