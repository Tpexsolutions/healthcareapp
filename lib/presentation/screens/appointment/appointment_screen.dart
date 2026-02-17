// appointment_screen.dart
// - Appointment booking screen
// - Time slot selection
// - Date selection
// - Booking confirmation
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';
import 'package:tpex_healthcare/presentation/widgets/primary_button.dart';
import 'package:tpex_healthcare/presentation/widgets/slot_chip.dart';
import 'package:tpex_healthcare/presentation/screens/appointment/confirm_booking_screen.dart';
import 'package:tpex_healthcare/services/appointment_service.dart';

// AppointmentScreen is a complete booking flow for a single doctor.
//
// What the user does here:
// 1) Select a date
// 2) Load and select an available time slot
// 3) (Optional) Toggle "booking for someone else" and enter family member details
// 4) Book the appointment
// 5) Schedule a local reminder notification
// 6) Navigate to BookingConfirmationScreen
// 6) Schedule a local reminder notification
// 7) Navigate to BookingConfirmationScreen
class AppointmentScreen extends StatefulWidget {
  final DoctorEntity doctor;

  /// AppointmentScreen.
  const AppointmentScreen({
    super.key,
    required this.doctor,
  });

  @override
  /// createState.
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

/// _AppointmentScreenState.
class _AppointmentScreenState extends State<AppointmentScreen> {
  // Selected date/time slot for booking.
  DateTime? _selectedDate;
  String? _selectedTimeSlot;

  // Backend API wrapper for fetching slots.
  final AppointmentService _appointmentService = AppointmentService();

  // Available slots loading state.
  bool _isFetchingSlots = false;
  String? _slotLoadError;
  List<String> _availableSlots = const [];

  // Family-member booking form fields (used only when _bookingForSomeoneElse is true).
  final GlobalKey<FormState> _familyFormKey = GlobalKey<FormState>();
  final TextEditingController _familyNameController = TextEditingController();
  final TextEditingController _familyAgeController = TextEditingController();
  bool _bookingForSomeoneElse = false;
  String? _familyGender;

  @override
  /// dispose.
  void dispose() {
    _familyNameController.dispose();
    _familyAgeController.dispose();
    super.dispose();
  }

  bool get _isFamilyReady {
    // Quick helper to ensure family member details are filled.
    if (!_bookingForSomeoneElse) return true;
    final name = _familyNameController.text.trim();
    final age = int.tryParse(_familyAgeController.text.trim());
    return name.isNotEmpty && _familyGender != null && age != null && age > 0;
  }

