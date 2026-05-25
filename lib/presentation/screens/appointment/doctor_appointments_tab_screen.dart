import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/presentation/widgets/loading_indicator.dart';
import 'package:tpex_healthcare/presentation/widgets/app_search_field.dart';
import 'package:tpex_healthcare/services/appointment_service.dart';
import 'package:tpex_healthcare/services/chat_service.dart';
import 'package:tpex_healthcare/services/chat_socket_service.dart';
import 'package:tpex_healthcare/presentation/screens/chat/chat_screen.dart';

class DoctorAppointmentsTabScreen extends StatefulWidget {
  const DoctorAppointmentsTabScreen({super.key});

  @override
  State<DoctorAppointmentsTabScreen> createState() => _DoctorAppointmentsTabScreenState();
}

class _FilteredEmptyState extends StatelessWidget {
  const _FilteredEmptyState();

  @override
  Widget build(BuildContext context) {
    return const _EmptyState();
  }
}

class _DoctorAppointmentsTabScreenState extends State<DoctorAppointmentsTabScreen> {
  final AppointmentService _service = AppointmentService();
  final ChatSocketService _socket = ChatSocketService();
  StreamSubscription<Map<String, dynamic>>? _appointmentChangedSub;
  late Future<List<Map<String, dynamic>>> _future;
  String _typeFilter = 'today';
  List<Map<String, dynamic>> _cachedAppointments = const [];
  bool _refreshInProgress = false;
  bool _hasLoadedFromNetwork = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  List<Map<String, dynamic>> _mergeAppointmentLists(
    List<Map<String, dynamic>> base,
    List<Map<String, dynamic>> overrides,
  ) {
    final byId = <String, Map<String, dynamic>>{};
    final order = <String>[];

    for (final a in base) {
      final id = (a['id'] ?? '').toString();
      if (id.isEmpty) continue;
      if (!byId.containsKey(id)) order.add(id);
      byId[id] = a;
    }

    for (final a in overrides) {
      final id = (a['id'] ?? '').toString();
      if (id.isEmpty) continue;
      if (!byId.containsKey(id)) {
        order.insert(0, id);
      }
      byId[id] = a;
    }

    return order.map((id) => byId[id]!).toList(growable: false);
  }

  void _applyAppointmentSocketUpdate(Map<String, dynamic> data) {
    final appointmentRaw = data['appointment'];
    if (appointmentRaw is! Map) {
      unawaited(_refresh());
      return;
    }

    final appointment = appointmentRaw.cast<String, dynamic>();
    final id = (appointment['id'] ?? '').toString().trim();
    if (id.isEmpty) return;

    if (!mounted) return;
    setState(() {
      final list = List<Map<String, dynamic>>.from(_cachedAppointments);
      final idx = list.indexWhere((a) => (a['id'] ?? '').toString() == id);
      if (idx >= 0) {
        list[idx] = appointment;
      } else {
        list.insert(0, appointment);
      }
      _cachedAppointments = list;
    });
  }

  @override
  void initState() {
    super.initState();
    _future = _load();

    unawaited(
      _socket.connect().catchError((_) {}),
    );

    _appointmentChangedSub = _socket.onAppointmentChanged.listen((data) {
      if (!mounted) return;
      _applyAppointmentSocketUpdate(data);
    });
  }

