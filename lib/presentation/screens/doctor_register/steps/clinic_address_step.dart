/// lib\presentation\screens\doctor_register\steps\clinic_address_step.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/doctor_register_data.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/doctor_register_widgets.dart';

// clinic_address_step.dart
//
// Step 2 of the doctor registration flow.
//
// This step collects the doctor's clinic address so patients can see
// where the doctor is available for in-person consultations.
//
// On Next, the form is validated and values are saved into DoctorRegisterData.
class ClinicAddressStep extends StatefulWidget {
  final DoctorRegisterData data;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final int currentStep;
  final int totalSteps;

  /// ClinicAddressStep.
  const ClinicAddressStep({
    super.key,
    required this.data,
    required this.onBack,
    required this.onNext,
    this.currentStep = 2,
    this.totalSteps = 5,
  });

  @override
  /// createState.
  State<ClinicAddressStep> createState() => _ClinicAddressStepState();
}

/// _ClinicAddressStepState.
class _ClinicAddressStepState extends State<ClinicAddressStep> {
  // Form validation key for this step.
  final _formKey = GlobalKey<FormState>();

  // Controllers are initialized from DoctorRegisterData so values persist
  // when the user goes back/forward between steps.
  late final TextEditingController _address;
  late final TextEditingController _state;
  late final TextEditingController _city;
  late final TextEditingController _pin;

  @override
  /// initState.
  void initState() {
    super.initState();
    // Prefill UI fields from shared step data.
    _address = TextEditingController(text: widget.data.clinicAddress);
    _state = TextEditingController(text: widget.data.state);
    _city = TextEditingController(text: widget.data.city);
    _pin = TextEditingController(text: widget.data.pinCode);
  }

  @override
  /// dispose.
  void dispose() {
    _address.dispose();
    _state.dispose();
    _city.dispose();
    _pin.dispose();
    super.dispose();
  }

  /// _submit.
  void _submit() {
    // Validate inputs, save into shared data, then move to the next step.
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;

    widget.data.clinicAddress = _address.text.trim();
    widget.data.state = _state.text.trim();
    widget.data.city = _city.text.trim();
    widget.data.pinCode = _pin.text.trim();

    widget.onNext();
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    // DoctorRegisterScaffold provides the common layout and Next button.
    return DoctorRegisterScaffold(
      title: 'Clinic Address',
      subtitle: 'Please fill your clinic address details',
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
            const DoctorLabel(text: 'Clinic Address'),
            /// SizedBox.
            const SizedBox(height: 10),
            DoctorTextField(
              controller: _address,
              hint: 'Enter your clinic address',
              maxLines: 3,
              prefixIcon: const Icon(Iconsax.location, size: 20),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter clinic address';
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
                      const DoctorLabel(text: 'State'),
                      /// SizedBox.
                      const SizedBox(height: 10),
                      DoctorTextField(
                        controller: _state,
                        hint: 'e.g., Karnataka',
                        prefixIcon: const Icon(Iconsax.map, size: 20),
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
                      const DoctorLabel(text: 'City'),
                      /// SizedBox.
                      const SizedBox(height: 10),
                      DoctorTextField(
                        controller: _city,
                        hint: 'e.g., Bangalore',
                        prefixIcon: const Icon(Iconsax.buildings, size: 20),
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
            const DoctorLabel(text: 'Pin Code'),
            /// SizedBox.
            const SizedBox(height: 10),
            DoctorTextField(
              controller: _pin,
              hint: 'e.g., 560001',
              keyboardType: TextInputType.number,
              prefixIcon: const Icon(Iconsax.code, size: 20),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter pincode';
                }
                if (value.length != 6) {
                  return 'Pincode must be 6 digits';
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
