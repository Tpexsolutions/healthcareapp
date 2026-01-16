// EditProfileScreen is the form used to update a user's profile details.
//
// This screen supports two different roles:
// - Patient: basic profile info (name, phone, gender, location, DOB)
// - Doctor: extended info (qualification, clinic address, identity docs, registration, timings)
//
// Data flow:
// - On open, it loads the current profile from backend and fills controllers
// - On save, it validates and calls the correct service update method
// - Some doctor documents become "locked" after first upload (buttons disabled)
//
// Note: This file intentionally contains a lot of fields because it mirrors the
// backend doctor/patient profile structure.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/services/doctor_service.dart';
import 'package:tpex_healthcare/services/patient_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

/// EditProfileScreen.
class EditProfileScreen extends StatefulWidget {
  // Initial values passed from ProfileScreen so the form feels instant.
  final String initialFullName;
  final String initialPhone;

  /// EditProfileScreen.
  const EditProfileScreen({
    super.key,
    required this.initialFullName,
    required this.initialPhone,
  });

  @override
  /// createState.
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

/// _EditProfileScreenState.
class _EditProfileScreenState extends State<EditProfileScreen> {
  // Form key used for validation.
  final _formKey = GlobalKey<FormState>();

  // Common controllers (used for both doctor and patient roles).
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  // Patient-only fields.
  final _genderController = TextEditingController();
  final _currentLocationController = TextEditingController();
  DateTime? _dob;

  // Doctor-only: qualification.
  final _highestDegreeController = TextEditingController();
  final _instituteNameController = TextEditingController();
  final _yearOfPassingController = TextEditingController();

  // Doctor-only: clinic address.
  final _clinicAddressController = TextEditingController();
  final _stateController = TextEditingController();
  final _cityController = TextEditingController();
  final _pinCodeController = TextEditingController();

  // Doctor-only: identity information.
  final _aadharNumberController = TextEditingController();
  String _secondaryIdType = 'Pan Card';
  final _secondaryIdNumberController = TextEditingController();

  final _aadharFrontFileNameController = TextEditingController();
  final _aadharBackFileNameController = TextEditingController();
  final _secondaryIdFileNameController = TextEditingController();
  final _registrationCertificateFileNameController = TextEditingController();

  // Newly selected files to upload (kept in memory until Save is pressed).
  Uint8List? _newAadharFrontBytes;
  String? _newAadharFrontFileName;
  Uint8List? _newAadharBackBytes;
  String? _newAadharBackFileName;
  Uint8List? _newSecondaryIdBytes;
  String? _newSecondaryIdFileName;

  Uint8List? _newRegistrationCertificateBytes;
  String? _newRegistrationCertificateFileName;

  // Doctor-only: registration/experience.
  final _councilNameController = TextEditingController();
  final _registrationNumberController = TextEditingController();
  final _registrationYearController = TextEditingController();
  final _totalExperienceController = TextEditingController();

  // Doctor-only: clinic timing / sessions.
  bool _setTimeForAllDays = true;
  bool _sessionOneEnabled = true;
  TimeOfDay? _sessionOneFrom;
  TimeOfDay? _sessionOneTo;
  bool _sessionTwoEnabled = true;
  TimeOfDay? _sessionTwoFrom;
  TimeOfDay? _sessionTwoTo;

  final PatientService _patientService = PatientService();
  final DoctorService _doctorService = DoctorService();

  bool _saving = false;
  bool _loading = true;
  String _role = 'patient';

  @override
  /// initState.
  void initState() {
    super.initState();
    // Prefill from ProfileScreen and then load the rest from backend.
    _fullNameController.text = widget.initialFullName;
    _phoneController.text = _normalizePhone(widget.initialPhone);
    _loadProfile();
  }

  @override
  /// dispose.
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _genderController.dispose();
    _currentLocationController.dispose();

    _highestDegreeController.dispose();
    _instituteNameController.dispose();
    _yearOfPassingController.dispose();
    _clinicAddressController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _pinCodeController.dispose();
    _aadharNumberController.dispose();
    _secondaryIdNumberController.dispose();
    _aadharFrontFileNameController.dispose();
    _aadharBackFileNameController.dispose();
    _secondaryIdFileNameController.dispose();
    _registrationCertificateFileNameController.dispose();
    _councilNameController.dispose();
    _registrationNumberController.dispose();
    _registrationYearController.dispose();
    _totalExperienceController.dispose();
    super.dispose();
  }

