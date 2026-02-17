/// lib\presentation\screens\doctor\doctor_detail_screen.dart
///
/// Auto-generated documentation comments.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/domain/entities/appointment_entity.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';
import 'package:tpex_healthcare/presentation/blocs/appointment/appointment_bloc.dart';
import 'package:tpex_healthcare/presentation/screens/appointment/booking_success_screen.dart';
import 'package:tpex_healthcare/services/appointment_service.dart';
import 'package:tpex_healthcare/services/doctor_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

// DoctorDetailScreen shows the details of a selected doctor and allows booking.
//
// Features:
// - Shows doctor information
// - Lets user select date + available time slot
// - Lets user choose reason and consultation type
// - Prevents a doctor account from booking an appointment with themselves
// - Confirms booking via AppointmentService and shows BookingSuccessScreen
class DoctorDetailScreen extends StatefulWidget {
  final DoctorEntity doctor;
  
  /// DoctorDetailScreen.
  const DoctorDetailScreen({
    super.key,
    required this.doctor,
  });

  @override
  /// createState.
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

/// _DoctorDetailScreenState.
class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  // User selections.
  DateTime? _selectedDate;
  String? _selectedTimeSlot;
  String? _selectedReason;
  String _consultationType = 'in_clinic';
  String _patientRelation = 'self';
  String? _patientGender;

  // Used when booking for someone else / non-self patient name.
  final TextEditingController _patientNameController = TextEditingController();
  final TextEditingController _patientAgeController = TextEditingController();
  final TextEditingController _patientContactEmailController = TextEditingController();
  final TextEditingController _patientContactPhoneController = TextEditingController();

  // Backend service used for slots and booking.
  final AppointmentService _appointmentService = AppointmentService();

  // Slots loading state.
  bool _isLoadingSlots = false;
  String? _slotLoadError;
  List<String> _availableSlots = const [];

  // Used to detect whether the logged-in user is a doctor.
  // If the current doctor id matches the profile doctor id, booking is blocked.
  bool _isDoctorAccount = false;
  String? _currentDoctorId;
  final List<String> _reasons = [
    'General Consultation',
    'Follow-up Visit',
    'Prescription Refill',
    'Test Results',
    'Other'
  ];

  Future<void> _shareDoctorProfile() async {
    final uri = Uri(
      scheme: 'tpexhealthcare',
      host: 'doctor',
      path: widget.doctor.id,
    );
    await Share.share(
      'Check out Dr. ${widget.doctor.name} on Tpex Healthcare: $uri',
    );
  }

  @override
  /// initState.
  void initState() {
    super.initState();
    // Load role and (if doctor) current doctor id from backend.
    _loadUserRole();
  }

  /// _loadUserRole.
  Future<void> _loadUserRole() async {
    final role = (await StorageService.getUserRole())?.trim() ?? '';
    if (!mounted) return;
    setState(() {
      _isDoctorAccount = role == 'doctor';
    });

    if (role == 'doctor') {
      try {
        final res = await DoctorService().getMyDoctorProfile();
        final id = (res['doctor'] is Map) ? (res['doctor']['id']?.toString() ?? '') : '';
        if (!mounted) return;
        setState(() {
          _currentDoctorId = id.trim().isEmpty ? null : id.trim();
        });
      } catch (_) {
        // Ignore and let backend enforce self-book restriction.
      }
    }
  }

  @override
  /// dispose.
  void dispose() {
    _patientNameController.dispose();
    _patientAgeController.dispose();
    _patientContactEmailController.dispose();
    _patientContactPhoneController.dispose();
    super.dispose();
  }

  /// _loadAvailableSlots.
  Future<void> _loadAvailableSlots(DateTime date) async {
    // Loads available time slots for the selected date.
    setState(() {
      _isLoadingSlots = true;
      _slotLoadError = null;
      _availableSlots = const [];
    });

    try {
      final res = await _appointmentService.getAvailableSlots(
        doctorId: widget.doctor.id,
        date: date,
      );

      final raw = (res['slots'] as List?) ?? const [];
      final slots = raw.map((e) => e.toString()).where((e) => e.trim().isNotEmpty).toList();

      if (!mounted) return;
      setState(() {
        _availableSlots = slots;
        _isLoadingSlots = false;
        if (_selectedTimeSlot != null && !_availableSlots.contains(_selectedTimeSlot)) {
          _selectedTimeSlot = null;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingSlots = false;
        _slotLoadError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  /// _selectDate.
  Future<void> _selectDate(BuildContext context) async {
    // Date picker for appointment date selection.
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _selectedTimeSlot = null; // Reset time when date changes
      });
      /// _loadAvailableSlots.
      await _loadAvailableSlots(picked);
    }
  }

  /// _showBookingConfirmation.
  void _showBookingConfirmation() {
    // Client-side guard: a doctor account should not be able to book with itself.
    // (Backend should still enforce this as the source of truth.)
    if (widget.doctor.isOnline == false) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Doctor is offline')),
      );
      return;
    }
    if (_isDoctorAccount && _currentDoctorId != null && _currentDoctorId == widget.doctor.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(content: Text('You cannot book an appointment with yourself')),
      );
      return;
    }

