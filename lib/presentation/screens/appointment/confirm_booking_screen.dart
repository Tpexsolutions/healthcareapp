/// lib\presentation\screens\appointment\confirm_booking_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';
import 'package:tpex_healthcare/presentation/blocs/appointment/appointment_bloc.dart';
import 'package:tpex_healthcare/presentation/screens/appointment/booking_success_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/loading_indicator.dart';
import 'package:tpex_healthcare/services/doctor_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

// ConfirmBookingScreen is the final step before creating an appointment.
//
// It shows selected doctor + date + time.
// It also supports "booking for someone else" (family member) where the user must
// enter name, gender, and age.
//
// When the user confirms, the screen dispatches a booking event to AppointmentBloc.
class ConfirmBookingScreen extends StatefulWidget {
  final DoctorEntity doctor;
  final DateTime selectedDate;
  final String timeSlot;

  /// ConfirmBookingScreen.
  const ConfirmBookingScreen({
    Key? key,
    required this.doctor,
    required this.selectedDate,
    required this.timeSlot,
  }) : super(key: key);

  @override
  /// createState.
  State<ConfirmBookingScreen> createState() => _ConfirmBookingScreenState();
}

/// _ConfirmBookingScreenState.
class _ConfirmBookingScreenState extends State<ConfirmBookingScreen> {
  // Form for family member details (used only if booking for someone else).
  final GlobalKey<FormState> _familyFormKey = GlobalKey<FormState>();
  final TextEditingController _familyNameController = TextEditingController();
  final TextEditingController _familyAgeController = TextEditingController();

  bool _bookingForSomeoneElse = false;
  String? _familyGender;
  late final Future<Map<String, String?>> _ctxFuture;

  @override
  /// initState.
  void initState() {
    super.initState();
    _ctxFuture = _loadContext();
  }

  @override
  /// dispose.
  void dispose() {
    _familyNameController.dispose();
    _familyAgeController.dispose();
    super.dispose();
  }

  /// _loadContext.
  Future<Map<String, String?>> _loadContext() async {
    // Load role and (if role=doctor) current doctor's id.
    // This is used to detect self-booking when a doctor books their own slot.
    final role = (await StorageService.getUserRole())?.trim();
    String? currentDoctorId;

    if (role == 'doctor') {
      try {
        final res = await DoctorService().getMyDoctorProfile();
        final id = (res['doctor'] is Map) ? (res['doctor']['id']?.toString() ?? '') : '';
        currentDoctorId = id.trim().isEmpty ? null : id.trim();
      } catch (_) {
        currentDoctorId = null;
      }
    }

    return {
      'role': role,
      'currentDoctorId': currentDoctorId,
    };
  }

