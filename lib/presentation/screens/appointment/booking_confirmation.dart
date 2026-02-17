// booking_confirmation.dart
// - Booking confirmation screen UI
// - Confirmation details display
// - Success message
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';
import 'package:tpex_healthcare/presentation/screens/common/bottom_nav_bar.dart';

// BookingConfirmationScreen is shown after the app successfully books an appointment.
//
// It displays:
// - Doctor details
// - Date + time
// - Fee + payment method
// - Transaction id
//
// From here the user can go back to the HomeScreen.
class BookingConfirmationScreen extends StatelessWidget {
  final DoctorEntity doctor;
  final DateTime dateTime;
  final String timeSlot;
  final int fee;
  final String paymentMethod;
  final String transactionId;

  /// BookingConfirmationScreen.
  const BookingConfirmationScreen({
    super.key,
    required this.doctor,
    required this.dateTime,
    required this.timeSlot,
    required this.fee,
    required this.paymentMethod,
    required this.transactionId,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Scaffold.
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Confirmed'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Success Icon and Message
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Success Icon
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle,
                          size: 60,
                          color: Colors.green,
                        ),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 24),
                      // Success Message
                      const Text(
                        'Appointment Confirmed!',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      /// SizedBox.
                      const SizedBox(height: 8),
                      Text(
                        'Your appointment has been successfully booked',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      /// SizedBox.
                      const SizedBox(height: 40),
                      // Appointment Details Card
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Doctor Info
                              Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: doctor.photoUrl.startsWith('assets/')
                                        ? Image.asset(
                                            doctor.photoUrl,
                                            width: 60,
                                            height: 60,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              /// Container.
                                              return Container(
                                                width: 60,
                                                height: 60,
                                                color: Colors.grey[300],
                                                child: const Icon(Icons.person),
                                              );
                                            },
                                          )
                                        : Image.network(
                                            doctor.photoUrl,
                                            width: 60,
                                            height: 60,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              /// Container.
                                              return Container(
                                                width: 60,
                                                height: 60,
                                                color: Colors.grey[300],
                                                child: const Icon(Icons.person),
                                              );
                                            },
                                          ),
                                  ),
                                  /// SizedBox.
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          doctor.name,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        /// SizedBox.
                                        const SizedBox(height: 4),
                                        Text(
                                          doctor.specialty,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              /// Divider.
                              const Divider(height: 32),
                              // Appointment Details
                              _buildDetailRow(
                                icon: Icons.calendar_today,
                                label: 'Date',
                                value: DateFormat('EEEE, MMMM d, y').format(dateTime),
                              ),
                              /// SizedBox.
                              const SizedBox(height: 16),
                              _buildDetailRow(
                                icon: Icons.access_time,
                                label: 'Time',
                                value: timeSlot,
                              ),
                              /// SizedBox.
                              const SizedBox(height: 16),
                              _buildDetailRow(
                                icon: Icons.location_on,
                                label: 'Location',
                                value: doctor.location,
                              ),
                              /// SizedBox.
                              const SizedBox(height: 16),
                              _buildDetailRow(
                                icon: Icons.attach_money,
                                label: 'Fee',
                                value: '₹$fee',
                              ),
                              /// SizedBox.
                              const SizedBox(height: 16),
                              _buildDetailRow(
                                icon: Icons.payment,
                                label: 'Payment Method',
                                value: paymentMethod,
                              ),
                              /// SizedBox.
                              const SizedBox(height: 16),
                              _buildDetailRow(
                                icon: Icons.receipt_long,
                                label: 'Transaction ID',
                                value: transactionId,
                              ),
                            ],
                          ),
                        ),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 24),
                      // Info Message
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: AppColors.primary,
                            ),
                            /// SizedBox.
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'You will receive a confirmation notification before your appointment.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Action Buttons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                    onPressed: () {
                      // Clear the navigation stack so user returns to the main
                      // app flow and can't accidentally re-open the payment flow.
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BottomNavBar(initialIndex: 0),
                        ),
                        (route) => false,
                      );
                    },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Back to Doctors',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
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
      children: [
        Icon(
          icon,
          size: 20,
          color: AppColors.primary,
        ),
        /// SizedBox.
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              /// SizedBox.
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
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