  /// _selectDate.
  Future<void> _selectDate(BuildContext context) async {
    // Opens a date picker. After selecting a date, we reload the available slots.
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        /// Theme.
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _selectedTimeSlot = null;
        _availableSlots = const [];
        _slotLoadError = null;
      });
      /// _loadAvailableSlots.
      await _loadAvailableSlots();
    }
  }

  /// _loadAvailableSlots.
  Future<void> _loadAvailableSlots() async {
    // Loads available slots from backend for the selected doctor + selected date.
    if (_selectedDate == null) return;

    setState(() {
      _isFetchingSlots = true;
      _slotLoadError = null;
      _availableSlots = const [];
    });

    try {
      final res = await _appointmentService.getAvailableSlots(
        doctorId: widget.doctor.id,
        date: _selectedDate!,
      );
      final raw = (res['slots'] as List?) ?? const [];
      final slots = raw.map((e) => e.toString()).where((e) => e.trim().isNotEmpty).toList();

      if (!mounted) return;
      setState(() {
        _availableSlots = slots;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _slotLoadError = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingSlots = false;
        });
      }
    }
  }

  /// _handleConfirmBooking.
  Future<void> _handleConfirmBooking() async {
    // Validates date/time selection and family member details (if enabled).
    // Then runs a simulated payment flow and finally books the appointment.
    if (widget.doctor.isOnline == false) {
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(
          content: Text('Doctor is offline'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_selectedDate == null || _selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(
          content: Text('Please select both date and time slot'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_bookingForSomeoneElse) {
      // Family booking requires valid form fields (name/gender/age).
      final ok = _familyFormKey.currentState?.validate() ?? false;
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          /// SnackBar.
          const SnackBar(
            content: Text('Please fill family member details'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConfirmBookingScreen(
          doctor: widget.doctor,
          selectedDate: _selectedDate!,
          timeSlot: _selectedTimeSlot!,
        ),
      ),
    );
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    /// Scaffold.
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Appointment'),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              AppColors.primary.withValues(alpha: 0.03),
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// SizedBox.
              const SizedBox(height: 20),
              // Doctor Info Card
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white,
                      AppColors.primary.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: widget.doctor.photoUrl.startsWith('assets/')
                              ? Image.asset(
                                  widget.doctor.photoUrl,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    /// Container.
                                    return Container(
                                      width: 80,
                                      height: 80,
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            AppColors.primary,
                                            AppColors.secondary,
                                          ],
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.person,
                                        size: 40,
                                        color: Colors.white,
                                      ),
                                    );
                                  },
                                )
                              : Image.network(
                                  widget.doctor.photoUrl,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    /// Container.
                                    return Container(
                                      width: 80,
                                      height: 80,
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            AppColors.primary,
                                            AppColors.secondary,
                                          ],
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.person,
                                        size: 40,
                                        color: Colors.white,
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                      /// SizedBox.
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.doctor.name,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            /// SizedBox.
                            const SizedBox(height: 6),
                            Text(
                              widget.doctor.specialty,
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            /// SizedBox.
                            const SizedBox(height: 8),
                            Text(
                              '₹${widget.doctor.consultationFee}',
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              /// SizedBox.
              const SizedBox(height: 40),
              // Select Date
              Text(
                'Select Date',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              /// SizedBox.
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDate(context),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color: _selectedDate == null
                          ? Colors.grey[300]!
                          : AppColors.primary,
                      width: _selectedDate == null ? 1.5 : 2,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: _selectedDate != null
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: (_selectedDate != null
                                      ? AppColors.primary
                                      : Colors.grey[400]!)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.calendar_today,
                              color: _selectedDate == null
                                  ? Colors.grey[400]
                                  : AppColors.primary,
                              size: 20,
                            ),
                          ),
                          /// SizedBox.
                          const SizedBox(width: 12),
                          Text(
                            _selectedDate == null
                                ? 'Choose a date'
                                : DateFormat('EEEE, MMMM d, y').format(_selectedDate!),
                            style: textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: _selectedDate == null
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: _selectedDate == null
                            ? Colors.grey[400]
                            : AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ),
              if (_selectedDate != null) ...[
                /// SizedBox.
                const SizedBox(height: 40),
                // Select Time Slot
                Text(
                  'Select Time Slot',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                /// SizedBox.
                const SizedBox(height: 20),
                if (_isFetchingSlots)
                  /// Padding.
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_slotLoadError != null)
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
                        onPressed: _loadAvailableSlots,
                        child: const Text('Retry'),
                      ),
                    ],
                  )
                else if (_availableSlots.isEmpty)
                  Text(
                    'No slots available for the selected date.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: _availableSlots.map((slot) {
                      final isSelected = _selectedTimeSlot == slot;
                      /// SlotChip.
                      return SlotChip(
                        timeSlot: slot,
                        isSelected: isSelected,
                        isAvailable: true,
                        onTap: () {
                          setState(() {
                            _selectedTimeSlot = slot;
                          });
                        },
                      );
                    }).toList(),
                  ),
              ],
              /// SizedBox.
              const SizedBox(height: 24),
              // Booking for family
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Text.
                    const Text(
                      'Booking For',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    /// SizedBox.
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Booking for someone else?'),
                      value: _bookingForSomeoneElse,
                      onChanged: (v) {
                        setState(() {
                          _bookingForSomeoneElse = v;
                        });
                      },
                    ),
                    if (_bookingForSomeoneElse)
                      Form(
                        key: _familyFormKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _familyNameController,
                              decoration: const InputDecoration(labelText: 'Name'),
                              textInputAction: TextInputAction.next,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Name is required';
                                return null;
                              },
                              onChanged: (_) => setState(() {}),
                            ),
                            /// SizedBox.
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              value: _familyGender,
                              decoration: const InputDecoration(labelText: 'Gender'),
                              items: const [
                                DropdownMenuItem(value: 'male', child: Text('Male')),
                                DropdownMenuItem(value: 'female', child: Text('Female')),
                                DropdownMenuItem(value: 'other', child: Text('Other')),
                              ],
                              onChanged: (v) => setState(() => _familyGender = v),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Gender is required';
                                return null;
                              },
                            ),
                            /// SizedBox.
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _familyAgeController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Age'),
                              validator: (v) {
                                final age = int.tryParse((v ?? '').trim());
                                if (age == null || age <= 0) return 'Valid age is required';
                                return null;
                              },
                              onChanged: (_) => setState(() {}),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              /// SizedBox.
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 15,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: _selectedDate != null && _selectedTimeSlot != null
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : null,
            ),
            child: PrimaryButton(
              label: widget.doctor.isOnline == false ? 'Offline' : 'Confirm Booking',
              isLoading: false,
              onPressed: _selectedDate != null &&
                      _selectedTimeSlot != null &&
                      _isFamilyReady &&
                      widget.doctor.isOnline != false
                  ? _handleConfirmBooking
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

