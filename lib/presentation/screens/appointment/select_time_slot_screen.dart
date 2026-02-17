/// lib\presentation\screens\appointment\select_time_slot_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';
import 'package:tpex_healthcare/presentation/blocs/appointment/appointment_bloc.dart';
import 'package:tpex_healthcare/presentation/screens/appointment/confirm_booking_screen.dart';
import 'package:tpex_healthcare/services/appointment_service.dart';

// SelectTimeSlotScreen is a step in the appointment booking flow.
//
// It loads available time slots from the backend for a doctor + date.
// The user selects a slot and then continues to ConfirmBookingScreen.
class SelectTimeSlotScreen extends StatefulWidget {
  final DoctorEntity doctor;
  final DateTime selectedDate;

  /// SelectTimeSlotScreen.
  const SelectTimeSlotScreen({
    super.key,
    required this.doctor,
    required this.selectedDate,
  });

  @override
  /// createState.
  SelectTimeSlotScreenState createState() => SelectTimeSlotScreenState();
}

/// SelectTimeSlotScreenState.
class SelectTimeSlotScreenState extends State<SelectTimeSlotScreen> {
  String? _selectedTimeSlot;
  final AppointmentService _appointmentService = AppointmentService();
  bool _isLoadingSlots = false;
  String? _slotLoadError;
  List<String> _availableTimeSlots = const [];

  TimeOfDay? _parseTimeSlot(String value) {
    final v = value.trim();
    if (v.isEmpty) return null;

    final twelve = RegExp(r'^(\d{1,2}):(\d{2})\s*([AaPp][Mm])$').firstMatch(v);
    if (twelve != null) {
      var hh = int.tryParse(twelve.group(1)!);
      final mm = int.tryParse(twelve.group(2)!);
      final ap = twelve.group(3)!.toUpperCase();
      if (hh == null || mm == null) return null;
      if (hh < 1 || hh > 12 || mm < 0 || mm > 59) return null;
      if (hh == 12) hh = 0;
      if (ap == 'PM') hh += 12;
      return TimeOfDay(hour: hh, minute: mm);
    }

    final twentyFour = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(v);
    if (twentyFour != null) {
      final hh = int.tryParse(twentyFour.group(1)!);
      final mm = int.tryParse(twentyFour.group(2)!);
      if (hh == null || mm == null) return null;
      if (hh < 0 || hh > 23 || mm < 0 || mm > 59) return null;
      return TimeOfDay(hour: hh, minute: mm);
    }

    return null;
  }

  DateTime? _slotStartLocal(DateTime day, String timeSlot) {
    final t = _parseTimeSlot(timeSlot);
    if (t == null) return null;
    final localDay = day.toLocal();
    return DateTime(localDay.year, localDay.month, localDay.day, t.hour, t.minute);
  }

  bool _isSlotBookable(String timeSlot) {
    final start = _slotStartLocal(widget.selectedDate, timeSlot);
    if (start == null) return false;
    final diff = start.difference(DateTime.now());
    return diff >= const Duration(hours: 2);
  }

  @override
  /// initState.
  void initState() {
    super.initState();
    // Load slots as soon as the screen opens.
    _loadAvailableSlots();
  }

  /// _loadAvailableSlots.
  Future<void> _loadAvailableSlots() async {
    // Fetch slots from backend and show loading/error state.
    // This keeps UI responsive and avoids using stale slots from a previous date.
    setState(() {
      _isLoadingSlots = true;
      _slotLoadError = null;
      _availableTimeSlots = const [];
    });

    try {
      final res = await _appointmentService.getAvailableSlots(
        doctorId: widget.doctor.id,
        date: widget.selectedDate,
      );

      final raw = (res['slots'] as List?) ?? const [];
      final slots = raw.map((e) => e.toString()).where((e) => e.trim().isNotEmpty).toList();

      if (!mounted) return;
      setState(() {
        _availableTimeSlots = slots;
        _isLoadingSlots = false;
        // If the previously selected slot is no longer available, clear it.
        if (_selectedTimeSlot != null && !_availableTimeSlots.contains(_selectedTimeSlot)) {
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

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Scaffold.
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Time Slot'),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Select a time slot for ${DateFormat('EEEE, MMMM d, y').format(widget.selectedDate)}',
              style: AppTextStyles.titleMedium,
            ),
          ),
          
          // Time slots
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _isLoadingSlots
                  ? const Center(child: CircularProgressIndicator())
                  : _slotLoadError != null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _slotLoadError!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.red[700],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            /// SizedBox.
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: _loadAvailableSlots,
                              child: const Text('Retry'),
                            ),
                          ],
                        )
                      : _availableTimeSlots.isEmpty
                          ? Center(
                              child: Text(
                                'No slots available for this date.',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: Colors.grey[700],
                                ),
                              ),
                            )
                          : GridView.builder(
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 3,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                              itemCount: _availableTimeSlots.length,
                              itemBuilder: (context, index) {
                                final timeSlot = _availableTimeSlots[index];
                                final isSelected = _selectedTimeSlot == timeSlot;
                                final isBookable = _isSlotBookable(timeSlot);

                                /// GestureDetector.
                                return GestureDetector(
                                  onTap: () {
                                    if (!isBookable) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Please select a slot at least 2 hours from now'),
                                        ),
                                      );
                                      return;
                                    }
                                    // Store selection locally; we only persist it
                                    // into the bloc when the user proceeds.
                                    setState(() {
                                      _selectedTimeSlot = timeSlot;
                                    });
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: !isBookable
                                          ? Colors.grey.shade200
                                          : (isSelected ? AppColors.primary : Colors.white),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: !isBookable
                                            ? Colors.grey.shade300
                                            : (isSelected ? AppColors.primary : Colors.grey[300]!),
                                        width: 1,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.withValues(alpha: 0.1),
                                          spreadRadius: 1,
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Text(
                                        timeSlot,
                                        style: !isBookable
                                            ? AppTextStyles.bodyMedium.copyWith(color: Colors.grey)
                                            : (isSelected
                                                ? AppTextStyles.buttonText.copyWith(color: Colors.white)
                                                : AppTextStyles.bodyMedium),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
          ),
          
          // Bottom action bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Consultation fee
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Consultation Fee',
                      style: AppTextStyles.bodyMedium,
                    ),
                    Text(
                      '₹${widget.doctor.consultationFee}',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                /// SizedBox.
                const SizedBox(height: 16),
                
                // Next button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: (_selectedTimeSlot != null && _isSlotBookable(_selectedTimeSlot!))
                        ? () {
                            final selected = _selectedTimeSlot;
                            if (selected == null || !_isSlotBookable(selected)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please select a slot at least 2 hours from now'),
                                ),
                              );
                              return;
                            }
                            // Dispatch the selected time slot to the bloc so the
                            // booking flow state is centralized.
                            context.read<AppointmentBloc>().add(
                                  SelectTimeSlot(selected),
                                );
                            
                            // Navigate to the confirmation screen
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ConfirmBookingScreen(
                                  doctor: widget.doctor,
                                  selectedDate: widget.selectedDate,
                                  timeSlot: selected,
                                ),
                              ),
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Next: Confirm Booking',
                      style: AppTextStyles.buttonText.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
