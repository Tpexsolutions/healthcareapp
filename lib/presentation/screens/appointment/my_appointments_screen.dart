/// lib\presentation\screens\appointment\my_appointments_screen.dart
///
/// Auto-generated documentation comments.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/domain/entities/appointment_entity.dart';
import 'package:tpex_healthcare/presentation/blocs/appointment/appointment_bloc.dart';
import 'package:tpex_healthcare/presentation/screens/doctor/doctor_detail_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/app_search_field.dart';
import 'package:tpex_healthcare/presentation/widgets/loading_indicator.dart';
import 'package:tpex_healthcare/services/appointment_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

// MyAppointmentsScreen shows the logged-in user's appointments.
//
// It uses AppointmentBloc to load appointments and render different states:
// - loading
// - error
// - empty
// - list of appointments
//
// AppointmentService is used for actions like cancel/reschedule.
class MyAppointmentsScreen extends StatefulWidget {
  /// MyAppointmentsScreen.
  const MyAppointmentsScreen({super.key});

  @override
  /// createState.
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

/// _MyAppointmentsScreenState.
class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  // Service used for appointment actions (cancel/reschedule).
  final AppointmentService _appointmentService = AppointmentService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  bool _isPatient = true;

  @override
  /// initState.
  void initState() {
    super.initState();
    // Ask the BLoC to load appointments when the screen opens.
    context.read<AppointmentBloc>().add(LoadAppointments());
    _loadRole();
  }

  void _onDebouncedSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRole() async {
    final role = (await StorageService.getUserRole())?.trim() ?? '';
    if (!mounted) return;
    setState(() {
      _isPatient = role != 'doctor';
    });
  }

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

  DateTime? _appointmentStartLocal(DateTime dateTime, String timeSlot) {
    final t = _parseTimeSlot(timeSlot);
    if (t == null) return null;
    return DateTime(dateTime.year, dateTime.month, dateTime.day, t.hour, t.minute);
  }

