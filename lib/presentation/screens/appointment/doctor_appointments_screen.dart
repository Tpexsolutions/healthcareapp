/// lib\presentation\screens\appointment\doctor_appointments_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/presentation/screens/chat/chat_room_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/loading_indicator.dart';
import 'package:tpex_healthcare/services/appointment_service.dart';
import 'package:tpex_healthcare/services/chat_service.dart';

// DoctorAppointmentsScreen shows appointments for the currently logged-in doctor.
//
// Data is loaded from the backend using AppointmentService.getMyDoctorAppointments().
// The screen supports pull-to-refresh.
class DoctorAppointmentsScreen extends StatefulWidget {
  /// DoctorAppointmentsScreen.
  const DoctorAppointmentsScreen({super.key});

  @override
  /// createState.
  State<DoctorAppointmentsScreen> createState() => _DoctorAppointmentsScreenState();
}

/// _DoctorAppointmentsScreenState.
class _DoctorAppointmentsScreenState extends State<DoctorAppointmentsScreen> {
  final AppointmentService _service = AppointmentService();
  late Future<List<Map<String, dynamic>>> _future;
  String _typeFilter = 'all';

  @override
  /// initState.
  void initState() {
    super.initState();
    // Load appointments when the screen opens.
    _future = _load();
  }

  /// _load.
  Future<List<Map<String, dynamic>>> _load() async {
    // Backend response shape:
    // { appointments: [ { patient: {...}, dateTime: ..., timeSlot: ..., status: ... } ] }
    final res = await _service.getMyDoctorAppointments();
    final raw = (res['appointments'] as List?) ?? const [];
    return raw.map((e) => (e as Map).cast<String, dynamic>()).toList(growable: false);
  }

  /// _refresh.
  Future<void> _refresh() async {
    // Reload appointments and wait for the new future.
    setState(() {
      _future = _load();
    });
    await _future;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Scaffold.
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              /// Center.
              return const Center(child: LoadingIndicator());
            }

            if (snapshot.hasError) {
              /// _ErrorState.
              return _ErrorState(
                message: snapshot.error.toString().replaceFirst('Exception: ', ''),
                onRetry: _refresh,
              );
            }

            final appointments = snapshot.data ?? const [];
            if (appointments.isEmpty) {
              /// _EmptyState.
              return const _EmptyState();
            }

            final filtered = appointments.where((a) {
              final dateTimeRaw = a['dateTime'];
              final dateTime = dateTimeRaw is String
                  ? DateTime.tryParse(dateTimeRaw)
                  : dateTimeRaw is DateTime
                      ? dateTimeRaw
                      : null;
              final localDateTime = dateTime?.toLocal();

              final raw = (a['consultationType'] as String?) ?? 'in_clinic';
              final type = raw.trim().toLowerCase();
              switch (_typeFilter) {
                case 'today':
                  if (localDateTime == null) return false;
                  return _isSameDay(localDateTime, DateTime.now());
                case 'in_clinic':
                  return type == 'in_clinic';
                case 'online':
                  return type == 'online_chat' || type == 'online_video';
                case 'all':
                default:
                  return true;
              }
            }).toList(growable: false);

            /// RefreshIndicator.
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          selected: _typeFilter == 'all',
                          showCheckmark: true,
                          checkmarkColor: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          selectedColor: AppColors.primarySoft,
                          labelStyle: AppTextStyles.titleSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: AppColors.primary,
                              width: 1.4,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          onSelected: (_) => setState(() => _typeFilter = 'all'),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Today'),
                          selected: _typeFilter == 'today',
                          showCheckmark: true,
                          checkmarkColor: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          selectedColor: AppColors.primarySoft,
                          labelStyle: AppTextStyles.titleSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: AppColors.primary,
                              width: 1.4,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          onSelected: (_) => setState(() => _typeFilter = 'today'),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('In-clinic'),
                          selected: _typeFilter == 'in_clinic',
                          showCheckmark: true,
                          checkmarkColor: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          selectedColor: AppColors.primarySoft,
                          labelStyle: AppTextStyles.titleSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: AppColors.primary,
                              width: 1.4,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          onSelected: (_) => setState(() => _typeFilter = 'in_clinic'),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Online Consultant'),
                          selected: _typeFilter == 'online',
                          showCheckmark: true,
                          checkmarkColor: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          selectedColor: AppColors.primarySoft,
                          labelStyle: AppTextStyles.titleSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: AppColors.primary,
                              width: 1.4,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          onSelected: (_) => setState(() => _typeFilter = 'online'),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? const _EmptyState()
                      : RefreshIndicator(
                          onRefresh: _refresh,
                          child: ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, index) => _DoctorAppointmentTile(filtered[index]),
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

/// _DoctorAppointmentTile.
class _DoctorAppointmentTile extends StatelessWidget {
  final Map<String, dynamic> appointment;

  /// _DoctorAppointmentTile.
  const _DoctorAppointmentTile(this.appointment);

