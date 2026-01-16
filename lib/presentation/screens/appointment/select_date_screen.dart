/// lib\presentation\screens\appointment\select_date_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';
import 'package:tpex_healthcare/presentation/blocs/appointment/appointment_bloc.dart';
import 'package:tpex_healthcare/presentation/screens/appointment/select_time_slot_screen.dart';

// SelectDateScreen is a step in the appointment booking flow.
//
// The user chooses a date, then taps "Next" to move to SelectTimeSlotScreen.
// The selected date is also sent to AppointmentBloc.
class SelectDateScreen extends StatefulWidget {
  final DoctorEntity doctor;

  /// SelectDateScreen.
  const SelectDateScreen({
    Key? key,
    required this.doctor,
  }) : super(key: key);

  @override
  _SelectDateScreenState createState() => _SelectDateScreenState();
}

/// _SelectDateScreenState.
class _SelectDateScreenState extends State<SelectDateScreen> {
  DateTime _selectedDay = DateTime.now();
  final List<DateTime> _availableDates = [];

  @override
  /// initState.
  void initState() {
    super.initState();
    // Generate available dates for the next 30 days.
    // This is a placeholder “availability” model; real availability is resolved
    // later when we load slots for the selected doctor and date.
    final today = DateTime.now();
    for (var i = 0; i < 30; i++) {
      _availableDates.add(today.add(Duration(days: i)));
    }
  }

  /// _isDateAvailable.
  bool _isDateAvailable(DateTime date) {
    // Check if the date is in the available dates list.
    return _availableDates.any((availableDate) =>
        availableDate.year == date.year &&
        availableDate.month == date.month &&
        availableDate.day == date.day);
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Scaffold.
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Date'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          CalendarDatePicker(
            initialDate: _selectedDay,
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 60)),
            onDateChanged: (selectedDay) {
              if (_isDateAvailable(selectedDay)) {
                setState(() {
                  _selectedDay = selectedDay;
                });
              }
            },
            // Prevent selecting dates that are not in `_availableDates`.
            // CalendarDatePicker still calls `onDateChanged`, so we also guard there.
            selectableDayPredicate: (day) => _isDateAvailable(day),
          ),
          /// SizedBox.
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Available dates are marked in black. Select a date to proceed.',
              style: AppTextStyles.bodySmall.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ),
          /// Spacer.
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isDateAvailable(_selectedDay)
                    ? () {
                        // Dispatch the selected date to the bloc
                        context.read<AppointmentBloc>().add(SelectDate(_selectedDay));
                        
                        // Navigate to the time slot selection screen.
                        // The next screen will load available slots from the backend.
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SelectTimeSlotScreen(
                              doctor: widget.doctor,
                              selectedDate: _selectedDay,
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
                  'Next: Select Time Slot',
                  style: AppTextStyles.buttonText.copyWith(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
