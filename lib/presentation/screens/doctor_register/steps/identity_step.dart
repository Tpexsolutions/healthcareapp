/// lib\presentation\screens\doctor_register\steps\identity_step.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/doctor_register_data.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/doctor_register_widgets.dart';

// identity_step.dart
//
// Step 3 of the doctor registration flow.
//
// This step collects identity details and uploads supporting documents:
// - Aadhar number + front/back document
// - Secondary ID type + number + document
//
// File picking notes:
// - On web, we usually get file bytes
// - On mobile/desktop, we can often use a local file path
// The shared DoctorRegisterData stores both so the final multipart request
// can attach files correctly on all platforms.
class IdentityStep extends StatefulWidget {
  final DoctorRegisterData data;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final int currentStep;
  final int totalSteps;

  /// IdentityStep.
  const IdentityStep({
    super.key,
    required this.data,
    required this.onBack,
    required this.onNext,
    this.currentStep = 3,
    this.totalSteps = 5,
  });

  @override
  /// createState.
  State<IdentityStep> createState() => _IdentityStepState();
}

/// _IdentityStepState.
class _IdentityStepState extends State<IdentityStep> {
  // Form validation key for this step.
  final _formKey = GlobalKey<FormState>();

  // Controllers for text inputs. File fields are stored directly in DoctorRegisterData.
  late final TextEditingController _aadhar;
  late final TextEditingController _secondaryIdNumber;

  @override
  /// initState.
  void initState() {
    super.initState();
    _aadhar = TextEditingController(text: widget.data.aadharNumber);
    _secondaryIdNumber = TextEditingController(text: widget.data.secondaryIdNumber);
  }

  @override
  /// dispose.
  void dispose() {
    _aadhar.dispose();
    _secondaryIdNumber.dispose();
    super.dispose();
  }

  /// _pickAadharFront.
  Future<void> _pickAadharFront() async {
    // Pick the Aadhar front-side file and store it in DoctorRegisterData.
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
      widget.data.aadharFrontFileName = file.name;
      widget.data.aadharFrontFilePath = selectedPath ?? '';
      widget.data.aadharFrontBytes = file.bytes;
    });
  }

  /// _pickAadharBack.
  Future<void> _pickAadharBack() async {
    // Pick the Aadhar back-side file and store it in DoctorRegisterData.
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
      widget.data.aadharBackFileName = file.name;
      widget.data.aadharBackFilePath = selectedPath ?? '';
      widget.data.aadharBackBytes = file.bytes;
    });
  }

  /// _pickSecondaryId.
  Future<void> _pickSecondaryId() async {
    // Pick the secondary ID file and store it in DoctorRegisterData.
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
      widget.data.secondaryIdFileName = file.name;
      widget.data.secondaryIdFilePath = selectedPath ?? '';
      widget.data.secondaryIdBytes = file.bytes;
    });
  }

  /// _submit.
  void _submit() {
    // Validate inputs, save into shared data, then move to the next step.
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;

    widget.data.aadharNumber = _aadhar.text.trim();
    widget.data.secondaryIdNumber = _secondaryIdNumber.text.trim();

    widget.onNext();
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    // Next button is enabled only when all required documents are selected.
    return DoctorRegisterScaffold(
      title: 'Identity Details',
      subtitle: 'Please fill your identification details',
      onBack: widget.onBack,
      onNext: _submit,
      backLabel: 'Back',
      nextLabel: 'Next',
      currentStep: widget.currentStep,
      totalSteps: widget.totalSteps,
      isNextEnabled: widget.data.aadharFrontFileName.isNotEmpty &&
          widget.data.aadharBackFileName.isNotEmpty &&
          widget.data.secondaryIdFileName.isNotEmpty,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// DoctorLabel.
            const DoctorLabel(text: 'Aadhar Number'),
            /// SizedBox.
            const SizedBox(height: 10),
            DoctorTextField(
              controller: _aadhar,
              hint: 'Enter your 12-digit Aadhar number',
              keyboardType: TextInputType.number,
              prefixIcon: const Icon(Iconsax.card, size: 20),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(12),
              ],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter Aadhar number';
                }
                if (value.length != 12) {
                  return 'Aadhar number must be 12 digits';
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
                      const DoctorLabel(text: 'Aadhar Front Side'),
                      /// SizedBox.
                      const SizedBox(height: 10),
                      DoctorPickerField(
                        hint: 'Choose File',
                        fileName: widget.data.aadharFrontFileName,
                        onPick: _pickAadharFront,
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
                      const DoctorLabel(text: 'Aadhar Back Side'),
                      /// SizedBox.
                      const SizedBox(height: 10),
                      DoctorPickerField(
                        hint: 'Choose File',
                        fileName: widget.data.aadharBackFileName,
                        onPick: _pickAadharBack,
                      ),
                    ],
                  ),
                ),
              ],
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
                      const DoctorLabel(text: 'Secondary ID Type'),
                      /// SizedBox.
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: widget.data.secondaryIdType,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: AppColors.outline),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: AppColors.primary, width: 1.5),
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Pan Card', child: Text('Pan Card')),
                          DropdownMenuItem(value: 'Driving License', child: Text('Driving License')),
                          DropdownMenuItem(value: 'Voter ID', child: Text('Voter ID')),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => widget.data.secondaryIdType = value);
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
                      const DoctorLabel(text: 'Secondary ID Number'),
                      /// SizedBox.
                      const SizedBox(height: 10),
                      DoctorTextField(
                        controller: _secondaryIdNumber,
                        hint: 'Enter ID number',
                        prefixIcon: const Icon(Iconsax.card_edit, size: 20),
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
              ],
            ),
            /// SizedBox.
            const SizedBox(height: 20),
            /// DoctorLabel.
            const DoctorLabel(text: 'Upload Secondary ID'),
            /// SizedBox.
            const SizedBox(height: 10),
            DoctorPickerField(
              hint: 'Choose File',
              fileName: widget.data.secondaryIdFileName,
              onPick: _pickSecondaryId,
            ),
          ],
        ),
      ),
    );
  }
}
