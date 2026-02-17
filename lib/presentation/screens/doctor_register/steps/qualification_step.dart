/// lib\presentation\screens\doctor_register\steps\qualification_step.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/doctor_specialties.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/doctor_register_data.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/doctor_register_widgets.dart';

// qualification_step.dart
//
// Step 1 of the doctor registration flow.
//
// This step collects:
// - Full name + phone
// - Qualification details (degree, institute, year)
//
// When the user presses Next, values are validated and written into the shared
// DoctorRegisterData object, then the flow moves to the next step.
class QualificationStep extends StatefulWidget {
  final DoctorRegisterData data;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final int currentStep;
  final int totalSteps;

  /// QualificationStep.
  const QualificationStep({
    super.key,
    required this.data,
    required this.onBack,
    required this.onNext,
    this.currentStep = 1,
    this.totalSteps = 5,
  });

  @override
  /// createState.
  State<QualificationStep> createState() => _QualificationStepState();
}

/// _QualificationStepState.
class _QualificationStepState extends State<QualificationStep> {
  // Form validation key for this step.
  final _formKey = GlobalKey<FormState>();

  String? _selectedSpecialty;

  // Controllers are initialized from DoctorRegisterData so values persist
  // when the user goes back/forward between steps.
  late final TextEditingController _fullName;
  late final TextEditingController _phone;
  late final TextEditingController _degree;
  late final TextEditingController _institute;
  late final TextEditingController _year;

  @override
  /// initState.
  void initState() {
    super.initState();
    // Prefill UI fields from shared step data.
    _fullName = TextEditingController(text: widget.data.fullName);
    _phone = TextEditingController(text: widget.data.phone);
    _degree = TextEditingController(text: widget.data.highestDegree);
    _institute = TextEditingController(text: widget.data.instituteName);
    _year = TextEditingController(text: widget.data.yearOfPassing);
    _selectedSpecialty = widget.data.specialty.trim().isEmpty ? null : widget.data.specialty.trim();
  }

  @override
  /// dispose.
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    _degree.dispose();
    _institute.dispose();
    _year.dispose();
    super.dispose();
  }

  /// _submit.
  void _submit() {
    // Validate inputs, save into shared data, then move to the next step.
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;

    widget.data.fullName = _fullName.text.trim();
    widget.data.phone = _phone.text.trim();
    widget.data.specialty = (_selectedSpecialty ?? '').trim();
    widget.data.highestDegree = _degree.text.trim();
    widget.data.instituteName = _institute.text.trim();
    widget.data.yearOfPassing = _year.text.trim();

    widget.onNext();
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    // DoctorRegisterScaffold provides the common layout and Next button.
    return DoctorRegisterScaffold(
      title: 'Qualification Details',
      subtitle: 'Please fill your qualification details',
      onBack: widget.onBack,
      onNext: _submit,
      backLabel: 'Back',
      nextLabel: 'Next',
      currentStep: widget.currentStep,
      totalSteps: widget.totalSteps,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// DoctorLabel.
            const DoctorLabel(text: 'Full Name'),
            /// SizedBox.
            const SizedBox(height: 10),
            DoctorTextField(
              controller: _fullName,
              hint: 'Enter your full name',
              prefixIcon: const Icon(Iconsax.user, size: 20),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your full name';
                }
                return null;
              },
            ),
            /// SizedBox.
            const SizedBox(height: 20),
            /// DoctorLabel.
            const DoctorLabel(text: 'Mobile Number'),
            /// SizedBox.
            const SizedBox(height: 10),
            DoctorTextField(
              controller: _phone,
              hint: 'Enter your 10-digit mobile number',
              keyboardType: TextInputType.number,
              prefixIcon: const Icon(Iconsax.call, size: 20),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter mobile number';
                }
                if (value.trim().length != 10) {
                  return 'Mobile number must be 10 digits';
                }
                return null;
              },
            ),
            /// SizedBox.
            const SizedBox(height: 20),
            /// DoctorLabel.
            const DoctorLabel(text: 'Highest Degree'),
            /// SizedBox.
            const SizedBox(height: 10),
            DoctorTextField(
              controller: _degree,
              hint: 'e.g., MBBS, MD, MS',
              prefixIcon: const Icon(Iconsax.award, size: 20),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your highest degree';
                }
                return null;
              },
            ),
            /// SizedBox.
            const SizedBox(height: 20),
            /// DoctorLabel.
            const DoctorLabel(text: 'Specialization'),
            /// SizedBox.
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _selectedSpecialty,
              items: kDoctorSpecialties
                  .map(
                    (s) => DropdownMenuItem<String>(
                      value: s,
                      child: Text(s),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (v) => setState(() => _selectedSpecialty = v),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please select your specialization';
                }
                return null;
              },
              decoration: InputDecoration(
                prefixIcon: const Icon(Iconsax.category, size: 20),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.outline),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.error),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.error, width: 1.5),
                ),
              ),
            ),
            /// SizedBox.
            const SizedBox(height: 20),
            /// DoctorLabel.
            const DoctorLabel(text: 'Institute Name'),
            /// SizedBox.
            const SizedBox(height: 10),
            DoctorTextField(
              controller: _institute,
              hint: 'Enter your institute/university name',
              prefixIcon: const Icon(Iconsax.building, size: 20),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter institute name';
                }
                return null;
              },
            ),
            /// SizedBox.
            const SizedBox(height: 20),
            /// DoctorLabel.
            const DoctorLabel(text: 'Year Of Passing'),
            /// SizedBox.
            const SizedBox(height: 10),
            DoctorTextField(
              controller: _year,
              hint: 'e.g., 2020',
              keyboardType: TextInputType.number,
              prefixIcon: const Icon(Iconsax.calendar, size: 20),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter year of passing';
                }
                final year = int.tryParse(value);
                if (year == null || year < 1950 || year > DateTime.now().year) {
                  return 'Please enter a valid year';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }
}