  /// _normalizePhone.
  String _normalizePhone(String value) {
    // Keep only digits and limit to last 10 digits.
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length <= 10) return digits;
    return digits.substring(digits.length - 10);
  }

  /// _parseHHmm.
  TimeOfDay? _parseHHmm(String? value) {
    // Backend stores timing fields in "HH:mm" (24-hour) format.
    // This helper converts that string into a TimeOfDay for the UI.
    final v = (value ?? '').trim();
    if (!RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(v)) return null;
    final parts = v.split(':');
    final hh = int.tryParse(parts[0]);
    final mm = int.tryParse(parts[1]);
    if (hh == null || mm == null) return null;
    /// TimeOfDay.
    return TimeOfDay(hour: hh, minute: mm);
  }

  /// _toHHmm.
  String? _toHHmm(TimeOfDay? t) {
    // Converts TimeOfDay back into "HH:mm" so it can be sent to the backend.
    if (t == null) return null;
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// _pickDob.
  Future<void> _pickDob() async {
    // Patient-only: date of birth picker.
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
            colorScheme: Theme.of(context).colorScheme.copyWith(primary: AppColors.primary),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked == null) return;
    setState(() => _dob = picked);
  }

  /// _pickTime.
  Future<void> _pickTime({
    required TimeOfDay? current,
    required ValueChanged<TimeOfDay> onSelected,
  }) async {
    // Doctor-only: time picker for session start/end times.
    final picked = await showTimePicker(
      context: context,
      initialTime: current ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked == null) return;
    onSelected(picked);
  }

  /// _pickRegistrationCertificatePdf.
  Future<void> _pickRegistrationCertificatePdf() async {
    // Doctor-only: selects a PDF to upload as registration certificate.
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.single;
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(
          content: Text('Unable to read selected file. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final name = (file.name).trim();
    if (!name.toLowerCase().endsWith('.pdf')) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(
          content: Text('Please select a PDF file.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _newRegistrationCertificateBytes = bytes;
      _newRegistrationCertificateFileName = name;
      _registrationCertificateFileNameController.text = name;
    });
  }

  /// _pickIdentityDoc.
  Future<void> _pickIdentityDoc({
    /// Function.
    required void Function(Uint8List bytes, String fileName) onPicked,
  }) async {
    // Doctor-only: selects either image or PDF documents for identity.
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.single;
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(
          content: Text('Unable to read selected file. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final name = (file.name).trim();
    if (name.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(
          content: Text('Invalid file selected.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    onPicked(bytes, name);
  }

  /// _loadProfile.
  Future<void> _loadProfile() async {
    // Loads current profile from backend and fills the text controllers.
    //
    // We detect the role from local storage and call the matching service.
    try {
      final role = await StorageService.getUserRole();
      final effectiveRole = (role == 'doctor') ? 'doctor' : 'patient';
      _role = effectiveRole;

      if (effectiveRole == 'doctor') {
        // Doctor profile has nested objects (qualification, identity, experience, timing, etc.).
        final res = await _doctorService.getMyDoctorProfile();
        final doctor = Map<String, dynamic>.from(res['doctor'] as Map);
        final qualification = Map<String, dynamic>.from((doctor['qualification'] ?? {}) as Map);
        final clinicAddress = Map<String, dynamic>.from((doctor['clinicAddress'] ?? {}) as Map);
        final identity = Map<String, dynamic>.from((doctor['identity'] ?? {}) as Map);
        final experience = Map<String, dynamic>.from((doctor['experience'] ?? {}) as Map);
        final timing = Map<String, dynamic>.from((doctor['timing'] ?? {}) as Map);

        _fullNameController.text = (doctor['fullName'] ?? '').toString();
        _phoneController.text = _normalizePhone((doctor['phone'] ?? '').toString());
        _emailController.text = (doctor['email'] ?? '').toString();

        _highestDegreeController.text = (qualification['highestDegree'] ?? '').toString();
        _instituteNameController.text = (qualification['instituteName'] ?? '').toString();
        _yearOfPassingController.text = (qualification['yearOfPassing'] ?? '').toString();

        _clinicAddressController.text = (clinicAddress['clinicAddress'] ?? '').toString();
        _stateController.text = (clinicAddress['state'] ?? '').toString();
        _cityController.text = (clinicAddress['city'] ?? '').toString();
        _pinCodeController.text = (clinicAddress['pinCode'] ?? '').toString();

        _aadharNumberController.text = (identity['aadharNumber'] ?? '').toString();
        _secondaryIdType = (identity['secondaryIdType'] ?? 'Pan Card').toString();
        _secondaryIdNumberController.text = (identity['secondaryIdNumber'] ?? '').toString();

        _aadharFrontFileNameController.text = (identity['aadharFrontFileName'] ?? '').toString();
        _aadharBackFileNameController.text = (identity['aadharBackFileName'] ?? '').toString();
        _secondaryIdFileNameController.text = (identity['secondaryIdFileName'] ?? '').toString();

        _councilNameController.text = (experience['councilName'] ?? '').toString();
        _registrationNumberController.text = (experience['registrationNumber'] ?? '').toString();
        _registrationYearController.text = (experience['registrationYear'] ?? '').toString();
        _totalExperienceController.text = (experience['totalExperience'] ?? '').toString();
        _registrationCertificateFileNameController.text =
            (experience['doctorRegistrationCertificateFileName'] ?? '').toString();

        _setTimeForAllDays = timing['setTimeForAllDays'] == true;
        _sessionOneEnabled = timing['sessionOneEnabled'] == true;
        _sessionTwoEnabled = timing['sessionTwoEnabled'] == true;
        _sessionOneFrom = _parseHHmm(timing['sessionOneFrom']?.toString());
        _sessionOneTo = _parseHHmm(timing['sessionOneTo']?.toString());
        _sessionTwoFrom = _parseHHmm(timing['sessionTwoFrom']?.toString());
        _sessionTwoTo = _parseHHmm(timing['sessionTwoTo']?.toString());
      } else {
        // Patient profile is simpler.
        final res = await _patientService.getMyPatientProfile();
        final patient = Map<String, dynamic>.from(res['patient'] as Map);
        _fullNameController.text = (patient['fullName'] ?? '').toString();
        _phoneController.text = _normalizePhone((patient['phone'] ?? '').toString());
        _emailController.text = (patient['email'] ?? '').toString();
        _genderController.text = (patient['gender'] ?? '').toString();
        _currentLocationController.text = (patient['currentLocation'] ?? '').toString();
        final dobVal = patient['dob'];
        if (dobVal != null) {
          _dob = DateTime.tryParse(dobVal.toString());
        }
      }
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
        setState(() => _loading = false);
      }
    }
  }

  /// _save.
  Future<void> _save() async {
    // Validates the form and submits to backend.
    //
    // For doctors, this may involve multiple API calls:
    // - profile fields update
    // - identity documents upload (optional)
    // - registration certificate upload (optional)
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);

    try {
      final fullName = _fullNameController.text.trim();
      final phone = _phoneController.text.trim();

      if (_role == 'doctor') {
        // Doctor: additional numeric validations.
        final yearOfPassing = int.tryParse(_yearOfPassingController.text.trim());
        final registrationYear = int.tryParse(_registrationYearController.text.trim());
        final totalExperience = int.tryParse(_totalExperienceController.text.trim());

        if (yearOfPassing == null || registrationYear == null || totalExperience == null) {
          /// Exception.
          throw Exception('Please enter valid numeric values');
        }

        if (_sessionOneEnabled && (_sessionOneFrom == null || _sessionOneTo == null)) {
          /// Exception.
          throw Exception('Please select morning session times');
        }
        if (_sessionTwoEnabled && (_sessionTwoFrom == null || _sessionTwoTo == null)) {
          /// Exception.
          throw Exception('Please select evening session times');
        }
        if (!_sessionOneEnabled && !_sessionTwoEnabled) {
          /// Exception.
          throw Exception('At least one session must be enabled');
        }

        await _doctorService.updateMyDoctorProfile(
          // Main doctor fields.
          fullName: fullName,
          phone: phone,
          highestDegree: _highestDegreeController.text.trim(),
          instituteName: _instituteNameController.text.trim(),
          yearOfPassing: yearOfPassing,
          clinicAddress: _clinicAddressController.text.trim(),
          state: _stateController.text.trim(),
          city: _cityController.text.trim(),
          pinCode: _pinCodeController.text.trim(),
          aadharNumber: _aadharNumberController.text.trim(),
          secondaryIdType: _secondaryIdType.trim(),
          secondaryIdNumber: _secondaryIdNumberController.text.trim(),
          councilName: _councilNameController.text.trim(),
          registrationNumber: _registrationNumberController.text.trim(),
          registrationYear: registrationYear,
          totalExperience: totalExperience,
          setTimeForAllDays: _setTimeForAllDays,
          sessionOneEnabled: _sessionOneEnabled,
          sessionOneFrom: _sessionOneEnabled ? _toHHmm(_sessionOneFrom) : null,
          sessionOneTo: _sessionOneEnabled ? _toHHmm(_sessionOneTo) : null,
          sessionTwoEnabled: _sessionTwoEnabled,
          sessionTwoFrom: _sessionTwoEnabled ? _toHHmm(_sessionTwoFrom) : null,
          sessionTwoTo: _sessionTwoEnabled ? _toHHmm(_sessionTwoTo) : null,
        );

        final shouldUploadIdentityDocs =
            (_newAadharFrontBytes != null && _newAadharFrontFileName != null) ||
            (_newAadharBackBytes != null && _newAadharBackFileName != null) ||
            (_newSecondaryIdBytes != null && _newSecondaryIdFileName != null);

        if (shouldUploadIdentityDocs) {
          // Upload identity documents if the user selected new files.
          await _doctorService.updateMyDoctorIdentityDocuments(
            aadharFrontBytes: _newAadharFrontBytes,
            aadharFrontFileName: _newAadharFrontFileName,
            aadharBackBytes: _newAadharBackBytes,
            aadharBackFileName: _newAadharBackFileName,
            secondaryIdBytes: _newSecondaryIdBytes,
            secondaryIdFileName: _newSecondaryIdFileName,
          );
          _newAadharFrontBytes = null;
          _newAadharFrontFileName = null;
          _newAadharBackBytes = null;
          _newAadharBackFileName = null;
          _newSecondaryIdBytes = null;
          _newSecondaryIdFileName = null;
        }

        final pdfBytes = _newRegistrationCertificateBytes;
        final pdfName = _newRegistrationCertificateFileName;
        if (pdfBytes != null && pdfName != null) {
          // Upload registration certificate if selected.
          await _doctorService.updateMyDoctorRegistrationCertificate(
            bytes: pdfBytes,
            fileName: pdfName,
          );
          _newRegistrationCertificateBytes = null;
          _newRegistrationCertificateFileName = null;
        }
      } else {
        // Patient: ensure DOB is selected and update patient profile.
        final dob = _dob;
        if (dob == null) {
          /// Exception.
          throw Exception('Please select date of birth');
        }
        await _patientService.updateMyPatientProfile(
          fullName: fullName,
          phone: phone,
          gender: _genderController.text.trim(),
          dob: dob,
          currentLocation: _currentLocationController.text.trim(),
        );
      }

      if (!mounted) return;
      Navigator.pop(context, true);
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
        setState(() => _saving = false);
      }
    }
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // "Locked" means the backend already has a stored file name.
    // In this app, that disables the "Change" buttons to prevent editing docs.
    final aadharFrontLocked = _aadharFrontFileNameController.text.trim().isNotEmpty;
    final aadharBackLocked = _aadharBackFileNameController.text.trim().isNotEmpty;
    final secondaryIdLocked = _secondaryIdFileNameController.text.trim().isNotEmpty;
    final registrationCertLocked = _registrationCertificateFileNameController.text.trim().isNotEmpty;

    if (_loading) {
      // Initial loading state while fetching the profile.
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    /// Scaffold.
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        /// SizedBox.
                        const SizedBox(height: 10),
                        // Common fields (name, phone, email).
                        TextFormField(
                          controller: _fullNameController,
                          decoration: InputDecoration(
                            labelText: 'Full Name',
                            labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: AppColors.outline),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: theme.colorScheme.primary),
                            ),
                          ),
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            final v = (value ?? '').trim();
                            if (v.isEmpty) return 'Full name is required';
                            return null;
                          },
                        ),
                        /// SizedBox.
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _phoneController,
                          decoration: InputDecoration(
                            labelText: 'Phone',
                            labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: AppColors.outline),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: theme.colorScheme.primary),
                            ),
                          ),
                          keyboardType: TextInputType.phone,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (value) {
                            final v = (value ?? '').trim();
                            if (v.isEmpty) return 'Phone is required';
                            if (v.length != 10) return 'Enter 10-digit phone number';
                            return null;
                          },
                        ),
                        /// SizedBox.
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _emailController,
                          readOnly: true,
                          decoration: InputDecoration(
                            labelText: 'Email',
                            labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: AppColors.outline),
                            ),
                          ),
                        ),
                        /// SizedBox.
                        const SizedBox(height: 14),
                        if (_role == 'patient') ...[
                          // Patient-only fields.
                          TextFormField(
                            controller: _currentLocationController,
                            decoration: InputDecoration(
                              labelText: 'Current Location',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: theme.colorScheme.primary),
                              ),
                            ),
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Current location is required';
                              return null;
                            },
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            initialValue:
                                _genderController.text.trim().isEmpty ? null : _genderController.text.trim(),
                            decoration: InputDecoration(
                              labelText: 'Gender',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: theme.colorScheme.primary),
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'Male', child: Text('Male')),
                              DropdownMenuItem(value: 'Female', child: Text('Female')),
                              DropdownMenuItem(value: 'Other', child: Text('Other')),
                            ],
                            onChanged: (value) {
                              _genderController.text = value ?? '';
                            },
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Please select gender';
                              return null;
                            },
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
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
                                  color: _dob == null ? AppColors.outline : theme.colorScheme.primary,
                                  width: _dob == null ? 1 : 1.5,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _dob == null
                                          ? 'Select date of birth'
                                          : DateFormat('MMM dd, yyyy').format(_dob!),
                                      style: theme.textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: _dob == null ? AppColors.textTertiary : AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.calendar_month,
                                    color: _dob == null ? AppColors.textTertiary : theme.colorScheme.primary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ] else ...[
                          // Doctor-only fields (qualification, address, identity, registration, timing).
                          TextFormField(
                            controller: _highestDegreeController,
                            decoration: InputDecoration(
                              labelText: 'Highest Degree',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: theme.colorScheme.primary),
                              ),
                            ),
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Required';
                              return null;
                            },
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _instituteNameController,
                            decoration: InputDecoration(
                              labelText: 'Institute Name',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: theme.colorScheme.primary),
                              ),
                            ),
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Required';
                              return null;
                            },
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _yearOfPassingController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                            decoration: InputDecoration(
                              labelText: 'Year Of Passing',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: theme.colorScheme.primary),
                              ),
                            ),
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Required';
                              final year = int.tryParse(v);
                              if (year == null || year < 1950 || year > DateTime.now().year) return 'Invalid year';
                              return null;
                            },
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _clinicAddressController,
                            maxLines: 2,
                            decoration: InputDecoration(
                              labelText: 'Clinic Address',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: theme.colorScheme.primary),
                              ),
                            ),
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Required';
                              return null;
                            },
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _stateController,
                            decoration: InputDecoration(
                              labelText: 'State',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: theme.colorScheme.primary),
                              ),
                            ),
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Required';
                              return null;
                            },
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _cityController,
                            decoration: InputDecoration(
                              labelText: 'City',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: theme.colorScheme.primary),
                              ),
                            ),
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Required';
                              return null;
                            },
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _pinCodeController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                            decoration: InputDecoration(
                              labelText: 'Pin Code',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: theme.colorScheme.primary),
                              ),
                            ),
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Required';
                              if (v.length != 6) return 'Invalid pin code';
                              return null;
                            },
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _aadharNumberController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(12)],
                            decoration: InputDecoration(
                              labelText: 'Aadhar Number',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: theme.colorScheme.primary),
                              ),
                            ),
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Required';
                              if (v.length != 12) return 'Invalid aadhar';
                              return null;
                            },
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            initialValue: _secondaryIdType,
                            decoration: InputDecoration(
                              labelText: 'Secondary ID Type',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: theme.colorScheme.primary),
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'Pan Card', child: Text('Pan Card')),
                              DropdownMenuItem(value: 'Driving License', child: Text('Driving License')),
                              DropdownMenuItem(value: 'Voter ID', child: Text('Voter ID')),
                            ],
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() => _secondaryIdType = value);
                            },
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _secondaryIdNumberController,
                            decoration: InputDecoration(
                              labelText: 'Secondary ID Number',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: theme.colorScheme.primary),
                              ),
                            ),
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Required';
                              return null;
                            },
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _aadharFrontFileNameController,
                            readOnly: true,
                            decoration: InputDecoration(
                              labelText: 'Aadhar Front File',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                            ),
                          ),
                          /// SizedBox.
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: OutlinedButton(
                              // When locked, the change button is disabled.
                              onPressed: aadharFrontLocked
                                  ? null
                                  : () => _pickIdentityDoc(
                                        onPicked: (bytes, name) {
                                          setState(() {
                                            _newAadharFrontBytes = bytes;
                                            _newAadharFrontFileName = name;
                                            _aadharFrontFileNameController.text = name;
                                          });
                                        },
                                      ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: theme.colorScheme.primary),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: Text(
                                'Change Aadhar Front',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _aadharBackFileNameController,
                            readOnly: true,
                            decoration: InputDecoration(
                              labelText: 'Aadhar Back File',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                            ),
                          ),
                          /// SizedBox.
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: OutlinedButton(
                              // When locked, the change button is disabled.
                              onPressed: aadharBackLocked
                                  ? null
                                  : () => _pickIdentityDoc(
                                        onPicked: (bytes, name) {
                                          setState(() {
                                            _newAadharBackBytes = bytes;
                                            _newAadharBackFileName = name;
                                            _aadharBackFileNameController.text = name;
                                          });
                                        },
                                      ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: theme.colorScheme.primary),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: Text(
                                'Change Aadhar Back',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _secondaryIdFileNameController,
                            readOnly: true,
                            decoration: InputDecoration(
                              labelText: 'Secondary ID File',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                            ),
                          ),
                          /// SizedBox.
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: OutlinedButton(
                              // When locked, the change button is disabled.
                              onPressed: secondaryIdLocked
                                  ? null
                                  : () => _pickIdentityDoc(
                                        onPicked: (bytes, name) {
                                          setState(() {
                                            _newSecondaryIdBytes = bytes;
                                            _newSecondaryIdFileName = name;
                                            _secondaryIdFileNameController.text = name;
                                          });
                                        },
                                      ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: theme.colorScheme.primary),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: Text(
                                'Change Secondary ID',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _councilNameController,
                            decoration: InputDecoration(
                              labelText: 'Medical Council Name',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: theme.colorScheme.primary),
                              ),
                            ),
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Required';
                              return null;
                            },
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _registrationNumberController,
                            decoration: InputDecoration(
                              labelText: 'Registration Number',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: theme.colorScheme.primary),
                              ),
                            ),
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Required';
                              return null;
                            },
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _registrationYearController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                            decoration: InputDecoration(
                              labelText: 'Registration Year',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: theme.colorScheme.primary),
                              ),
                            ),
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Required';
                              final year = int.tryParse(v);
                              if (year == null || year < 1950 || year > DateTime.now().year) return 'Invalid year';
                              return null;
                            },
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _totalExperienceController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
                            decoration: InputDecoration(
                              labelText: 'Total Experience (Years)',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: theme.colorScheme.primary),
                              ),
                            ),
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Required';
                              final exp = int.tryParse(v);
                              if (exp == null || exp < 0 || exp > 50) return 'Invalid experience';
                              return null;
                            },
                          ),
                          /// SizedBox.
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _registrationCertificateFileNameController,
                            readOnly: true,
                            decoration: InputDecoration(
                              labelText: 'Registration Certificate File',
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.outline),
                              ),
                            ),
                          ),
                          /// SizedBox.
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: OutlinedButton(
                              // When locked, the change button is disabled.
                              onPressed: registrationCertLocked ? null : _pickRegistrationCertificatePdf,
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: theme.colorScheme.primary),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: Text(
                                'Change Registration Certificate ',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          /// SizedBox.
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Expanded(
                                child: SwitchListTile.adaptive(
                                  value: _sessionOneEnabled,
                                  onChanged: (v) => setState(() => _sessionOneEnabled = v),
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    'Morning Session',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          /// SizedBox.
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  // Start time for morning session.
                                  onTap: _sessionOneEnabled
                                      ? () => _pickTime(
                                            current: _sessionOneFrom,
                                            onSelected: (t) => setState(() => _sessionOneFrom = t),
                                          )
                                      : null,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    height: 48,
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    decoration: BoxDecoration(
                                      color: _sessionOneEnabled ? Colors.white : AppColors.surfaceVariant,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _sessionOneEnabled ? theme.colorScheme.primary : AppColors.outline,
                                        width: _sessionOneEnabled ? 1.5 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _sessionOneFrom == null ? '--:--' : _sessionOneFrom!.format(context),
                                            style: theme.textTheme.bodyLarge?.copyWith(
                                              color: _sessionOneEnabled ? AppColors.textPrimary : AppColors.textTertiary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.access_time,
                                          size: 18,
                                          color: _sessionOneEnabled ? theme.colorScheme.primary : AppColors.textTertiary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              /// SizedBox.
                              const SizedBox(width: 12),
                              Expanded(
                                child: InkWell(
                                  // End time for morning session.
                                  onTap: _sessionOneEnabled
                                      ? () => _pickTime(
                                            current: _sessionOneTo,
                                            onSelected: (t) => setState(() => _sessionOneTo = t),
                                          )
                                      : null,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    height: 48,
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    decoration: BoxDecoration(
                                      color: _sessionOneEnabled ? Colors.white : AppColors.surfaceVariant,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _sessionOneEnabled ? theme.colorScheme.primary : AppColors.outline,
                                        width: _sessionOneEnabled ? 1.5 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _sessionOneTo == null ? '--:--' : _sessionOneTo!.format(context),
                                            style: theme.textTheme.bodyLarge?.copyWith(
                                              color: _sessionOneEnabled ? AppColors.textPrimary : AppColors.textTertiary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.access_time,
                                          size: 18,
                                          color: _sessionOneEnabled ? theme.colorScheme.primary : AppColors.textTertiary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          /// SizedBox.
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Expanded(
                                child: SwitchListTile.adaptive(
                                  value: _sessionTwoEnabled,
                                  onChanged: (v) => setState(() => _sessionTwoEnabled = v),
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    'Evening Session',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          /// SizedBox.
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  // Start time for evening session.
                                  onTap: _sessionTwoEnabled
                                      ? () => _pickTime(
                                            current: _sessionTwoFrom,
                                            onSelected: (t) => setState(() => _sessionTwoFrom = t),
                                          )
                                      : null,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    height: 48,
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    decoration: BoxDecoration(
                                      color: _sessionTwoEnabled ? Colors.white : AppColors.surfaceVariant,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _sessionTwoEnabled ? theme.colorScheme.primary : AppColors.outline,
                                        width: _sessionTwoEnabled ? 1.5 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _sessionTwoFrom == null ? '--:--' : _sessionTwoFrom!.format(context),
                                            style: theme.textTheme.bodyLarge?.copyWith(
                                              color: _sessionTwoEnabled ? AppColors.textPrimary : AppColors.textTertiary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.access_time,
                                          size: 18,
                                          color: _sessionTwoEnabled ? theme.colorScheme.primary : AppColors.textTertiary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              /// SizedBox.
                              const SizedBox(width: 12),
                              Expanded(
                                child: InkWell(
                                  // End time for evening session.
                                  onTap: _sessionTwoEnabled
                                      ? () => _pickTime(
                                            current: _sessionTwoTo,
                                            onSelected: (t) => setState(() => _sessionTwoTo = t),
                                          )
                                      : null,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    height: 48,
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    decoration: BoxDecoration(
                                      color: _sessionTwoEnabled ? Colors.white : AppColors.surfaceVariant,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _sessionTwoEnabled ? theme.colorScheme.primary : AppColors.outline,
                                        width: _sessionTwoEnabled ? 1.5 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _sessionTwoTo == null ? '--:--' : _sessionTwoTo!.format(context),
                                            style: theme.textTheme.bodyLarge?.copyWith(
                                              color: _sessionTwoEnabled ? AppColors.textPrimary : AppColors.textTertiary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.access_time,
                                          size: 18,
                                          color: _sessionTwoEnabled ? theme.colorScheme.primary : AppColors.textTertiary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        /// SizedBox.
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    // Save calls _save(), which validates and submits to backend.
                    onPressed: _saving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Save',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
