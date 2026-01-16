/// lib\presentation\screens\patient_register\patient_register_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/presentation/screens/common/bottom_nav_bar.dart';
import 'package:tpex_healthcare/presentation/screens/register_as/register_as_screen.dart';
import 'package:tpex_healthcare/services/patient_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

// PatientRegisterScreen collects the patient's basic profile information.
//
// This is shown when:
// - A user selects "Patient" on RegisterAsScreen, OR
// - The app detects the patient profile is not completed yet.
//
// After successful registration:
// - Patient data is sent to backend (PatientService)
// - The app saves "patient profile completed" flag
// - User is routed to the main app (BottomNavBar)
class PatientRegisterScreen extends StatefulWidget {
  /// PatientRegisterScreen.
  const PatientRegisterScreen({super.key});

  @override
  /// createState.
  State<PatientRegisterScreen> createState() => _PatientRegisterScreenState();
}

/// _PatientRegisterScreenState.
class _PatientRegisterScreenState extends State<PatientRegisterScreen> {
  // Used to validate required fields.
  final _formKey = GlobalKey<FormState>();

  // Form field controllers.
  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  final _emailController = TextEditingController();
  final _currentLocationController = TextEditingController();
  DateTime? _dob;
  String? _gender;

  // Disables the submit button and shows loader while sending data to backend.
  bool _isSubmitting = false;

  // Email is locked if it was already saved during OTP login.
  bool _emailLocked = false;

  // Calls backend patient registration API.
  final PatientService _patientService = PatientService();

  @override
  /// initState.
  void initState() {
    super.initState();
    // Prefill email from local storage (set during OTP login).
    _prefillEmail();
  }

  /// _prefillEmail.
  Future<void> _prefillEmail() async {
    // If email is known, show it and prevent edits.
    final storedEmail = await StorageService.getUserEmail();
    if (!mounted) return;
    if (storedEmail != null && storedEmail.trim().isNotEmpty) {
      setState(() {
        _emailController.text = storedEmail.trim();
        _emailLocked = true;
      });
    }
  }

  @override
  /// dispose.
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    _emailController.dispose();
    _currentLocationController.dispose();
    super.dispose();
  }

  /// _pickDob.
  Future<void> _pickDob() async {
    // Opens a date picker and stores the selected date of birth.
    final now = DateTime.now();
    final initial = _dob ?? DateTime(now.year - 20, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900, 1, 1),
      lastDate: now,
      builder: (context, child) {
        /// Theme.
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context)
                .colorScheme
                .copyWith(primary: AppColors.primary),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (picked == null) return;
    setState(() => _dob = picked);
  }

  /// _submit.
  Future<void> _submit() async {
    // Validates and submits patient registration.
    if (_isSubmitting) return;
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;

    if (_gender == null || _gender!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(content: Text('Please select gender')),
      );
      return;
    }

    if (_dob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(content: Text('Please select date of birth')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final fullName = _nameController.text.trim();
      final phone = _numberController.text.trim();
      final email = _emailController.text.trim();
      final gender = _gender!.trim();
      final dob = _dob!;
      final currentLocation = _currentLocationController.text.trim();

      await _patientService.registerPatient(
        fullName: fullName,
        phone: phone,
        email: email,
        gender: gender,
        dob: dob,
        currentLocation: currentLocation,
      );

      // Persist key info for future routing.
      await StorageService.saveUserEmail(email);
      await StorageService.setPatientProfileCompleted(true);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(content: Text('Registration Successful'), backgroundColor: Colors.green),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const BottomNavBar()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    /// PopScope.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const RegisterAsScreen()),
          );
        }
      },
      child: Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Content
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: AppColors.subtleBackground,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Patient Registration',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        /// SizedBox.
                        const SizedBox(height: 8),
                        Text(
                          'Please fill your personal details',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        /// SizedBox.
                        const SizedBox(height: 24),

                        /// _Label.
                        const _Label(text: 'Full Name'),
                        /// SizedBox.
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Iconsax.user, size: 20),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.outline),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.primary, width: 1.5),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.error),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.error, width: 1.5),
                            ),
                          ),
                          validator: (v) {
                            final value = v?.trim() ?? '';
                            if (value.isEmpty) return 'Please enter your name';
                            return null;
                          },
                        ),
                        /// SizedBox.
                        const SizedBox(height: 20),

                        /// _Label.
                        const _Label(text: 'Mobile Number'),
                        /// SizedBox.
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _numberController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Iconsax.call, size: 20),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.outline),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.primary, width: 1.5),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.error),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.error, width: 1.5),
                            ),
                          ),
                          validator: (v) {
                            final value = v?.trim() ?? '';
                            if (value.isEmpty) return 'Please enter mobile number';
                            if (value.length != 10) return 'Mobile number must be 10 digits';
                            return null;
                          },
                        ),
                        /// SizedBox.
                        const SizedBox(height: 20),

                        /// _Label.
                        const _Label(text: 'Gender'),
                        /// SizedBox.
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: _gender,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Iconsax.profile_2user, size: 20),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.outline),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.primary, width: 1.5),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.error),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.error, width: 1.5),
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Male', child: Text('Male')),
                            DropdownMenuItem(value: 'Female', child: Text('Female')),
                            DropdownMenuItem(value: 'Other', child: Text('Other')),
                          ],
                          onChanged: (value) => setState(() => _gender = value),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please select gender';
                            }
                            return null;
                          },
                        ),
                        /// SizedBox.
                        const SizedBox(height: 20),

                        /// _Label.
                        const _Label(text: 'Email Address'),
                        /// SizedBox.
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          readOnly: _emailLocked,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Iconsax.sms, size: 20),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.outline),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.primary, width: 1.5),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.error),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.error, width: 1.5),
                            ),
                          ),
                          validator: (v) {
                            final value = v?.trim() ?? '';
                            if (value.isEmpty) return 'Please enter email';
                            final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                            if (!emailRegex.hasMatch(value)) return 'Enter a valid email';
                            return null;
                          },
                        ),
                        /// SizedBox.
                        const SizedBox(height: 20),

                        /// _Label.
                        const _Label(text: 'Current Location'),
                        /// SizedBox.
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _currentLocationController,
                          textInputAction: TextInputAction.next,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Iconsax.location, size: 20),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.outline),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.primary, width: 1.5),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.error),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.error, width: 1.5),
                            ),
                          ),
                          validator: (v) {
                            final value = v?.trim() ?? '';
                            if (value.isEmpty) return 'Please enter current location';
                            return null;
                          },
                        ),
                        /// SizedBox.
                        const SizedBox(height: 20),

                        /// _Label.
                        const _Label(text: 'Date of Birth'),
                        /// SizedBox.
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: _pickDob,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            height: 56,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _dob == null
                                    ? AppColors.outline
                                    : AppColors.primary,
                                width: _dob == null ? 1 : 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                /// Icon.
                                const Icon(Iconsax.calendar, size: 20),
                                /// SizedBox.
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _dob == null
                                        ? 'Select date of birth'
                                        : DateFormat('MMM dd, yyyy').format(_dob!),
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: _dob == null
                                          ? AppColors.textTertiary
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: _dob == null
                                      ? AppColors.textTertiary
                                      : AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Bottom button
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Continue',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

/// _Label.
class _Label extends StatelessWidget {
  final String text;

  /// _Label.
  const _Label({super.key, required this.text});

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    /// Text.
    return Text(
      text,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }
}