    final patientName = _patientRelation == 'self' ? 'Self' : _patientNameController.text.trim();
    final patientAge = int.tryParse(_patientAgeController.text.trim());
    final patientContactEmail = _patientContactEmailController.text.trim();
    final patientContactPhone = _patientContactPhoneController.text.trim();

    if (_selectedDate == null ||
        _selectedTimeSlot == null ||
        _selectedReason == null ||
        (_patientRelation != 'self' &&
            (patientName.isEmpty || _patientGender == null || patientAge == null || patientAge <= 0))) {
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(content: Text('Please fill all the required fields')),
      );
      return;
    }

    final timeSlot = _selectedTimeSlot!;
    // Convert the human-readable slot label (e.g. "10:30 AM") into a single
    // `DateTime` by combining it with the selected date.
    final parsedTime = _parseTime(timeSlot);
    final appointmentDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      parsedTime.hour,
      parsedTime.minute,
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        /// AlertDialog.
        return AlertDialog(
          title: const Text('Confirm Appointment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Doctor: ${widget.doctor.name}'),
              Text('Specialty: ${widget.doctor.specialty}'),
              Text('Date: ${DateFormat('EEEE, MMMM d, y').format(appointmentDateTime)}'),
              Text('Time: $timeSlot'),
              Text('Consultation: ${_formatConsultationType(_consultationType)}'),
              Text('Patient: $patientName'),
              if (_patientRelation != 'self') ...[
                Text('Gender: ${_patientGender ?? ''}'),
                Text('Age: ${patientAge ?? ''}'),
              ],
              Text('Reason: $_selectedReason'),
              /// SizedBox.
              const SizedBox(height: 10),
              Text(
                'Consultation Fee: ₹${widget.doctor.consultationFee}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () {
                // Delegate the booking to the bloc so API calls/state updates are
                // handled in one place.
                context.read<AppointmentBloc>().add(
                      ConfirmBooking(
                        doctor: widget.doctor,
                        date: appointmentDateTime,
                        timeSlot: timeSlot,
                        fee: widget.doctor.consultationFee,
                        consultationType: _consultationType,
                        patientName: patientName,
                        patientRelation: _patientRelation,
                        patientGender: _patientRelation == 'self' ? null : _patientGender,
                        patientAge: _patientRelation == 'self' ? null : patientAge,
                        patientContactEmail:
                            _patientRelation == 'self' || patientContactEmail.isEmpty ? null : patientContactEmail,
                        patientContactPhone:
                            _patientRelation == 'self' || patientContactPhone.isEmpty ? null : patientContactPhone,
                      ),
                    );
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('CONFIRM'),
            ),
          ],
        );
      },
    );
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Listen to the AppointmentBloc so we can react to booking result events.
    // - On success: replace this screen with BookingSuccessScreen
    // - On error: show a snackbar message
    return BlocListener<AppointmentBloc, AppointmentState>(
      listener: (context, state) {
        if (state is BookingConfirmed) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BookingSuccessScreen(appointment: state.appointment),
            ),
          );
        }

        if (state is AppointmentError) {
          // Keep error UX lightweight (snackbar) and allow user to adjust inputs
          // and try booking again.
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message.replaceFirst('Failed to book appointment: ', ''))),
          );
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Hero image provides a smooth transition from the list tile.
                Hero(
                  tag: 'doctor-${widget.doctor.id}',
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Center(
                      child: ClipOval(
                        child: SizedBox(
                          width: 180,
                          height: 180,
                          child: widget.doctor.photoUrl.startsWith('assets/')
                              ? Image.asset(
                                  widget.doctor.photoUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    color: Colors.grey[200],
                                    child: const Icon(
                                      Icons.person,
                                      size: 90,
                                      color: Colors.grey,
                                    ),
                                  ),
                                )
                              : Image.network(
                                  widget.doctor.photoUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    color: Colors.grey[200],
                                    child: const Icon(
                                      Icons.person,
                                      size: 90,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                /// SizedBox.
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Doctor name + specialty + fee badge.
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Dr. ${widget.doctor.name}',
                                        style: theme.textTheme.headlineSmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    IconButton(
                                      onPressed: _shareDoctorProfile,
                                      icon: const Icon(Icons.share_outlined),
                                      iconSize: 22,
                                      visualDensity: VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 36,
                                        minHeight: 36,
                                      ),
                                      splashRadius: 18,
                                      tooltip: 'Share',
                                    ),
                                  ],
                                ),
                                /// SizedBox.
                                const SizedBox(height: 4),
                                Text(
                                  widget.doctor.specialty,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '₹${widget.doctor.consultationFee} / consultation',
                              style: TextStyle(
                                color: theme.primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      /// SizedBox.
                      const SizedBox(height: 16),
                      // Basic information rows.
                      _buildInfoRow(Icons.school, widget.doctor.education),
                      /// SizedBox.
                      const SizedBox(height: 8),
                      _buildInfoRow(Icons.location_on, widget.doctor.location),
                      /// SizedBox.
                      const SizedBox(height: 24),
                      /// Text.
                      const Text(
                        'About Doctor',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 8),
                  Text(
                    'Dr. ${widget.doctor.name} is a ${widget.doctor.specialty} with ${widget.doctor.yearsOfExperience} years of experience. ${widget.doctor.name} has been practicing at ${widget.doctor.location}.',
                    style: TextStyle(
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                  ),
                  /// SizedBox.
                  const SizedBox(height: 24),
                  /// Text.
                  const Text(
                    'Select Date',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  /// SizedBox.
                  const SizedBox(height: 12),
                  /// Text.
                  const Text(
                    'Consultation Type',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  /// SizedBox.
                  const SizedBox(height: 12),
                  // Choice chips allow selecting one consultation mode.
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _buildChoiceChip(
                        label: 'In-clinic',
                        value: 'in_clinic',
                        selectedValue: _consultationType,
                        onSelected: (v) => setState(() => _consultationType = v),
                      ),
                      _buildChoiceChip(
                        label: 'Online',
                        value: 'online_chat',
                        selectedValue: _consultationType,
                        onSelected: (v) => setState(() => _consultationType = v),
                      ),
                    ],
                  ),
                  /// SizedBox.
                  const SizedBox(height: 24),
                  // Date selection triggers slot loading for the selected day.
                  InkWell(
                    onTap: () => _selectDate(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          /// Icon.
                          const Icon(Icons.calendar_today, size: 20),
                          /// SizedBox.
                          const SizedBox(width: 12),
                          Text(
                            _selectedDate != null
                                ? DateFormat('EEEE, MMMM d, y').format(_selectedDate!)
                                : 'Select a date',
                            style: TextStyle(
                              color: _selectedDate != null
                                  ? Colors.black
                                  : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_selectedDate != null) ...[  
                    /// SizedBox.
                    const SizedBox(height: 24),
                    /// Text.
                    const Text(
                      'Available Time Slots',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    /// SizedBox.
                    const SizedBox(height: 12),
                    if (_isLoadingSlots)
                      /// Center.
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_slotLoadError != null)
                      // Error state for slot loading (network/server/etc.).
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _slotLoadError!,
                            style: TextStyle(
                              color: Colors.red[700],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          /// SizedBox.
                          const SizedBox(height: 10),
                          OutlinedButton(
                            onPressed: () => _loadAvailableSlots(_selectedDate!),
                            child: const Text('Retry'),
                          ),
                        ],
                      )
                    else if (_availableSlots.isEmpty)
                      // Empty state when the doctor has no availability on that date.
                      Text(
                        'No slots available for the selected date.',
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    else
                      // Slot chips (custom) allow selecting one available time.
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: _availableSlots.map((slot) {
                          final isSelected = _selectedTimeSlot == slot;

                          /// GestureDetector.
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedTimeSlot = slot;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected ? theme.primaryColor : Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected ? theme.primaryColor : Colors.grey[300]!,
                                ),
                              ),
                              child: Text(
                                slot,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.black,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                  /// SizedBox.
                  const SizedBox(height: 24),
                  /// Text.
                  const Text(
                    'Patient Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  /// SizedBox.
                  const SizedBox(height: 12),
                  // Relationship dropdown controls whether we ask for a patient name.
                  DropdownButtonFormField<String>(
                    value: _patientRelation,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem<String>(
                        value: 'self',
                        child: Text('Self'),
                      ),
                      DropdownMenuItem<String>(
                        value: 'family',
                        child: Text('Family member'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _patientRelation = value;
                        if (_patientRelation == 'self') {
                          // Clear name if switching back to self.
                          _patientNameController.clear();
                          _patientAgeController.clear();
                          _patientGender = null;
                          _patientContactEmailController.clear();
                          _patientContactPhoneController.clear();
                        }
                      });
                    },
                  ),
                  if (_patientRelation != 'self') ...[
                    /// SizedBox.
                    const SizedBox(height: 12),
                    // When booking for family, this name becomes required.
                    TextField(
                      controller: _patientNameController,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        hintText: 'Patient name',
                        hintStyle: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.7)),
                      ),
                    ),
                    /// SizedBox.
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _patientGender,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        hintText: 'Gender',
                      ),
                      items: const [
                        DropdownMenuItem<String>(
                          value: 'male',
                          child: Text('Male'),
                        ),
                        DropdownMenuItem<String>(
                          value: 'female',
                          child: Text('Female'),
                        ),
                        DropdownMenuItem<String>(
                          value: 'other',
                          child: Text('Other'),
                        ),
                      ],
                      onChanged: (value) => setState(() => _patientGender = value),
                    ),
                    /// SizedBox.
                    const SizedBox(height: 12),
                    TextField(
                      controller: _patientAgeController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        hintText: 'Age',
                        hintStyle: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.7)),
                      ),
                    ),
                    /// SizedBox.
                    const SizedBox(height: 12),
                    TextField(
                      controller: _patientContactEmailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        hintText: 'Email (optional)',
                        hintStyle: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.7)),
                      ),
                    ),
                    /// SizedBox.
                    const SizedBox(height: 12),
                    TextField(
                      controller: _patientContactPhoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        hintText: 'Mobile number (optional)',
                        hintStyle: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.7)),
                      ),
                    ),
                  ],
                  /// SizedBox.
                  const SizedBox(height: 24),
                  /// Text.
                  const Text(
                    'Reason for Visit',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  /// SizedBox.
                  const SizedBox(height: 12),
                  // A simple dropdown for visit reason.
                  DropdownButtonFormField<String>(
                    value: _selectedReason,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    items: _reasons.map((String reason) {
                      return DropdownMenuItem<String>(
                        value: reason,
                        child: Text(reason),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedReason = newValue;
                      });
                    },
                  ),
                  /// SizedBox.
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      // Booking button is disabled for self-booking doctors.
                      onPressed: (widget.doctor.isOnline == false)
                          ? null
                          : (_isDoctorAccount && _currentDoctorId != null && _currentDoctorId == widget.doctor.id)
                          ? () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                /// SnackBar.
                                const SnackBar(content: Text('You cannot book an appointment with yourself')),
                              );
                            }
                          : _showBookingConfirmation,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        widget.doctor.isOnline == false ? 'Offline' : 'Book Appointment',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  /// SizedBox.
                  const SizedBox(height: 24),
                ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// _buildInfoRow.
  Widget _buildInfoRow(IconData icon, String text) {
    // Helper row for small icon + single line of text.
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        /// SizedBox.
        const SizedBox(width: 12),
        Text(text, style: TextStyle(color: Colors.grey[700])),
      ],
    );
  }

  /// _parseTime.
  TimeOfDay _parseTime(String time) {
    // Converts a slot label like "10:30 AM" into a TimeOfDay.
    final timeFormat = DateFormat('h:mm a');
    final dateTime = timeFormat.parse(time);
    /// TimeOfDay.
    return TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);
  }

  /// _formatConsultationType.
  String _formatConsultationType(String value) {
    // Converts internal values into user-friendly strings.
    switch (value) {
      case 'online_video':
        return 'Online';
      case 'online_chat':
        return 'Online';
      case 'in_clinic':
      default:
        return 'In-clinic';
    }
  }

  /// _buildChoiceChip.
  Widget _buildChoiceChip({
    required String label,
    required String value,
    required String selectedValue,
    required ValueChanged<String> onSelected,
  }) {
    // Helper for consistent ChoiceChip styling.
    final isSelected = selectedValue == value;
    /// ChoiceChip.
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(value),
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.12),
      labelStyle: TextStyle(
        color: isSelected ? Theme.of(context).primaryColor : Colors.black,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }
}
