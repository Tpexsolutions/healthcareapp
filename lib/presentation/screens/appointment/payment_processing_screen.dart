import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/data/models/appointment_model.dart';
import 'package:tpex_healthcare/presentation/screens/appointment/booking_success_screen.dart';
import 'package:tpex_healthcare/services/appointment_service.dart';

class PaymentProcessingScreen extends StatefulWidget {
  final String appointmentId;

  const PaymentProcessingScreen({
    super.key,
    required this.appointmentId,
  });

  @override
  State<PaymentProcessingScreen> createState() => _PaymentProcessingScreenState();
}

class _PaymentProcessingScreenState extends State<PaymentProcessingScreen> {
  final AppointmentService _appointmentService = AppointmentService();

  Timer? _timer;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _pollOnce();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _pollOnce());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _pollOnce() async {
    try {
      final res = await _appointmentService.getAppointmentById(appointmentId: widget.appointmentId);
      final appt = (res['appointment'] as Map?)?.cast<String, dynamic>();
      if (appt == null) {
        throw Exception('Appointment not found');
      }

      final status = (appt['status'] as String?)?.toLowerCase() ?? 'pending';
      final paymentStatus = (appt['paymentStatus'] as String?)?.toLowerCase() ?? 'pending';

      if (!mounted) return;

      if (status == 'confirmed' && paymentStatus == 'paid') {
        _timer?.cancel();
        final entity = AppointmentModel.fromJson(appt).toEntity();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BookingSuccessScreen(appointment: entity),
          ),
        );
        return;
      }

      if (status == 'cancelled' || paymentStatus == 'failed') {
        _timer?.cancel();
        setState(() {
          _loading = false;
          _error = 'Payment failed or appointment cancelled';
        });
        return;
      }

      setState(() {
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Processing Payment'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: AppColors.primary),
              const SizedBox(height: 16),
              const Text(
                'Please wait while we confirm your payment...',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              if (_loading) const SizedBox.shrink(),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _pollOnce,
                  child: const Text('Retry'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
