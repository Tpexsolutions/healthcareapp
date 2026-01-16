/// lib\presentation\screens\register_as\register_as_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/presentation/screens/auth/login_screen.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/doctor_register_flow_screen.dart';
import 'package:tpex_healthcare/presentation/screens/patient_register/patient_register_screen.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

// RegisterAsScreen asks the user to choose what type of account they want.
//
// Choices:
// - Patient: goes to patient registration form
// - Doctor: goes to doctor registration flow
//
// The chosen role is saved in StorageService so the app can route correctly
// later (including after app restart).
class RegisterAsScreen extends StatelessWidget {
  /// RegisterAsScreen.
  const RegisterAsScreen({super.key});

  /// _selectRole.
  Future<void> _selectRole(BuildContext context, String role) async {
    // Save role locally.
    await StorageService.saveUserRole(role);

    if (role == 'patient') {
      // Patient must complete profile before using the app.
      await StorageService.setPatientProfileCompleted(false);
    }

    if (!context.mounted) return;

    final next = role == 'patient'
        ? const PatientRegisterScreen()
        : const DoctorRegisterFlowScreen();

    // Clear navigation stack so user cannot return to this screen by back button.
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => next),
      (route) => false,
    );
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);

    /// PopScope.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
        child: Container(
          width: double.infinity,
          height: size.height,
          decoration: const BoxDecoration(
            gradient: AppColors.subtleBackground,
          ),
          child: Column(
            children: [
              /// Spacer.
              const Spacer(flex: 2),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                ),
                child: CircleAvatar(
                  radius: 52,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 46,
                    backgroundColor: AppColors.primarySoft,
                    child: Icon(
                      Icons.check,
                      size: 40,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
              /// SizedBox.
              const SizedBox(height: 22),
              Text(
                'Register as',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              /// SizedBox.
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () => _selectRole(context, 'patient'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Patient',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                    /// SizedBox.
                    const SizedBox(width: 14),
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: OutlinedButton(
                          onPressed: () => _selectRole(context, 'doctor'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: theme.colorScheme.primary,
                            side: BorderSide(color: theme.colorScheme.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            backgroundColor: Colors.white,
                          ),
                          child: Text(
                            'Doctor',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              /// Spacer.
              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