  bool get _isFamilyReady {
    // Quick check used to enable/disable confirm button.
    //
    // The full validation still happens via `_familyFormKey` when the user taps
    // confirm, but this makes the button state reflect completeness in real-time.
    if (!_bookingForSomeoneElse) return true;
    final name = _familyNameController.text.trim();
    final age = int.tryParse(_familyAgeController.text.trim());
    return name.isNotEmpty && _familyGender != null && age != null && age > 0;
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, String?>>(
      future: _ctxFuture,
      builder: (context, ctxSnapshot) {
        // Context future resolves role/self-booking constraints.
        // Until resolved, we keep the confirm button disabled.
        final resolved = ctxSnapshot.connectionState == ConnectionState.done;
        final role = (ctxSnapshot.data?['role'] ?? '').trim();
        final currentDoctorId = (ctxSnapshot.data?['currentDoctorId'] ?? '').trim();
        final isSelfBooking =
            role == 'doctor' && currentDoctorId.isNotEmpty && currentDoctorId == widget.doctor.id;

        return BlocListener<AppointmentBloc, AppointmentState>(
          listener: (context, state) {
            if (state is BookingConfirmed) {
              // Navigate to success screen when booking is confirmed.
              // We replace so user can't go back and submit again.
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => BookingSuccessScreen(
                    appointment: state.appointment,
                  ),
                ),
              );
            } else if (state is AppointmentError) {
              // Show error message if booking fails and keep user on this screen.
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Confirm Booking'),
              centerTitle: true,
            ),
            body: BlocBuilder<AppointmentBloc, AppointmentState>(
              builder: (context, state) {
                /// Stack.
                return Stack(
                  children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Doctor info card
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              // Doctor image
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(8),
                                  image: widget.doctor.photoUrl.isNotEmpty
                                      ? DecorationImage(
                                          image: widget.doctor.photoUrl.startsWith('assets/')
                                              ? AssetImage(widget.doctor.photoUrl)
                                              : NetworkImage(widget.doctor.photoUrl)
                                                  as ImageProvider,
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: widget.doctor.photoUrl.isEmpty
                                    ? const Icon(
                                        Icons.person,
                                        size: 40,
                                        color: Colors.grey,
                                      )
                                    : null,
                              ),
                              /// SizedBox.
                              const SizedBox(width: 16),
                              // Doctor details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.doctor.name,
                                      style: AppTextStyles.titleMedium,
                                    ),
                                    /// SizedBox.
                                    const SizedBox(height: 4),
                                    Text(
                                      widget.doctor.specialty,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    /// SizedBox.
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        /// Icon.
                                        const Icon(
                                          Icons.star,
                                          color: Colors.amber,
                                          size: 16,
                                        ),
                                        /// SizedBox.
                                        const SizedBox(width: 4),
                                        Text(
                                          widget.doctor.rating.toStringAsFixed(1),
                                          style: AppTextStyles.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 24),

                      // Appointment details
                      Text(
                        'Appointment Details',
                        style: AppTextStyles.titleSmall,
                      ),
                      /// SizedBox.
                      const SizedBox(height: 12),
                      _buildDetailRow(
                        icon: Icons.calendar_today,
                        label: 'Date',
                        value: DateFormat('EEEE, MMMM d, y').format(widget.selectedDate),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 8),
                      _buildDetailRow(
                        icon: Icons.access_time,
                        label: 'Time',
                        value: widget.timeSlot,
                      ),
                      /// SizedBox.
                      const SizedBox(height: 8),
                      _buildDetailRow(
                        icon: Icons.attach_money,
                        label: 'Consultation Fee',
                        value: '₹${widget.doctor.consultationFee}',
                      ),
                      /// SizedBox.
                      const SizedBox(height: 24),

                      Text(
                        'Booking For',
                        style: AppTextStyles.titleSmall,
                      ),
                      /// SizedBox.
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Column(
                          children: [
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
                                      decoration: const InputDecoration(
                                        labelText: 'Name',
                                      ),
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
                                      decoration: const InputDecoration(
                                        labelText: 'Gender',
                                      ),
                                      items: const [
                                        DropdownMenuItem(value: 'male', child: Text('Male')),
                                        DropdownMenuItem(value: 'female', child: Text('Female')),
                                        DropdownMenuItem(value: 'other', child: Text('Other')),
                                      ],
                                      onChanged: (v) {
                                        setState(() {
                                          _familyGender = v;
                                        });
                                      },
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
                                      decoration: const InputDecoration(
                                        labelText: 'Age',
                                      ),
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
                      const SizedBox(height: 24),

                      // Payment method
                      Text(
                        'Payment Method',
                        style: AppTextStyles.titleSmall,
                      ),
                      /// SizedBox.
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.credit_card,
                                color: AppColors.primary,
                              ),
                            ),
                            /// SizedBox.
                            const SizedBox(width: 12),
                            Text(
                              'Credit/Debit Card',
                              style: AppTextStyles.bodyMedium,
                            ),
                            /// Spacer.
                            const Spacer(),
                            /// Icon.
                            const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 100), // Space for the button
                    ],
                  ),
                ),

                // Confirm button
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          spreadRadius: 1,
                          blurRadius: 4,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      // Disable confirm button when:
                      // - booking API call in progress
                      // - user role/context not yet loaded
                      // - self-booking is detected
                      // - family member info is incomplete (when applicable)
                      onPressed: (widget.doctor.isOnline == false || state is AppointmentLoading || !resolved || isSelfBooking || !_isFamilyReady)
                          ? null
                          : () {
                              if (_bookingForSomeoneElse) {
                                // Run full form validation (required fields + numeric age).
                                final ok = _familyFormKey.currentState?.validate() ?? false;
                                if (!ok) return;
                              }
                              // Dispatch the confirm booking event
                              context.read<AppointmentBloc>().add(
                                    ConfirmBooking(
                                      doctor: widget.doctor,
                                      date: widget.selectedDate,
                                      timeSlot: widget.timeSlot,
                                      fee: widget.doctor.consultationFee,
                                      patientName: _bookingForSomeoneElse
                                          ? _familyNameController.text.trim()
                                          : 'Self',
                                      patientRelation: _bookingForSomeoneElse ? 'family' : 'self',
                                      patientGender: _bookingForSomeoneElse ? _familyGender : null,
                                      patientAge: _bookingForSomeoneElse
                                          ? int.tryParse(_familyAgeController.text.trim())
                                          : null,
                                    ),
                                  );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: state is AppointmentLoading
                          ? const LoadingIndicator(color: Colors.white)
                          : Text(
                              widget.doctor.isOnline == false
                                  ? 'Offline'
                                  : isSelfBooking
                                  ? 'You cannot book an appointment with yourself'
                                  : !_isFamilyReady
                                      ? 'Enter family member details'
                                      : 'Confirm & Pay ₹${widget.doctor.consultationFee}',
                              style: AppTextStyles.buttonText.copyWith(
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  /// _buildDetailRow.
  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    /// Row.
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Colors.grey[600],
        ),
        /// SizedBox.
        const SizedBox(width: 12),
        Text(
          '$label: ',
          style: AppTextStyles.bodyMedium.copyWith(
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
