import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/presentation/widgets/loading_indicator.dart';
import 'package:tpex_healthcare/services/appointment_service.dart';

class DoctorPatientHistoryScreen extends StatefulWidget {
  final String patientId;
  final String patientName;

  const DoctorPatientHistoryScreen({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<DoctorPatientHistoryScreen> createState() => _DoctorPatientHistoryScreenState();
}

class _DoctorPatientHistoryScreenState extends State<DoctorPatientHistoryScreen> {
  final AppointmentService _service = AppointmentService();
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Map<String, dynamic>> _load() {
    return _service.getMyDoctorPatientHistory(patientId: widget.patientId);
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  DateTime? _getAppointmentLocalDateTime(Map<String, dynamic> a) {
    final dateTimeRaw = a['dateTime'];
    final dateTime = dateTimeRaw is String
        ? DateTime.tryParse(dateTimeRaw)
        : dateTimeRaw is DateTime
            ? dateTimeRaw
            : null;
    return dateTime?.toLocal();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: LoadingIndicator());
            }

            if (snapshot.hasError) {
              final message = snapshot.error.toString().replaceFirst('Exception: ', '');
              return _ErrorState(message: message, onRetry: _refresh);
            }

            final data = snapshot.data ?? const {};
            final patient = (data['patient'] as Map?)?.cast<String, dynamic>() ?? const {};
            final fullName = (patient['fullName'] as String?) ?? widget.patientName;
            final email = (patient['email'] as String?) ?? '';
            final phone = (patient['phone'] as String?) ?? '';
            final gender = (patient['gender'] as String?) ?? '';
            final location = (patient['currentLocation'] as String?) ?? '';
            final dobRaw = patient['dob'];
            final dob = dobRaw is String ? DateTime.tryParse(dobRaw) : null;
            final age = dob == null ? null : (DateTime.now().difference(dob).inDays / 365.25).floor();
            final count = ((data['appointmentCount'] as num?) ?? 0).toInt();
            final appts = (data['appointments'] as List?)?.map((e) => (e as Map).cast<String, dynamic>()).toList() ??
                const <Map<String, dynamic>>[];

            final sorted = [...appts];
            sorted.sort((a, b) {
              final da = _getAppointmentLocalDateTime(a) ?? DateTime.fromMillisecondsSinceEpoch(0);
              final db = _getAppointmentLocalDateTime(b) ?? DateTime.fromMillisecondsSinceEpoch(0);
              return db.compareTo(da);
            });

            return Column(
              children: [
                Expanded(
                  child: sorted.isEmpty
                      ? const _EmptyState()
                      : RefreshIndicator(
                          onRefresh: _refresh,
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            itemCount: sorted.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final a = sorted[index];
                              final localDateTime = _getAppointmentLocalDateTime(a);
                              final dateText = localDateTime != null ? DateFormat('MMM d, y').format(localDateTime) : '';
                              final timeSlot = (a['timeSlot'] as String?) ?? '';
                              final status = (a['status'] as String?) ?? '';
                              final fee = ((a['fee'] as num?) ?? 0).toInt();
                              final consultationType = (a['consultationType'] as String?) ?? '';
                              final paymentStatus = (a['paymentStatus'] as String?) ?? '';
                              final paymentMethod = (a['paymentMethod'] as String?) ?? '';
                              final transactionId = (a['transactionId'] as String?) ?? '';
                              final notes = (a['notes'] as String?) ?? '';
                              final bookedForName = (a['patientName'] as String?) ?? 'Self';
                              final bookedForRelation = (a['patientRelation'] as String?) ?? '';
                              final bookedGender = (a['patientGender'] as String?) ?? '';
                              final bookedAge = (a['patientAge'] as num?)?.toInt();
                              final contactEmail = (a['patientContactEmail'] as String?) ?? '';
                              final contactPhone = (a['patientContactPhone'] as String?) ?? '';

                              final statusColor = status == 'confirmed'
                                  ? AppColors.success
                                  : status == 'cancelled'
                                      ? AppColors.error
                                      : AppColors.warning;

                              final title = [
                                if (dateText.isNotEmpty) dateText,
                                if (timeSlot.trim().isNotEmpty) timeSlot.trim(),
                              ].join(' • ');

                              final lines = <String>[
                                'Booked for: $bookedForName${bookedForRelation.trim().isNotEmpty ? ' (${bookedForRelation.toUpperCase()})' : ''}',
                                if (bookedGender.trim().isNotEmpty || bookedAge != null)
                                  [
                                    if (bookedGender.trim().isNotEmpty) 'Gender: ${bookedGender.trim()}',
                                    if (bookedAge != null) 'Age: $bookedAge',
                                  ].join('  •  '),
                                if (consultationType.trim().isNotEmpty || fee > 0)
                                  [
                                    if (consultationType.trim().isNotEmpty) 'Type: ${consultationType.trim()}',
                                    'Fee: ₹$fee',
                                  ].join('  •  '),
                                if (paymentStatus.trim().isNotEmpty || paymentMethod.trim().isNotEmpty)
                                  [
                                    if (paymentStatus.trim().isNotEmpty) 'Payment: ${paymentStatus.trim()}',
                                    if (paymentMethod.trim().isNotEmpty) paymentMethod.trim(),
                                  ].join('  •  '),
                                if (transactionId.trim().isNotEmpty) 'Txn: ${transactionId.trim()}',
                                if (contactPhone.trim().isNotEmpty || contactEmail.trim().isNotEmpty)
                                  [
                                    if (contactPhone.trim().isNotEmpty) 'Mobile: ${contactPhone.trim()}',
                                    if (contactEmail.trim().isNotEmpty) 'Email: ${contactEmail.trim()}',
                                  ].join('  •  '),
                                if (notes.trim().isNotEmpty) 'Notes: ${notes.trim()}',
                              ];

                              return Card(
                                elevation: 1,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                clipBehavior: Clip.antiAlias,
                                child: ListTile(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  title: Text(
                                    title.isEmpty ? 'Appointment' : title,
                                    style: AppTextStyles.titleSmall,
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      lines.join('\n'),
                                      style: AppTextStyles.bodySmall,
                                    ),
                                  ),
                                  isThreeLine: true,
                                  trailing: Text(
                                    status,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: statusColor,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'No appointments found',
          style: AppTextStyles.titleSmall.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message.isEmpty ? 'Failed to load patient history' : message,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => onRetry(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
