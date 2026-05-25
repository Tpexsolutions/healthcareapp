/// lib\presentation\screens\doctor_register\doctor_register_flow_screen.dart
///
/// Auto-generated documentation comments.
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_home_screen.dart';
import 'package:tpex_healthcare/presentation/screens/common/bottom_nav_bar.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/doctor_register_data.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/steps/clinic_address_step.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/steps/experience_step.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/steps/identity_step.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/steps/qualification_step.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/steps/timing_step.dart';
import 'package:tpex_healthcare/presentation/screens/register_as/register_as_screen.dart';
import 'package:tpex_healthcare/services/admin_service.dart';
import 'package:tpex_healthcare/services/doctor_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

// doctor_register_flow_screen.dart
//
// DoctorRegisterFlowScreen is the multi-step doctor onboarding / registration flow.
//
// How it works:
// - Uses a PageView with 5 steps (qualification, clinic address, identity, experience, timing)
// - Each step writes into a shared DoctorRegisterData object
// - The final step submits all data + uploaded documents as multipart FormData
//
// It also supports an "admin mode":
// - When adminMode = true, the flow submits through AdminService for a specific doctor email
// - After submit, the admin is routed back to the AdminHomeScreen
class DoctorRegisterFlowScreen extends StatefulWidget {
  // When true, this flow is used by an admin to register/complete a doctor's profile.
  final bool adminMode;

  // Email of the doctor being registered when adminMode is enabled.
  final String? adminDoctorEmail;
  /// DoctorRegisterFlowScreen.
  const DoctorRegisterFlowScreen({
    super.key,
    this.adminMode = false,
    this.adminDoctorEmail,
  });

  @override
  /// createState.
  State<DoctorRegisterFlowScreen> createState() => _DoctorRegisterFlowScreenState();
}

/// _DoctorRegisterFlowScreenState.
class _DoctorRegisterFlowScreenState extends State<DoctorRegisterFlowScreen> {
  // Shared form state that is filled by each step screen.
  final DoctorRegisterData _data = DoctorRegisterData();

  // Controls the PageView for next/back navigation.
  final PageController _controller = PageController();

  // Services used to submit registration.
  final DoctorService _doctorService = DoctorService();
  final AdminService _adminService = AdminService();

  // Current step index (0-based).
  int _index = 0;

  // Prevents double-submission.
  bool _isSubmitting = false;

  Future<void> _waitForDoctorProfile() async {
    const retries = 6;
    const delay = Duration(milliseconds: 700);

    for (var i = 0; i < retries; i++) {
      try {
        await _doctorService.getMyDoctorProfile();
        return;
      } catch (_) {
        if (i == retries - 1) return;
        await Future.delayed(delay);
      }
    }
  }

