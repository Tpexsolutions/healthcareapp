/// lib\presentation\screens\appointment\booking_success_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/domain/entities/appointment_entity.dart';
import 'package:tpex_healthcare/presentation/screens/appointment/my_appointments_screen.dart';
import 'package:tpex_healthcare/presentation/screens/common/bottom_nav_bar.dart';

// BookingSuccessScreen is shown after an appointment is successfully created.
//
// It shows a confirmation message and the key appointment details.
// It also provides a way to go to the appointments list.
class BookingSuccessScreen extends StatelessWidget {
  final AppointmentEntity appointment;

  /// BookingSuccessScreen.
  const BookingSuccessScreen({
    super.key,
    required this.appointment,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Scaffold.
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Success icon
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle_outline,
                        color: Colors.green,
                        size: 60,
                      ),
                    ),
                    /// SizedBox.
                    const SizedBox(height: 24),

                    // Success message
                    Text(
                      'Appointment Booked!',
                      style: AppTextStyles.titleLarge.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    /// SizedBox.
                    const SizedBox(height: 16),

                    Text(
                      'Your appointment has been successfully booked. You will receive a confirmation email shortly.',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    /// SizedBox.
                    const SizedBox(height: 32),

                    // Appointment details card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Appointment Details',
                            style: AppTextStyles.titleSmall.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          /// SizedBox.
                          const SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.person,
                            label: 'Doctor',
                            value: appointment.doctor.name,
                          ),
                          /// SizedBox.
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            icon: Icons.calendar_today,
                            label: 'Date',
                            value: DateFormat('EEEE, MMMM d, y').format(appointment.dateTime),
                          ),
                          /// SizedBox.
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            icon: Icons.access_time,
                            label: 'Time',
                            value: appointment.timeSlot,
                          ),
                          /// SizedBox.
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            icon: Icons.attach_money,
                            label: 'Amount',
                            value: '₹${appointment.fee}',
                          ),
                          /// SizedBox.
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (_) => const BottomNavBar(initialIndex: 0),
                          ),
                          (route) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: AppColors.primary),
                        ),
                      ),
                      child: const Text('Back to Home'),
                    ),
                  ),
                  /// SizedBox.
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // Take user directly to their appointments list.
                        // We replace to avoid keeping the success screen in back stack.
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MyAppointmentsScreen(),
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
                      child: const Text(
                        'View My Appointments',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: Colors.grey[600],
        ),
        /// SizedBox.
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              /// SizedBox.
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
