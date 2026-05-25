import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/domain/entities/appointment_entity.dart';
import 'package:tpex_healthcare/presentation/blocs/appointment/appointment_bloc.dart';
import 'package:tpex_healthcare/presentation/screens/doctor/doctor_detail_screen.dart';
import 'package:tpex_healthcare/presentation/screens/chat/chat_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/app_search_field.dart';
import 'package:tpex_healthcare/presentation/widgets/loading_indicator.dart';
import 'package:tpex_healthcare/services/chat_service.dart';

class MyAppointmentsTabScreen extends StatefulWidget {
  const MyAppointmentsTabScreen({super.key});

  @override
  State<MyAppointmentsTabScreen> createState() => _MyAppointmentsTabScreenState();
}

class _MyAppointmentsTabScreenState extends State<MyAppointmentsTabScreen> {
  String _typeFilter = 'today';
  List<AppointmentEntity> _cachedAppointments = const [];
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<AppointmentBloc>().add(LoadAppointments());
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

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  DateTime _startOfDay(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  bool _isInLastFiveDaysOrFuture(DateTime dt, DateTime now) {
    final start = _startOfDay(now).subtract(const Duration(days: 4));
    return dt.isAfter(start) || dt.isAtSameMomentAs(start);
  }

  List<AppointmentEntity> _filterToday(List<AppointmentEntity> appointments) {
    final now = DateTime.now();
    return appointments.where((a) => _isSameDay(a.dateTime.toLocal(), now)).toList(growable: false);
  }

  List<AppointmentEntity> _filterInClinic(List<AppointmentEntity> appointments) {
    final now = DateTime.now();
    return appointments.where((a) {
      final dt = a.dateTime.toLocal();
      if (!_isInLastFiveDaysOrFuture(dt, now)) return false;
      return a.consultationType.trim().toLowerCase() == 'in_clinic';
    }).toList(growable: false);
  }

  List<AppointmentEntity> _filterOnline(List<AppointmentEntity> appointments) {
    final now = DateTime.now();
    return appointments.where((a) {
      final dt = a.dateTime.toLocal();
      if (!_isInLastFiveDaysOrFuture(dt, now)) return false;
      final t = a.consultationType.trim().toLowerCase();
      return t == 'online_chat' || t == 'online_video';
    }).toList(growable: false);
  }

  List<AppointmentEntity> _applyTypeFilter(List<AppointmentEntity> appointments) {
    switch (_typeFilter) {
      case 'in_clinic':
        return _filterInClinic(appointments);
      case 'online':
        return _filterOnline(appointments);
      case 'today':
      default:
        return _filterToday(appointments);
    }
  }

  Future<void> _handleAppointmentTap(AppointmentEntity appointment) async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DoctorDetailScreen(doctor: appointment.doctor),
      ),
    );
  }

  Future<void> _refresh() async {
    context.read<AppointmentBloc>().add(LoadAppointments());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<AppointmentBloc, AppointmentState>(
          listener: (context, state) {
            if (state is AppointmentsLoaded) {
              _cachedAppointments = state.appointments;
            }
          },
          builder: (context, state) {
            final hasCache = _cachedAppointments.isNotEmpty;

            if (state is AppointmentLoading && !hasCache) {
              return const Center(child: LoadingIndicator());
            }

            if (state is AppointmentError && !hasCache) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                      const SizedBox(height: 16),
                      Text(
                        'Error Loading Appointments',
                        style: AppTextStyles.titleSmall.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.message,
                        style: AppTextStyles.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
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

            final appointments = state is AppointmentsLoaded ? state.appointments : _cachedAppointments;
            final typeFiltered = _applyTypeFilter(appointments);

            final q = _searchQuery.trim().toLowerCase();
            final filtered = q.isEmpty
                ? typeFiltered
                : typeFiltered.where((a) {
                    final doctorName = a.doctor.name.toLowerCase();
                    final specialty = a.doctor.specialty.toLowerCase();
                    final location = a.doctor.location.toLowerCase();
                    final status = a.status.toLowerCase();
                    final type = a.consultationType.toLowerCase();
                    final patientName = a.patientName.toLowerCase();
                    final timeSlot = a.timeSlot.toLowerCase();
                    final date = DateFormat('MMM d, y').format(a.dateTime.toLocal()).toLowerCase();

                    return doctorName.contains(q) ||
                        specialty.contains(q) ||
                        location.contains(q) ||
                        status.contains(q) ||
                        type.contains(q) ||
                        patientName.contains(q) ||
                        timeSlot.contains(q) ||
                        date.contains(q);
                  }).toList(growable: false);

            return Column(
              children: [
                // Search bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: AppSearchField(
                    controller: _searchController,
                    hintText: 'Search by doctor, specialty, status...',
                    debounceDuration: const Duration(milliseconds: 250),
                    onDebouncedChanged: _onDebouncedSearchChanged,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('Today'),
                          selected: _typeFilter == 'today',
                          showCheckmark: true,
                          checkmarkColor: AppColors.primary,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          backgroundColor: AppColors.surface,
                          selectedColor: AppColors.primarySoft,
                          labelStyle: AppTextStyles.titleSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                            side: BorderSide(
                              color: AppColors.primary,
                              width: 1.25,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                          onSelected: (_) => setState(() => _typeFilter = 'today'),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('In-Clinic'),
                          selected: _typeFilter == 'in_clinic',
                          showCheckmark: true,
                          checkmarkColor: AppColors.primary,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          backgroundColor: AppColors.surface,
                          selectedColor: AppColors.primarySoft,
                          labelStyle: AppTextStyles.titleSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                            side: BorderSide(
                              color: AppColors.primary,
                              width: 1.25,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                          onSelected: (_) => setState(() => _typeFilter = 'in_clinic'),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Online'),
                          selected: _typeFilter == 'online',
                          showCheckmark: true,
                          checkmarkColor: AppColors.primary,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          backgroundColor: AppColors.surface,
                          selectedColor: AppColors.primarySoft,
                          labelStyle: AppTextStyles.titleSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                            side: BorderSide(
                              color: AppColors.primary,
                              width: 1.25,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                          onSelected: (_) => setState(() => _typeFilter = 'online'),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? _searchQuery.trim().isNotEmpty
                          ? _SearchEmptyState(query: _searchQuery)
                          : const _FilteredEmptyState()
                      : _AppointmentsList(
                          appointments: filtered,
                          onRefresh: _refresh,
                          onTap: _handleAppointmentTap,
                        ),
                ),
              ],
            );
          },
        )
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
              'No appointments match the selected section.',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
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

class _AppointmentsList extends StatelessWidget {
  final List<AppointmentEntity> appointments;
  final Future<void> Function() onRefresh;
  final ValueChanged<AppointmentEntity> onTap;

  static final ChatService _chatService = ChatService();

  const _AppointmentsList({
    required this.appointments,
    required this.onRefresh,
    required this.onTap,
  });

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

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No appointments found'),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        key: const PageStorageKey<String>('my_appointments_tab_list'),
        padding: const EdgeInsets.all(16),
        itemCount: appointments.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final appointment = appointments[index];
          final t = appointment.consultationType.trim().toLowerCase();
          final isOnline = t == 'online_chat' || t == 'online_video';
          final isCancelled = appointment.status.trim().toLowerCase() == 'cancelled';
          final secondaryLine = appointment.doctor.location.trim().isNotEmpty
              ? appointment.doctor.location.trim()
              : appointment.doctor.education;

          return Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  ListTile(
                    onTap: () => onTap(appointment),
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
                  if (isOnline && !isCancelled)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                      child: Row(
                        children: [
                          TextButton.icon(
                            onPressed: () async {
                              try {
                                final res = await _chatService.createOrGetConversation(
                                  doctorId: appointment.doctor.id,
                                );
                                final c = (res['conversation'] as Map).cast<String, dynamic>();
                                final peer = (c['peer'] as Map).cast<String, dynamic>();
                                final me = (c['me'] as Map?)?.cast<String, dynamic>() ?? const {};
                                if (!context.mounted) return;
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ChatScreen(
                                      conversationId: (c['id'] ?? '').toString(),
                                      peerRole: (peer['role'] ?? '').toString(),
                                      peerProfileId: (peer['id'] ?? '').toString(),
                                      peerName: (peer['fullName'] ?? '').toString(),
                                      peerPhotoUrl: (peer['photoUrl'] as String?),
                                      myRole: (me['role'] ?? '').toString(),
                                      myProfileId: (me['id'] ?? '').toString(),
                                    ),
                                  ),
                                );
                              } catch (e) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
                                );
                              }
                            },
                            icon: const Icon(Icons.chat_bubble_outline, size: 18),
                            label: const Text('Chat'),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
