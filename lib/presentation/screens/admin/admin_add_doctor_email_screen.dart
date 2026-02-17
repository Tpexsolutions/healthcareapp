/// lib\presentation\screens\admin\admin_add_doctor_email_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/doctor_register_flow_screen.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/doctor_register_widgets.dart';
import 'package:tpex_healthcare/presentation/widgets/admin_guard.dart';

// Admin flow: start doctor registration by providing the doctor's email.
//
// This screen is used by the admin to initiate the doctor registration wizard
// (DoctorRegisterFlowScreen) in "adminMode".
class AdminAddDoctorEmailScreen extends StatefulWidget {
  /// AdminAddDoctorEmailScreen.  
  const AdminAddDoctorEmailScreen({super.key});

  @override
  /// createState.
  State<AdminAddDoctorEmailScreen> createState() => _AdminAddDoctorEmailScreenState();
}

/// _AdminAddDoctorEmailScreenState.
class _AdminAddDoctorEmailScreenState extends State<AdminAddDoctorEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  @override
  /// dispose.
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  /// _next.
  void _next() {
    // Validate email before moving to the registration flow.
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;

    // Normalize email so the backend/user record is consistent.
    // The doctor registration flow will use this email as the identity for the
    // doctor being registered.
    final email = _emailController.text.trim().toLowerCase();

    Navigator.push(
      context,
      MaterialPageRoute(
        // Opens the doctor registration flow in admin mode.
        // Admin mode means the flow is initiated by an admin and the email is
        // provided up-front (instead of being collected inside the flow).
        builder: (_) => DoctorRegisterFlowScreen(
          adminMode: true,
          adminDoctorEmail: email,
        ),
      ),
    );
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    /// DoctorRegisterScaffold.
    return AdminGuard(
      child: DoctorRegisterScaffold(
        title: 'Add Doctor',
        subtitle: 'Enter the doctor\'s email to start registration',
        onBack: () => Navigator.pop(context),
        onNext: _next,
        backLabel: 'Back',
        nextLabel: 'Next',
        currentStep: 1,
        totalSteps: 1,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// DoctorLabel.
              const DoctorLabel(text: 'Doctor Email'),
              /// SizedBox.
              const SizedBox(height: 10),
              DoctorTextField(
                controller: _emailController,
                hint: 'Enter doctor email',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: const Icon(Iconsax.sms, size: 20),
                validator: (value) {
                  final v = value?.trim() ?? '';
                  if (v.isEmpty) return 'Please enter doctor email';
                  final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                  if (!emailRegex.hasMatch(v)) return 'Please enter a valid email';
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