  Future<void> _handleAppointmentTap(AppointmentEntity appointment) async {
    if (!_isPatient) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: const Text('Do you want to book this appointment?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DoctorDetailScreen(doctor: appointment.doctor),
      ),
    );
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Scaffold.
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AppointmentBloc, AppointmentState>(
          builder: (context, state) {
          if (state is AppointmentLoading) {
            /// Center.
            return const Center(child: LoadingIndicator());
          }

          if (state is AppointmentError) {
            /// _buildErrorState.
            return _buildErrorState(context, state.message);
          }

          if (state is AppointmentsLoaded) {
            final appointments = state.appointments;

            final q = _searchQuery.trim().toLowerCase();
            final filtered = q.isEmpty
                ? appointments
                : appointments.where((a) {
                    final doctorName = a.doctor.name.toLowerCase();
                    final specialty = a.doctor.specialty.toLowerCase();
                    final education = a.doctor.education.toLowerCase();
                    final location = a.doctor.location.toLowerCase();
                    final status = a.status.toLowerCase();
                    final type = _formatConsultationType(a.consultationType).toLowerCase();
                    final patientName = a.patientName.toLowerCase();
                    final timeSlot = a.timeSlot.toLowerCase();
                    final date = DateFormat('MMM d, y').format(a.dateTime.toLocal()).toLowerCase();

                    return doctorName.contains(q) ||
                        specialty.contains(q) ||
                        education.contains(q) ||
                        location.contains(q) ||
                        status.contains(q) ||
                        type.contains(q) ||
                        patientName.contains(q) ||
                        timeSlot.contains(q) ||
                        date.contains(q);
                  }).toList(growable: false);

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: AppSearchField(
                    controller: _searchController,
                    hintText: 'Search appointments',
                    debounceDuration: const Duration(milliseconds: 250),
                    onDebouncedChanged: _onDebouncedSearchChanged,
                  ),
                ),
                Expanded(
                  child: appointments.isEmpty
                      ? _buildEmptyState(context)
                      : filtered.isEmpty
                          ? _searchQuery.trim().isNotEmpty
                              ? _SearchEmptyState(query: _searchQuery)
                              : const _FilteredEmptyState()
                          : _buildAppointmentsList(context, filtered),
                ),
              ],
            );
          }

          /// Center.
          return const Center(child: LoadingIndicator());
          },
        ),
      ),
    );
  }

  /// _buildEmptyState.
  Widget _buildEmptyState(BuildContext context) {
    /// Center.
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today_outlined, size: 64, color: Colors.grey[400]),
            /// SizedBox.
            const SizedBox(height: 16),
            Text(
              'No Appointments Yet',
              style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
            ),
            /// SizedBox.
            const SizedBox(height: 8),
            Text(
              'You don\'t have any appointments right now.',
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            /// SizedBox.
            const SizedBox(height: 24),
            SizedBox(
              width: 200,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Back', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// _buildErrorState.
  Widget _buildErrorState(BuildContext context, String message) {
    /// Center.
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            /// Icon.
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            /// SizedBox.
            const SizedBox(height: 16),
            Text(
              'Error Loading Appointments',
              style: AppTextStyles.titleSmall.copyWith(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            /// SizedBox.
            const SizedBox(height: 8),
            Text(message, style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
            /// SizedBox.
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.read<AppointmentBloc>().add(LoadAppointments()),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  /// _buildAppointmentsList.
  Widget _buildAppointmentsList(BuildContext context, List<AppointmentEntity> appointments) {
    /// RefreshIndicator.
    return RefreshIndicator(
      onRefresh: () async => context.read<AppointmentBloc>().add(LoadAppointments()),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: appointments.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _buildAppointmentTile(appointments[index]),
      ),
    );
  }

  /// _buildAppointmentTile.
  Widget _buildAppointmentTile(AppointmentEntity appointment) {
    final start = _appointmentStartLocal(appointment.dateTime, appointment.timeSlot);
    final now = DateTime.now();
    final scheduledStart = (start ?? appointment.dateTime).toLocal();
    final isUpcoming = scheduledStart.isAfter(now);

    final isConfirmed = appointment.status.toLowerCase() == 'confirmed';
    final canCancel = isUpcoming && isConfirmed;

    final canReschedule = canCancel &&
        scheduledStart.difference(now) >= const Duration(hours: 24) &&
        (appointment.rescheduleCount) < 1;

    final secondaryLine = appointment.doctor.location.trim().isNotEmpty
        ? appointment.doctor.location.trim()
        : appointment.doctor.education;

    /// Card.
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            ListTile(
              onTap: () => _handleAppointmentTap(appointment),
              title: Text(appointment.doctor.name, style: AppTextStyles.titleSmall),
              subtitle: Text(
                '${appointment.doctor.specialty} • $secondaryLine\n'
                '${DateFormat('MMM d, y').format(appointment.dateTime)} • ${appointment.timeSlot} • ${_formatConsultationType(appointment.consultationType)}\n'
                'Patient: ${appointment.patientName} • Payment: ${appointment.paymentStatus}',
                style: AppTextStyles.bodySmall,
              ),
              isThreeLine: true,
              trailing: Text(
                appointment.status,
                style: AppTextStyles.bodySmall.copyWith(
                  color: appointment.status == 'confirmed'
                      ? Colors.green
                      : appointment.status == 'cancelled'
                          ? Colors.red
                          : Colors.orange,
                ),
              ),
            ),
            if (canCancel || canReschedule)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Row(
                  children: [
                    if (canReschedule)
                      TextButton(
                        onPressed: () => _showRescheduleDialog(appointment),
                        child: const Text('Reschedule'),
                      ),
                    if (canReschedule && canCancel)
                      /// SizedBox.
                      const SizedBox(width: 8),
                    if (canCancel)
                      TextButton(
                        onPressed: () => _showCancelDialog(appointment),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                        child: const Text('Cancel'),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// _formatConsultationType.
  String _formatConsultationType(String value) {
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

  /// _showCancelDialog.
  Future<void> _showCancelDialog(AppointmentEntity appointment) async {
    // Optional reason textbox is passed to the backend (if provided) for audit/history.
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        /// AlertDialog.
        return AlertDialog(
          title: const Text('Cancel appointment?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Doctor: ${appointment.doctor.name}'),
              /// SizedBox.
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Yes, cancel'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;
    if (confirmed == true) {
      // Delegate cancellation to the bloc so UI refresh and error handling are centralized.
      // This keeps the screen simple (no local loading state) and ensures the
      // same logic is used across patient/doctor/admin UIs.
      context.read<AppointmentBloc>().add(
            CancelAppointment(
              appointmentId: appointment.id,
              reason: controller.text.trim().isEmpty ? null : controller.text.trim(),
            ),
          );
    }
  }

  /// _showRescheduleDialog.
  Future<void> _showRescheduleDialog(AppointmentEntity appointment) async {
    // Rescheduling flow:
    // 1) pick a new date
    // 2) fetch + pick an available time slot for that date
    // 3) dispatch reschedule event to the bloc
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: appointment.dateTime.isAfter(DateTime.now())
          ? appointment.dateTime
          : DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );

    if (pickedDate == null || !mounted) return;

    final selectedSlot = await _pickAvailableTimeSlot(
      doctorId: appointment.doctor.id,
      date: pickedDate,
    );

    if (selectedSlot == null || !mounted) return;

    final newDateTime = _combineDateAndSlot(pickedDate, selectedSlot);

    context.read<AppointmentBloc>().add(
          RescheduleAppointment(
            appointmentId: appointment.id,
            newDate: newDateTime,
            newTimeSlot: selectedSlot,
          ),
        );
  }

  /// _combineDateAndSlot.
  DateTime _combineDateAndSlot(DateTime date, String slot) {
    try {
      // Slots are stored/displayed as strings like "10:30 AM".
      // For backend update we also send an absolute DateTime (date + time).
      final parsed = DateFormat('hh:mm a').parseStrict(slot);
      /// DateTime.
      return DateTime(date.year, date.month, date.day, parsed.hour, parsed.minute);
    } catch (_) {
      // If parsing fails, fallback to date-only at midnight.
      /// DateTime.
      return DateTime(date.year, date.month, date.day);
    }
  }

  /// _pickAvailableTimeSlot.
  Future<String?> _pickAvailableTimeSlot({
    required String doctorId,
    required DateTime date,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        /// SafeArea.
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: FutureBuilder<Map<String, dynamic>>(
              future: _appointmentService.getAvailableSlots(
                doctorId: doctorId,
                date: date,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  /// SizedBox.
                  return const SizedBox(
                    height: 220,
                    child: Center(child: LoadingIndicator()),
                  );
                }

                if (snapshot.hasError) {
                  /// SizedBox.
                  return SizedBox(
                    height: 220,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Could not load slots',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        /// SizedBox.
                        const SizedBox(height: 10),
                        Text(
                          snapshot.error.toString().replaceFirst('Exception: ', ''),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                }

                final data = snapshot.data ?? const <String, dynamic>{};
                final slotsRaw = (data['slots'] as List?) ?? const [];
                final slots = slotsRaw.map((e) => e.toString()).toList(growable: false);

                if (slots.isEmpty) {
                  /// SizedBox.
                  return const SizedBox(
                    height: 220,
                    child: Center(child: Text('No slots available for this date')),
                  );
                }

                /// Column.
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Time Slot',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    /// SizedBox.
                    const SizedBox(height: 10),
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: slots.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final s = slots[index];
                          /// ListTile.
                          return ListTile(
                            title: Text(s),
                            onTap: () => Navigator.pop(context, s),
                          );
                        },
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
}

class _SearchEmptyState extends StatelessWidget {
  final String query;

  const _SearchEmptyState({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off_outlined, size: 64, color: AppColors.textTertiary),
            const SizedBox(height: 16),
            Text(
              'No results found',
              style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'No appointments match "$query"',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilteredEmptyState extends StatelessWidget {
  const _FilteredEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.calendar_today_outlined, size: 64, color: AppColors.textTertiary),
            const SizedBox(height: 16),
            Text(
              'No Appointments Found',
              style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'No appointments match the selected filter.',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
