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
import 'package:tpex_healthcare/core/constants/doctor_specialties.dart';
import 'package:tpex_healthcare/services/doctor_service.dart';
import 'package:tpex_healthcare/services/patient_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';
import 'package:tpex_healthcare/services/user_service.dart';

class _NoScrollbarScrollBehavior extends MaterialScrollBehavior {
  const _NoScrollbarScrollBehavior();

  @override
  Widget buildScrollbar(BuildContext context, Widget child, ScrollableDetails details) {
    return child;
  }
}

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

  Uint8List? _profilePhotoBytes;
  bool _uploadingPhoto = false;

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

  String? _selectedSpecialty;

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
  int _appointmentDuration = 30;

  final PatientService _patientService = PatientService();
  final DoctorService _doctorService = DoctorService();
  final UserService _userService = UserService();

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

  Future<void> _pickAndUploadProfilePhoto() async {
    if (_uploadingPhoto) return;

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.single;
    final bytes = file.bytes;
    final fileName = (file.name).trim();

    if (bytes == null || bytes.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to read selected image. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _uploadingPhoto = true);
    try {
      final res = await _userService.updateMyProfilePhoto(bytes: bytes, fileName: fileName);
      final user = (res['user'] as Map?)?.cast<String, dynamic>();
      final photo = (user?['profilePhoto'] as Map?)?.cast<String, dynamic>();
      final fileId = (photo?['fileId'] ?? '').toString().trim();

      Uint8List resolvedBytes = Uint8List.fromList(bytes);
      if (fileId.isNotEmpty) {
        resolvedBytes = await _userService.downloadFileBytes(fileId);
      }

      if (!mounted) return;
      setState(() {
        _profilePhotoBytes = resolvedBytes;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo updated'), backgroundColor: Colors.green),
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
        setState(() => _uploadingPhoto = false);
      }
    }
  }

  /// _loadProfile.
  Future<void> _loadProfile() async {
    // Loads current profile from backend and fills the text controllers.
    //
    // We detect the role from local storage and call the matching service.
    Uint8List? resolvedPhotoBytes;

    try {

      try {
        final resUser = await _userService.getMyUser();
        final user = (resUser['user'] as Map?)?.cast<String, dynamic>();
        final photo = (user?['profilePhoto'] as Map?)?.cast<String, dynamic>();
        final fileId = (photo?['fileId'] ?? '').toString().trim();
        if (fileId.isNotEmpty) {
          resolvedPhotoBytes = await _userService.downloadFileBytes(fileId);
        }
      } catch (_) {
        // Ignore.
      }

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

        final specialty = (doctor['specialty'] ?? '').toString().trim();
        _selectedSpecialty = specialty.isEmpty ? null : specialty;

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
        _appointmentDuration = ((timing['appointmentDuration'] as num?) ?? 30).toInt();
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
        setState(() {
          _loading = false;
          _profilePhotoBytes = resolvedPhotoBytes;
        });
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

        final specialty = (_selectedSpecialty ?? '').trim();
        if (specialty.isEmpty) {
          throw Exception('Please select specialization');
        }

        if (yearOfPassing == null || registrationYear == null || totalExperience == null) {
          /// Exception.
          throw Exception('Please enter valid numeric values');
        }

        await _doctorService.updateMyDoctorProfile(
          // Main doctor fields.
          fullName: fullName,
          phone: phone,
          specialty: specialty,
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
          appointmentDuration: _appointmentDuration,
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
                  child: ScrollConfiguration(
                    behavior: const _NoScrollbarScrollBehavior(),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                        /// SizedBox.
                        const SizedBox(height: 10),
                        Center(
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 72,
                                backgroundColor: AppColors.surfaceVariant,
                                backgroundImage:
                                    _profilePhotoBytes == null ? null : MemoryImage(_profilePhotoBytes!),
                                child: _profilePhotoBytes != null
                                    ? null
                                    : Icon(
                                        Icons.person,
                                        size: 56,
                                        color: AppColors.textTertiary,
                                      ),
                              ),
                              Positioned(
                                right: 2,
                                bottom: 2,
                                child: Material(
                                  color: Colors.transparent,
                                  shape: const CircleBorder(),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: _pickAndUploadProfilePhoto,
                                    customBorder: const CircleBorder(),
                                    child: Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: _uploadingPhoto
                                            ? const SizedBox(
                                                width: 18,
                                                height: 18,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                                ),
                                              )
                                            : const Icon(
                                                Icons.edit,
                                                size: 18,
                                                color: Colors.white,
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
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
                          DropdownButtonFormField<String>(
                            value: _selectedSpecialty,
                            decoration: InputDecoration(
                              labelText: 'Specialization',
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
                              final v = (value ?? '').trim();
                              if (v.isEmpty) return 'Required';
                              return null;
                            },
                          ),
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
                          const SizedBox(height: 0),
                          const SizedBox.shrink(),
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
                          const SizedBox(height: 0),
                          const SizedBox.shrink(),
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
                          const SizedBox(height: 0),
                          const SizedBox.shrink(),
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
                          const SizedBox(height: 0),
                          // When locked, the change button is disabled.
                          const SizedBox.shrink(),
                        ],
                        /// SizedBox.
                        const SizedBox(height: 20),
                        ],
                      ),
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