  void _onDebouncedSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
  }

  @override
  void dispose() {
    _appointmentChangedSub?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  DateTime _startOfDay(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isInLastFiveDaysOrFuture(DateTime dt, DateTime now) {
    final start = _startOfDay(now).subtract(const Duration(days: 4));
    return dt.isAfter(start) || dt.isAtSameMomentAs(start);
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final res = await _service.getMyDoctorAppointments();
    final raw = (res['appointments'] as List?) ?? const [];
    return raw.map((e) => (e as Map).cast<String, dynamic>()).toList(growable: false);
  }

  Future<void> _refresh() async {
    if (_refreshInProgress) return;
    _refreshInProgress = true;
    try {
      setState(() {
        _future = _load();
      });
      await _future;
    } finally {
      _refreshInProgress = false;
    }
  }

  Future<void> _cancelAppointment(Map<String, dynamic> appointment) async {
    final appointmentId = (appointment['id'] as String?) ?? '';
    if (appointmentId.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment not found')),
      );
      return;
    }

    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cancel appointment?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Optional reason'),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  hintText: 'Reason (optional)',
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
    if (confirmed != true) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      await _service.cancelAppointment(
        appointmentId: appointmentId,
        reason: controller.text.trim().isEmpty ? null : controller.text.trim(),
      );

      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).maybePop();
      await _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment cancelled')),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).maybePop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  List<Map<String, dynamic>> _filterToday(List<Map<String, dynamic>> appointments) {
    final now = DateTime.now();
    return appointments.where((a) {
      final dateTimeRaw = a['dateTime'];
      final dateTime = dateTimeRaw is String
          ? DateTime.tryParse(dateTimeRaw)
          : dateTimeRaw is DateTime
              ? dateTimeRaw
              : null;
      final local = dateTime?.toLocal();
      if (local == null) return false;
      return _isSameDay(local, now);
    }).toList(growable: false);
  }

  List<Map<String, dynamic>> _filterInClinic(List<Map<String, dynamic>> appointments) {
    final now = DateTime.now();
    return appointments.where((a) {
      final dateTimeRaw = a['dateTime'];
      final dateTime = dateTimeRaw is String
          ? DateTime.tryParse(dateTimeRaw)
          : dateTimeRaw is DateTime
              ? dateTimeRaw
              : null;
      final local = dateTime?.toLocal();
      if (local == null) return false;
      if (!_isInLastFiveDaysOrFuture(local, now)) return false;

      final rawType = (a['consultationType'] as String?) ?? 'in_clinic';
      final type = rawType.trim().toLowerCase();
      return type == 'in_clinic';
    }).toList(growable: false);
  }

  List<Map<String, dynamic>> _filterOnline(List<Map<String, dynamic>> appointments) {
    final now = DateTime.now();
    return appointments.where((a) {
      final dateTimeRaw = a['dateTime'];
      final dateTime = dateTimeRaw is String
          ? DateTime.tryParse(dateTimeRaw)
          : dateTimeRaw is DateTime
              ? dateTimeRaw
              : null;
      final local = dateTime?.toLocal();
      if (local == null) return false;
      if (!_isInLastFiveDaysOrFuture(local, now)) return false;

      final rawType = (a['consultationType'] as String?) ?? 'in_clinic';
      final type = rawType.trim().toLowerCase();
      return type == 'online_chat' || type == 'online_video';
    }).toList(growable: false);
  }

  List<Map<String, dynamic>> _applyTypeFilter(List<Map<String, dynamic>> appointments) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _future,
          builder: (context, snapshot) {
            final hasCache = _cachedAppointments.isNotEmpty;
            if (snapshot.connectionState != ConnectionState.done && !hasCache) {
              return const Center(child: LoadingIndicator());
            }

            if (snapshot.hasError) {
              if (!hasCache) {
                return _ErrorState(
                  message: snapshot.error.toString().replaceFirst('Exception: ', ''),
                  onRetry: _refresh,
                );
              }
            }

            if (snapshot.hasData && (!_hasLoadedFromNetwork || _refreshInProgress)) {
              final network = snapshot.data ?? const [];
              _cachedAppointments = _hasLoadedFromNetwork
                  ? network
                  : _mergeAppointmentLists(network, _cachedAppointments);
              _hasLoadedFromNetwork = true;
            }

            final appointments = _cachedAppointments;

            final typeFiltered = _applyTypeFilter(appointments);

            final q = _searchQuery.trim().toLowerCase();
            final filtered = q.isEmpty
                ? typeFiltered
                : typeFiltered.where((a) {
                    final patient = (a['patient'] as Map?)?.cast<String, dynamic>() ?? const {};
                    final patientName = (patient['fullName'] as String? ?? '').toLowerCase();
                    final patientPhone = (patient['phone'] as String? ?? '').toLowerCase();
                    final patientEmail = (patient['email'] as String? ?? '').toLowerCase();
                    final bookedFor = (a['patientName'] as String? ?? '').toLowerCase();
                    final status = (a['status'] as String? ?? '').toLowerCase();
                    final type = (a['consultationType'] as String? ?? '').toLowerCase();
                    final timeSlot = (a['timeSlot'] as String? ?? '').toLowerCase();

                    final dateTimeRaw = a['dateTime'];
                    final dateTime = dateTimeRaw is String
                        ? DateTime.tryParse(dateTimeRaw)
                        : dateTimeRaw is DateTime
                            ? dateTimeRaw
                            : null;
                    final dateStr = dateTime != null
                        ? DateFormat('MMM d, y').format(dateTime.toLocal()).toLowerCase()
                        : '';

                    return patientName.contains(q) ||
                        patientPhone.contains(q) ||
                        patientEmail.contains(q) ||
                        bookedFor.contains(q) ||
                        status.contains(q) ||
                        type.contains(q) ||
                        timeSlot.contains(q) ||
                        dateStr.contains(q);
                  }).toList(growable: false);

            return Column(
              children: [
                // Search bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: AppSearchField(
                    controller: _searchController,
                    hintText: 'Search by patient, status, type...',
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
                      : _DoctorAppointmentsList(
                          appointments: filtered,
                          onRefresh: _refresh,
                          onCancel: _cancelAppointment,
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

class _DoctorAppointmentsList extends StatelessWidget {
  final List<Map<String, dynamic>> appointments;
  final Future<void> Function() onRefresh;
  final void Function(Map<String, dynamic> appointment) onCancel;

  const _DoctorAppointmentsList({
    required this.appointments,
    required this.onRefresh,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) {
      return const _EmptyState();
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        key: const PageStorageKey<String>('doctor_appointments_tab_list'),
        padding: const EdgeInsets.all(16),
        itemCount: appointments.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _DoctorAppointmentTile(
          appointments[index],
          onCancel: onCancel,
        ),
      ),
    );
  }
}

class _DoctorAppointmentTile extends StatelessWidget {
  final Map<String, dynamic> appointment;
  final void Function(Map<String, dynamic> appointment) onCancel;

  static final ChatService _chatService = ChatService();

  const _DoctorAppointmentTile(
    this.appointment, {
    required this.onCancel,
  });

  DateTime _startOfDay(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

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

  DateTime? _appointmentStartLocal(DateTime? localDateTime, String timeSlot) {
    if (localDateTime == null) return null;
    final t = _parseTimeSlot(timeSlot);
    if (t == null) return null;
    return DateTime(
      localDateTime.year,
      localDateTime.month,
      localDateTime.day,
      t.hour,
      t.minute,
    );
  }

  bool _isCancellable(DateTime? localDateTime, String timeSlot, String status) {
    if (status.trim().toLowerCase() != 'confirmed') return false;
    final start = _appointmentStartLocal(localDateTime, timeSlot);
    if (start != null) return DateTime.now().isBefore(start);

    if (localDateTime == null) return false;
    final todayStart = _startOfDay(DateTime.now());
    final apptDayStart = _startOfDay(localDateTime);
    return apptDayStart.isAtSameMomentAs(todayStart) || apptDayStart.isAfter(todayStart);
  }

  @override
  Widget build(BuildContext context) {
    final patient = (appointment['patient'] as Map?)?.cast<String, dynamic>() ?? const {};

    final patientFullName = (patient['fullName'] as String?) ?? '';
    final patientPhone = (patient['phone'] as String?) ?? '';
    final patientEmail = (patient['email'] as String?) ?? '';

    final bookedForName = (appointment['patientName'] as String?) ?? 'Self';
    final relation = (appointment['patientRelation'] as String?) ?? 'self';

    final relationLower = relation.trim().toLowerCase();
    final bookedLower = bookedForName.trim().toLowerCase();
    final bookedForLine = (relationLower == 'self' || relationLower.isEmpty)
        ? 'Booked for: ${bookedLower == 'self' ? 'Self' : bookedForName}'
        : 'Booked for: $bookedForName (${relation.toUpperCase()})';

    final dateTimeRaw = appointment['dateTime'];
    final dateTime = dateTimeRaw is String
        ? DateTime.tryParse(dateTimeRaw)
        : dateTimeRaw is DateTime
            ? dateTimeRaw
            : null;

    final rawType = (appointment['consultationType'] as String?) ?? 'in_clinic';
    final type = rawType.trim().toLowerCase();
    final consultationLabel = (type == 'online_chat' || type == 'online_video') ? 'Online' : 'In-clinic';
    final isOnline = type == 'online_chat' || type == 'online_video';

    final timeSlot = (appointment['timeSlot'] as String?) ?? '';
    final status = (appointment['status'] as String?) ?? '';

    final isCancelled = status.trim().toLowerCase() == 'cancelled';

    final localDateTime = dateTime?.toLocal();
    final fee = ((appointment['fee'] as num?) ?? 0).toInt();

    final canCancel = _isCancellable(localDateTime, timeSlot, status);

    final statusColor = status == 'confirmed'
        ? AppColors.success
        : status == 'cancelled'
            ? AppColors.error
            : AppColors.warning;

    final formattedDate = localDateTime != null ? DateFormat('MMM d, y').format(localDateTime) : '';

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              ListTile(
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
              if (canCancel || (isOnline && !isCancelled))
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  child: Row(
                    children: [
                      if (canCancel)
                        TextButton(
                          onPressed: () => onCancel(appointment),
                          style: TextButton.styleFrom(foregroundColor: Colors.red),
                          child: const Text('Cancel'),
                        ),
                      if (canCancel && (isOnline && !isCancelled)) const Spacer(),
                      if (isOnline && !isCancelled)
                        TextButton.icon(
                          onPressed: () async {
                            final patientId = (patient['id'] ?? '').toString().trim();
                            if (patientId.isEmpty) return;
                            try {
                              final res = await _chatService.createOrGetConversation(patientId: patientId);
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

class _EmptyState extends StatelessWidget {
  const _EmptyState();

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
              'No Appointments Yet',
              style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'No appointments match this section.',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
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
            Text(message, style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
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