  @override
  /// build.
  Widget build(BuildContext context) {
    // `patient` is the account owner who booked.
    // The actual "booked for" name may be different (e.g. family member).
    final patient = (appointment['patient'] as Map?)?.cast<String, dynamic>() ?? const {};

    final patientFullName = (patient['fullName'] as String?) ?? '';
    final patientPhone = (patient['phone'] as String?) ?? '';
    final patientEmail = (patient['email'] as String?) ?? '';

    final bookedForName = (appointment['patientName'] as String?) ?? 'Self';
    final relation = (appointment['patientRelation'] as String?) ?? 'self';

    final relationLower = relation.trim().toLowerCase();
    final bookedLower = bookedForName.trim().toLowerCase();
    // Build a user-friendly line depending on relation.
    final bookedForLine = (relationLower == 'self' || relationLower.isEmpty)
        ? 'Booked for: ${bookedLower == 'self' ? 'Self' : bookedForName}'
        : 'Booked for: $bookedForName (${relation.toUpperCase()})';

    // Backend may return dateTime as an ISO string or a DateTime depending on client.
    // We handle both formats defensively.
    final dateTimeRaw = appointment['dateTime'];
    final dateTime = dateTimeRaw is String
        ? DateTime.tryParse(dateTimeRaw)
        : dateTimeRaw is DateTime
            ? dateTimeRaw
            : null;

    final rawType = (appointment['consultationType'] as String?) ?? 'in_clinic';
    final type = rawType.trim().toLowerCase();
    final consultationLabel = (type == 'online_chat' || type == 'online_video')
        ? 'Online Consultant'
        : 'In-clinic';

    final canChat = type == 'online_chat' || type == 'online_video';
    final patientId = (patient['id'] as String?) ?? '';

    final localDateTime = dateTime?.toLocal();

    final timeSlot = (appointment['timeSlot'] as String?) ?? '';
    final status = (appointment['status'] as String?) ?? '';
    final fee = ((appointment['fee'] as num?) ?? 0).toInt();

    final statusColor = status == 'confirmed'
        ? AppColors.success
        : status == 'cancelled'
            ? AppColors.error
            : AppColors.warning;

    final formattedDate = localDateTime != null
        ? DateFormat('MMM d, y').format(localDateTime)
        : '';

    /// Card.
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: !canChat
            ? null
            : () async {
                try {
                  if (patientId.trim().isEmpty) {
                    throw Exception('Patient not found');
                  }

                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => const Center(child: CircularProgressIndicator()),
                  );

                  final res = await ChatService().createOrGetConversation(patientId: patientId);
                  final convRaw = res['conversation'];
                  if (convRaw is! Map) {
                    throw Exception('Failed to open chat');
                  }

                  if (context.mounted) {
                    Navigator.of(context).pop();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatRoomScreen(conversation: convRaw.cast<String, dynamic>()),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    Navigator.of(context, rootNavigator: true).maybePop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
                    );
                  }
                }
              },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    patientFullName.isNotEmpty ? patientFullName : 'Patient',
                    style: AppTextStyles.titleSmall,
                  ),
                ),
              ],
            ),
            subtitle: Text(
              '${formattedDate.isNotEmpty ? formattedDate : ''}${formattedDate.isNotEmpty && timeSlot.isNotEmpty ? ' • ' : ''}$timeSlot${timeSlot.isNotEmpty ? ' • ' : ''}$consultationLabel\n'
              '$bookedForLine\n'
              '${patientPhone.isNotEmpty ? patientPhone : ''}${patientPhone.isNotEmpty && patientEmail.isNotEmpty ? ' • ' : ''}${patientEmail.isNotEmpty ? patientEmail : ''}\n'
              'Fee: ₹$fee',
              style: AppTextStyles.bodySmall,
            ),
            isThreeLine: true,
            trailing: Text(
              status,
              style: AppTextStyles.bodySmall.copyWith(color: statusColor),
            ),
          ),
        ),
      ),
    );
  }
}

/// _EmptyState.
class _EmptyState extends StatelessWidget {
  /// _EmptyState.
  const _EmptyState();

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Center.
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.calendar_today_outlined, size: 64, color: AppColors.textTertiary),
            /// SizedBox.
            const SizedBox(height: 16),
            Text(
              'No Appointments Yet',
              style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
            ),
            /// SizedBox.
            const SizedBox(height: 8),
            Text(
              'Patients have not booked any appointments with you yet.',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// _ErrorState.
class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  /// _ErrorState.
  const _ErrorState({required this.message, required this.onRetry});

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Center.
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            /// Icon.
            const Icon(Icons.error_outline, size: 64, color: AppColors.error),
            /// SizedBox.
            const SizedBox(height: 16),
            Text(
              'Error Loading Appointments',
              style: AppTextStyles.titleSmall.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
            /// SizedBox.
            const SizedBox(height: 8),
            Text(message, style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
            /// SizedBox.
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
