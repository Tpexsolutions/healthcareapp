/// lib\presentation\screens\splash\splash_screen.dart
///
/// Auto-generated documentation comments.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tpex_healthcare/presentation/screens/auth/login_screen.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_home_screen.dart';
import 'package:tpex_healthcare/presentation/screens/common/bottom_nav_bar.dart';
import 'package:tpex_healthcare/presentation/screens/patient_register/patient_register_screen.dart';
import 'package:tpex_healthcare/presentation/screens/register_as/register_as_screen.dart';
import 'package:tpex_healthcare/services/e2ee_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';
import 'package:tpex_healthcare/services/user_service.dart';

// SplashScreen shows the splash image briefly and then decides where the user
// should go next.
//
// The decision is based on values saved in local storage:
// - Is the user logged in?
// - Has the user selected a role (patient/doctor/admin)?
// - If patient, is the patient profile completed?
class SplashScreen extends StatefulWidget {
  /// SplashScreen.
  const SplashScreen({super.key});

  @override
  /// createState.
  State<SplashScreen> createState() => _SplashScreenState();
}

/// _SplashScreenState.
class _SplashScreenState extends State<SplashScreen> {
  final UserService _userService = UserService();

  Future<void> _bootstrapE2eeIfLoggedIn() async {
    try {
      final token = await StorageService.getAuthToken();
      if (token == null || token.trim().isEmpty) return;
      await E2eeService().ensureInitialized();
      await E2eeService().publishMyBundle();
    } catch (_) {}
  }

  @override
  /// initState.
  void initState() {
    super.initState();
    // Start the routing decision as soon as the splash loads.
    _checkLoginStatus();
  }

  /// _checkLoginStatus.
  Future<void> _checkLoginStatus() async {
    // Wait for a short time so the splash image is visible.
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;
    // All navigation decisions come from values persisted in local storage.
    // These are typically set during login/role selection/profile completion.
    bool loggedIn = await StorageService.isLoggedIn();
    final hasRole = loggedIn ? await StorageService.hasSelectedUserRole() : false;
    final role = hasRole ? await StorageService.getUserRole() : null;
    bool isAdmin = role == 'admin';

    if (loggedIn) {
      unawaited(_bootstrapE2eeIfLoggedIn());
      try {
        final res = await _userService.getMyUser();
        final backendRole = (res['role'] ?? '').toString().trim().toLowerCase();
        final backendIsAdmin = res['isAdmin'] == true || backendRole == 'admin';
        if (backendIsAdmin) {
          isAdmin = true;
          await StorageService.saveUserRole('admin');
        } else if (backendRole.isNotEmpty) {
          await StorageService.saveUserRole(backendRole);
        }
        // The call above may have triggered a logout (e.g., 401).
        loggedIn = await StorageService.isLoggedIn();
      } catch (_) {
        // If network/backend is unavailable, fall back to locally stored role.
      }
    }
    // Patients are required to complete a basic profile before they can access
    // the main app screens; other roles skip this check.
    final patientCompleted = (role == 'patient')
        ? await StorageService.isPatientProfileCompleted()
        : true;

    if (mounted) {
      // We replace the splash route so the user cannot navigate back to it.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) {
            // Not logged in -> go to login page.
            if (!loggedIn) return const LoginScreen();

            // Logged in but no role selected yet -> ask the user to choose.
            if (!hasRole) return const RegisterAsScreen();

            // Admin goes to admin dashboard.
            if (isAdmin) return const AdminHomeScreen();

            // Patient must complete profile before using the app.
            if (role == 'patient' && !patientCompleted) {
              /// PatientRegisterScreen.
              return const PatientRegisterScreen();
            }

            // Default case: main app navigation.
            return const BottomNavBar();
          },
        ),
      );
    }
  }

  // Renders the full-screen splash image.
  Widget _buildSplashImage() {
    return Image.asset(
      'assets/images/Splash.png',
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
    );
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Scaffold.
    return Scaffold(
      body: Stack(
        children: [
          // Full screen splash image
          _buildSplashImage(),
        ],
      ),
    );
  }
}