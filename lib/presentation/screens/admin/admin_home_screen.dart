/// lib\presentation\screens\admin\admin_home_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_add_doctor_email_screen.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_appointment_doctors_screen.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_doctor_approvals_screen.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_patients_screen.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_profile_screen.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_verified_doctors_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/admin_guard.dart';

// Admin dashboard screen.
//
// This is the entry point after an admin logs in successfully.
// It shows a grid of actions (tiles) for common admin tasks:
// - Approve pending doctors
// - Start doctor registration
// - View verified doctors
// - View appointments grouped by doctor
// - View patient list
// - Add another admin / logout
class AdminHomeScreen extends StatelessWidget {
  /// AdminHomeScreen.
  const AdminHomeScreen({super.key});

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Dashboard tiles.
    final items = <_AdminActionItem>[
      _AdminActionItem(
        title: 'Pending Doctors',
        subtitle: 'Review and approve new registrations',
        icon: Icons.pending_actions,
        onTap: () {
          // Opens the pending doctor approvals list.
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminDoctorApprovalsScreen()),
          );
        },
      ),
      _AdminActionItem(
        title: 'Add Doctor',
        subtitle: 'Start registration using email',
        icon: Icons.person_add_alt_1,
        onTap: () {
          // Opens the admin flow to start doctor registration.
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminAddDoctorEmailScreen()),
          );
        },
      ),
      _AdminActionItem(
        title: 'Verified Doctors',
        subtitle: 'View approved doctors list',
        icon: Icons.verified_user,
        onTap: () {
          // Opens list of approved/verified doctors.
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminVerifiedDoctorsScreen()),
          );
        },
      ),
      _AdminActionItem(
        title: 'Appointments',
        subtitle: 'See bookings by doctor',
        icon: Icons.event_available,
        onTap: () {
          // Opens appointment-doctors list (doctor -> appointments).
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminAppointmentDoctorsScreen()),
          );
        },
      ),
      _AdminActionItem(
        title: 'Patients',
        subtitle: 'View all registered patients',
        icon: Icons.people_alt,
        onTap: () {
          // Opens patient list.
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminPatientsScreen()),
          );
        },
      ),
      _AdminActionItem(
        title: 'Add Admin',
        subtitle: 'Grant admin access via email',
        icon: Icons.admin_panel_settings,
        onTap: () {
          // Opens screen where current admin can add another admin.
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminProfileScreen()),
          );
        },
      ),
    ];

    /// Scaffold.
    return AdminGuard(
      child: Scaffold(
        body: SafeArea(
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(gradient: AppColors.subtleBackground),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Admin Dashboard',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final crossAxisCount = width >= 900
                          ? 3
                          : width >= 520
                              ? 2
                              : 1;

                      /// SingleChildScrollView.
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Manage doctors, appointments, and access',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            /// SizedBox.
                            const SizedBox(height: 14),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                mainAxisSpacing: 14,
                                crossAxisSpacing: 14,
                                childAspectRatio: crossAxisCount == 1 ? 3.2 : 1.7,
                              ),
                              itemCount: items.length,
                              itemBuilder: (context, index) => _AdminActionCard(items[index]),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
 }

/// _AdminActionItem.
class _AdminActionItem {
  // Model for a dashboard tile.
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  /// _AdminActionItem.
  const _AdminActionItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
}

/// _AdminActionCard.
class _AdminActionCard extends StatelessWidget {
  // UI card used by AdminHomeScreen to render a dashboard tile.
  final _AdminActionItem item;

  /// _AdminActionCard.
  const _AdminActionCard(this.item);

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    /// Card.
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: item.onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primaryContainer, width: 0.5),
                ),
                child: Icon(item.icon, color: AppColors.primary),
              ),
              /// SizedBox.
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    /// SizedBox.
                    const SizedBox(height: 4),
                    Text(
                      item.subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              /// SizedBox.
              const SizedBox(width: 8),
              /// Icon.
              const Icon(Icons.chevron_right, color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}