  /// _goTo.
  void _goTo(int newIndex) {
    // Jump to a specific step page.
    setState(() => _index = newIndex);
    _controller.animateToPage(
      newIndex,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  /// _next.
  void _next() {
    // Go to next step.
    if (_index >= 4) return;
    _goTo(_index + 1);
  }

  /// _back.
  void _back() {
    // Back behaviour:
    // - From step 0: exit to previous screen (admin) or back to RegisterAsScreen (user)
    // - Otherwise: move to previous page
    if (_index <= 0) {
      if (widget.adminMode) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const RegisterAsScreen()),
        );
      }
      return;
    }
    _goTo(_index - 1);
  }

  /// _toHHmm.
  String _toHHmm(TimeOfDay? t) {
    // Convert TimeOfDay to a simple "HH:mm" string for backend.
    if (t == null) return '';
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// _buildPayload.
  Future<Map<String, dynamic>> _buildPayload() async {
    // Build the main (non-file) fields to send to the backend.
    //
    // Email source depends on mode:
    // - adminMode: admin is registering a doctor for a provided email
    // - normal mode: current logged-in user's email from StorageService
    final email = widget.adminMode
        ? widget.adminDoctorEmail
        : await StorageService.getUserEmail();
    return {
      if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
      'fullName': _data.fullName.trim(),
      'phone': _data.phone.trim(),
      'specialty': _data.specialty.trim(),
      'highestDegree': _data.highestDegree.trim(),
      'instituteName': _data.instituteName.trim(),
      'yearOfPassing': int.tryParse(_data.yearOfPassing.trim()),
      'clinicAddress': _data.clinicAddress.trim(),
      'state': _data.state.trim(),
      'city': _data.city.trim(),
      'pinCode': _data.pinCode.trim(),
      'aadharNumber': _data.aadharNumber.trim(),
      'secondaryIdType': _data.secondaryIdType.trim(),
      'secondaryIdNumber': _data.secondaryIdNumber.trim(),
      'councilName': _data.councilName.trim(),
      'registrationNumber': _data.registrationNumber.trim(),
      'registrationYear': int.tryParse(_data.registrationYear.trim()),
      'totalExperience': int.tryParse(_data.totalExperience.trim()),
      'setTimeForAllDays': _data.setTimeForAllDays,
      'sessionOneEnabled': _data.sessionOneEnabled,
      'sessionOneFrom': _data.sessionOneEnabled ? _toHHmm(_data.sessionOneFrom) : null,
      'sessionOneTo': _data.sessionOneEnabled ? _toHHmm(_data.sessionOneTo) : null,
      'sessionTwoEnabled': _data.sessionTwoEnabled,
      'sessionTwoFrom': _data.sessionTwoEnabled ? _toHHmm(_data.sessionTwoFrom) : null,
      'sessionTwoTo': _data.sessionTwoEnabled ? _toHHmm(_data.sessionTwoTo) : null,
      'appointmentDuration': _data.appointmentDuration,
    };
  }

  /// _buildFormData.
  Future<FormData> _buildFormData() async {
    // Build FormData for multipart upload.
    // This includes both text fields and uploaded files.
    //
    // Note: backend expects specific multipart field names (e.g. aadharFront,
    // aadharBack, secondaryId, registrationCertificate).
    final payload = await _buildPayload();
    final formData = FormData();

    payload.forEach((key, value) {
      if (value == null) return;
      formData.fields.add(MapEntry(key, value.toString()));
    });

    // Files can come either from bytes (web) or a local file path (mobile/desktop).
    // We attach whichever representation is available.
    if (_data.aadharFrontBytes != null) {
      formData.files.add(
        MapEntry(
          'aadharFront',
          MultipartFile.fromBytes(
            _data.aadharFrontBytes!,
            filename: _data.aadharFrontFileName,
          ),
        ),
      );
    } else if (_data.aadharFrontFilePath.isNotEmpty) {
      formData.files.add(
        MapEntry(
          'aadharFront',
          await MultipartFile.fromFile(
            _data.aadharFrontFilePath,
            filename: _data.aadharFrontFileName,
          ),
        ),
      );
    }

    if (_data.aadharBackBytes != null) {
      formData.files.add(
        MapEntry(
          'aadharBack',
          MultipartFile.fromBytes(
            _data.aadharBackBytes!,
            filename: _data.aadharBackFileName,
          ),
        ),
      );
    } else if (_data.aadharBackFilePath.isNotEmpty) {
      formData.files.add(
        MapEntry(
          'aadharBack',
          await MultipartFile.fromFile(
            _data.aadharBackFilePath,
            filename: _data.aadharBackFileName,
          ),
        ),
      );
    }

    if (_data.secondaryIdBytes != null) {
      formData.files.add(
        MapEntry(
          'secondaryId',
          MultipartFile.fromBytes(
            _data.secondaryIdBytes!,
            filename: _data.secondaryIdFileName,
          ),
        ),
      );
    } else if (_data.secondaryIdFilePath.isNotEmpty) {
      formData.files.add(
        MapEntry(
          'secondaryId',
          await MultipartFile.fromFile(
            _data.secondaryIdFilePath,
            filename: _data.secondaryIdFileName,
          ),
        ),
      );
    }

    if (_data.doctorRegistrationCertificateBytes != null) {
      formData.files.add(
        MapEntry(
          // Field name expected by backend.
          'registrationCertificate',
          MultipartFile.fromBytes(
            _data.doctorRegistrationCertificateBytes!,
            filename: _data.doctorRegistrationCertificateFileName,
          ),
        ),
      );
    } else if (_data.doctorRegistrationCertificateFilePath.isNotEmpty) {
      formData.files.add(
        MapEntry(
          // Field name expected by backend.
          'registrationCertificate',
          await MultipartFile.fromFile(
            _data.doctorRegistrationCertificateFilePath,
            filename: _data.doctorRegistrationCertificateFileName,
          ),
        ),
      );
    }

    return formData;
  }

  /// _finish.
  Future<void> _finish() async {
    // Final submission called from the last step.
    if (_isSubmitting) return;

    // Basic timing validation (session enabled means both times must be selected).
    if (_data.sessionOneEnabled && (_data.sessionOneFrom == null || _data.sessionOneTo == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(content: Text('Please select morning session timings')),
      );
      return;
    }

    if (_data.sessionTwoEnabled && (_data.sessionTwoFrom == null || _data.sessionTwoTo == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(content: Text('Please select evening session timings')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final formData = await _buildFormData();
      if (widget.adminMode) {
        // Admin registers a doctor on behalf of an email.
        await _adminService.registerDoctorByAdmin(formData: formData);
      } else {
        // Normal doctor self-registration.
        await _doctorService.registerDoctorMultipart(formData: formData);

        // Store role locally so the app can show doctor-specific screens.
        await StorageService.saveUserRole('doctor');

        // Confirm that the backend saved the doctor profile before navigating away.
        await _waitForDoctorProfile();
      }

      if (!mounted) return;

      if (mounted) {
        setState(() => _isSubmitting = false);
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Use post-frame callback to avoid navigating during the same build
        // triggered by state updates.
        if (!mounted) return;
        if (widget.adminMode) {
          // Admin returns to the admin dashboard.
          Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const AdminHomeScreen()),
            (route) => false,
          );
        } else {
          // Doctor returns to the main app shell.
          Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const BottomNavBar()),
            (route) => false,
          );
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  /// dispose.
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    // PopScope intercepts the system back button so we can treat it like
    // "Back" inside the multi-step form.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          if (_index == 0) {
            if (widget.adminMode) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const RegisterAsScreen()),
              );
            }
          } else {
            _back();
          }
        }
      },
      // The PageView is intentionally non-scrollable.
      // Users must complete each step and press Next/Back.
      child: PageView(
        controller: _controller,
        physics: const NeverScrollableScrollPhysics(),
        children: [
        // Step 1: Qualification + basic details.
        QualificationStep(
          data: _data,
          onBack: _back,
          onNext: _next,
          currentStep: 1,
          totalSteps: 5,
        ),
        // Step 2: Clinic address.
        ClinicAddressStep(
          data: _data,
          onBack: _back,
          onNext: _next,
          currentStep: 2,
          totalSteps: 5,
        ),
        // Step 3: Identity docs.
        IdentityStep(
          data: _data,
          onBack: _back,
          onNext: _next,
          currentStep: 3,
          totalSteps: 5,
        ),
        // Step 4: Experience + registration certificate.
        ExperienceStep(
          data: _data,
          onBack: _back,
          onNext: _next,
          currentStep: 4,
          totalSteps: 5,
        ),
        // Step 5: Timing, then final multipart submission.
        TimingStep(
          data: _data,
          onBack: _back,
          onRegister: _finish,
          isSubmitting: _isSubmitting,
          currentStep: 5,
          totalSteps: 5,
        ),
      ],
      ),
    );
  }
}
