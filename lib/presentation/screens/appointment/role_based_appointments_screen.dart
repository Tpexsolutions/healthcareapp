/// lib\presentation\screens\appointment\role_based_appointments_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/presentation/screens/appointment/doctor_appointments_tab_screen.dart';
import 'package:tpex_healthcare/presentation/screens/appointment/my_appointments_tab_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/loading_indicator.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

// RoleBasedAppointmentsScreen decides which appointments page to show.
//
// - If the logged-in role is "doctor": show DoctorAppointmentsScreen
// - Otherwise: show MyAppointmentsScreen (patient/user side)
class RoleBasedAppointmentsScreen extends StatelessWidget {
  /// RoleBasedAppointmentsScreen.
  const RoleBasedAppointmentsScreen({super.key});

  /// _loadRole.
  Future<String?> _loadRole() async {
    final loggedIn = await StorageService.isLoggedIn();
    if (!loggedIn) return null;
    return StorageService.getUserRole();
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _loadRole(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          /// Scaffold.
          return const Scaffold(body: Center(child: LoadingIndicator()));
        }

        final role = (snapshot.data ?? '').trim();
        if (role == 'doctor') {
          /// DoctorAppointmentsScreen.
          return const DoctorAppointmentsTabScreen();
        }

        /// MyAppointmentsScreen.
        return const MyAppointmentsTabScreen();
      },
    );
  }
}
