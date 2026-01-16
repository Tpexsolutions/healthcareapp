/// lib\presentation\screens\doctor_register\steps\experience_step.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/doctor_register_data.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/doctor_register_widgets.dart';

// experience_step.dart
//
// Step 4 of the doctor registration flow.
//
// This step collects professional registration + experience details:
// - Medical council name
// - Registration number + year
// - Total experience
// - Registration certificate document
//
// Next is enabled only after the certificate file is selected.
class ExperienceStep extends StatefulWidget {
  final DoctorRegisterData data;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final int currentStep;
  final int totalSteps;

  /// ExperienceStep.
  const ExperienceStep({
    super.key,
    required this.data,
    required this.onBack,
    required this.onNext,
    this.currentStep = 4,
    this.totalSteps = 5,
  });

  @override
  /// createState.
  State<ExperienceStep> createState() => _ExperienceStepState();
}

/// _ExperienceStepState.
class _ExperienceStepState extends State<ExperienceStep> {
  // Form validation key for this step.
  final _formKey = GlobalKey<FormState>();

  // Controllers are initialized from DoctorRegisterData so values persist
  // when the user goes back/forward between steps.
  late final TextEditingController _council;
  late final TextEditingController _regNo;
  late final TextEditingController _regYear;
  late final TextEditingController _totalExp;

  @override
  /// initState.
  void initState() {
    super.initState();
    _council = TextEditingController(text: widget.data.councilName);
    _regNo = TextEditingController(text: widget.data.registrationNumber);
    _regYear = TextEditingController(text: widget.data.registrationYear);
    _totalExp = TextEditingController(text: widget.data.totalExperience);
  }

  @override
  /// dispose.
  void dispose() {
    _council.dispose();
    _regNo.dispose();
    _regYear.dispose();
    _totalExp.dispose();
    super.dispose();
  }

  /// _pickCertificate.
  Future<void> _pickCertificate() async {
    // Pick the registration certificate file and store it in DoctorRegisterData.
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;

    String? selectedPath;
    if (!kIsWeb) {
      selectedPath = file.path;
    }

    if ((selectedPath == null || selectedPath.isEmpty) && file.bytes == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(content: Text('Unable to read selected file')),
      );
      return;
    }
    setState(() {
      widget.data.doctorRegistrationCertificateFileName = file.name;
      widget.data.doctorRegistrationCertificateFilePath = selectedPath ?? '';
      widget.data.doctorRegistrationCertificateBytes = file.bytes;
    });
  }

  /// _submit.
  void _submit() {
    // Validate inputs, save into shared data, then move to the next step.
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;

    widget.data.councilName = _council.text.trim();
    widget.data.registrationNumber = _regNo.text.trim();
    widget.data.registrationYear = _regYear.text.trim();
    widget.data.totalExperience = _totalExp.text.trim();

    widget.onNext();
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    // DoctorRegisterScaffold provides the common layout and Next button.
    return DoctorRegisterScaffold(
      title: 'Experience Details',
      subtitle: 'Please fill your professional experience details',
      onBack: widget.onBack,
      onNext: _submit,
      backLabel: 'Back',
      nextLabel: 'Next',
      currentStep: widget.currentStep,
      totalSteps: widget.totalSteps,
      isNextEnabled: widget.data.doctorRegistrationCertificateFileName.isNotEmpty,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// DoctorLabel.
            const DoctorLabel(text: 'Medical Council Name'),
            /// SizedBox.
            const SizedBox(height: 10),
            DoctorTextField(
              controller: _council,
              hint: 'e.g., MCI, KMC',
              prefixIcon: const Icon(Iconsax.building_3, size: 20),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter council name';
                }
                return null;
              },
            ),
            /// SizedBox.
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// DoctorLabel.
                      const DoctorLabel(text: 'Registration Number'),
                      /// SizedBox.
                      const SizedBox(height: 10),
                      DoctorTextField(
                        controller: _regNo,
                        hint: 'Enter registration number',
                        prefixIcon: const Icon(Iconsax.document_text, size: 20),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Required';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                /// SizedBox.
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// DoctorLabel.
                      const DoctorLabel(text: 'Registration Year'),
                      /// SizedBox.
                      const SizedBox(height: 10),
                      DoctorTextField(
                        controller: _regYear,
                        hint: 'e.g., 2015',
                        keyboardType: TextInputType.number,
                        prefixIcon: const Icon(Iconsax.calendar, size: 20),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Required';
                          }
                          final year = int.tryParse(value);
                          if (year == null || year < 1950 || year > DateTime.now().year) {
                            return 'Invalid year';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            /// SizedBox.
            const SizedBox(height: 20),
            /// DoctorLabel.
            const DoctorLabel(text: 'Total Experience (Years)'),
            /// SizedBox.
            const SizedBox(height: 10),
            DoctorTextField(
              controller: _totalExp,
              hint: 'e.g., 10',
              keyboardType: TextInputType.number,
              prefixIcon: const Icon(Iconsax.briefcase, size: 20),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter total experience';
                }
                final exp = int.tryParse(value);
                if (exp == null || exp < 0 || exp > 50) {
                  return 'Please enter valid experience';
                }
                return null;
              },
            ),
            /// SizedBox.
            const SizedBox(height: 20),
            /// DoctorLabel.
            const DoctorLabel(text: 'Registration Certificate'),
            /// SizedBox.
            const SizedBox(height: 10),
            DoctorPickerField(
              hint: 'Choose File',
              fileName: widget.data.doctorRegistrationCertificateFileName,
              onPick: _pickCertificate,
            ),
          ],
        ),
      ),
    );
  }
}
