/// lib\presentation\screens\appointment\doctor_appointments_screen.dart
///
/// Auto-generated documentation comments.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/presentation/widgets/app_search_field.dart';
import 'package:tpex_healthcare/presentation/widgets/loading_indicator.dart';
import 'package:tpex_healthcare/services/appointment_service.dart';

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
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  DateTime? _startDate;
  DateTime? _endDate;
  String _statusFilter = 'all'; // all, confirmed, pending, cancelled

  @override
  /// initState.
  void initState() {
    super.initState();
    // Load appointments when the screen opens.
    _future = _load();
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

  DateTime _startOfDay(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  ButtonStyle _dateButtonStyle({required bool selected}) {
    return ButtonStyle(
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      textStyle: WidgetStatePropertyAll(
        AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w700),
      ),
      visualDensity: const VisualDensity(horizontal: -2, vertical: -2),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.surfaceVariant;
        }
        if (selected) return AppColors.primarySoft;
        return AppColors.surface;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.textTertiary;
        }
        return selected ? AppColors.primary : AppColors.textSecondary;
      }),
      side: WidgetStateProperty.resolveWith((states) {
        final isDisabled = states.contains(WidgetState.disabled);
        final color = isDisabled
            ? AppColors.outline
            : (selected ? AppColors.primary : AppColors.outline);
        final width = selected && !isDisabled ? 1.25 : 1.0;
        return BorderSide(color: color, width: width);
      }),
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return AppColors.primarySoft.withOpacity(0.45);
        }
        if (states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)) {
          return AppColors.primarySoft.withOpacity(0.25);
        }
        return null;
      }),
    );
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

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );

    if (!mounted) return;
    if (picked == null) return;

    setState(() {
      _startDate = picked;
      // If end date exists but is before new start date, clear it.
      if (_endDate != null && _endDate!.isBefore(picked)) {
        _endDate = null;
      }
    });
  }

  Future<void> _pickEndDate() async {
    final now = DateTime.now();
    if (_startDate == null) return;

    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );

    if (!mounted) return;
    if (picked == null) return;

    setState(() {
      _endDate = picked;
    });
  }

  void _clearFilters() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _statusFilter = 'all';
    });
  }

  List<Map<String, dynamic>> _applyDateFilter(List<Map<String, dynamic>> appointments) {
    return appointments.where((a) {
      final local = _getAppointmentLocalDateTime(a);
      if (local == null) return false;

      final startDate = _startDate;
      if (startDate == null) return true;

      final endDate = _endDate;
      if (endDate == null) {
        final start = _startOfDay(startDate);
        final endExclusive = start.add(const Duration(days: 1));
        return (local.isAtSameMomentAs(start) || local.isAfter(start)) && local.isBefore(endExclusive);
      }

      final start = _startOfDay(startDate.isBefore(endDate) ? startDate : endDate);
      final end = _startOfDay(startDate.isBefore(endDate) ? endDate : startDate);
      final endExclusive = end.add(const Duration(days: 1));
      return (local.isAtSameMomentAs(start) || local.isAfter(start)) && local.isBefore(endExclusive);
    }).toList(growable: true);
  }

  int _computeEarnings(List<Map<String, dynamic>> appointments) {
    var total = 0;
    for (final a in appointments) {
      final status = ((a['status'] as String?) ?? '').trim().toLowerCase();
      final paymentStatus = ((a['paymentStatus'] as String?) ?? '').trim().toLowerCase();

      final isConfirmed = status == 'confirmed';
      if (!isConfirmed) continue;
      if (paymentStatus == 'failed') continue;

      final fee = ((a['fee'] as num?) ?? 0).toInt();
      total += fee;
    }
    return total;
  }

  List<Map<String, dynamic>> _applyFilters(List<Map<String, dynamic>> appointments) {
    var filtered = _applyDateFilter(appointments);

    // Apply status filter
    if (_statusFilter != 'all') {
      filtered = filtered.where((a) {
        final status = ((a['status'] as String?) ?? '').trim().toLowerCase();
        return status == _statusFilter;
      }).toList(growable: true);
    }

    filtered.sort((a, b) {
      final da = _getAppointmentLocalDateTime(a) ?? DateTime.fromMillisecondsSinceEpoch(0);
      final db = _getAppointmentLocalDateTime(b) ?? DateTime.fromMillisecondsSinceEpoch(0);
      return db.compareTo(da);
    });
    return filtered;
  }

  Widget _buildStatusChip(String label, String value) {
    final isSelected = _statusFilter == value;
    final Color bgColor = isSelected ? AppColors.primary : Colors.white;
    final Color fgColor = isSelected ? Colors.white : AppColors.textSecondary;
    final Color borderColor = isSelected ? AppColors.primary : AppColors.outline;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _statusFilter = value;
          });
        }
      },
      backgroundColor: Colors.white,
      selectedColor: AppColors.primary,
      labelStyle: AppTextStyles.bodySmall.copyWith(
        color: fgColor,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: borderColor, width: isSelected ? 1.5 : 1),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      visualDensity: VisualDensity.compact,
      showCheckmark: false,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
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

            final q = _searchQuery.trim().toLowerCase();
            final searchFiltered = q.isEmpty
                ? appointments
                : appointments.where((a) {
                    final patient = (a['patient'] as Map?)?.cast<String, dynamic>() ?? const {};
                    final patientFullName = (patient['fullName'] as String?) ?? '';
                    final patientPhone = (patient['phone'] as String?) ?? '';
                    final patientEmail = (patient['email'] as String?) ?? '';

                    final bookedForName = (a['patientName'] as String?) ?? '';
                    final relation = (a['patientRelation'] as String?) ?? '';
                    final status = (a['status'] as String?) ?? '';
                    final timeSlot = (a['timeSlot'] as String?) ?? '';
                    final fee = ((a['fee'] as num?) ?? 0).toString();

                    final rawType = (a['consultationType'] as String?) ?? 'in_clinic';
                    final type = rawType.trim().toLowerCase();
                    final consultationLabel = (type == 'online_chat' || type == 'online_video')
                        ? 'Online'
                        : 'In-clinic';

                    final dateTimeRaw = a['dateTime'];
                    final dateTime = dateTimeRaw is String
                        ? DateTime.tryParse(dateTimeRaw)
                        : dateTimeRaw is DateTime
                            ? dateTimeRaw
                            : null;
                    final localDateTime = dateTime?.toLocal();
                    final formattedDate = localDateTime != null
                        ? DateFormat('MMM d, y').format(localDateTime)
                        : '';

                    final haystack = <String>[
                      patientFullName,
                      patientPhone,
                      patientEmail,
                      bookedForName,
                      relation,
                      status,
                      timeSlot,
                      consultationLabel,
                      rawType,
                      formattedDate,
                      fee,
                    ].join(' ').toLowerCase();

                    return haystack.contains(q);
                  }).toList(growable: false);

            final filtered = _applyFilters(searchFiltered);

            final dateFilteredForSummary = _applyDateFilter(appointments);
            final totalAppointments = dateFilteredForSummary.length;
            final earnings = _computeEarnings(dateFilteredForSummary);

            /// RefreshIndicator.
            return Column(
              children: [
                // Search bar at top
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: AppSearchField(
                    controller: _searchController,
                    hintText: 'Search by patient name, phone, email...',
                    debounceDuration: const Duration(milliseconds: 300),
                    onDebouncedChanged: _onDebouncedSearchChanged,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _pickStartDate,
                                  style: _dateButtonStyle(selected: _startDate != null),
                                  icon: const Icon(Icons.calendar_today, size: 16),
                                  label: Text(
                                    _startDate == null
                                        ? 'Start date'
                                        : DateFormat('MMM d, y').format(_startDate!),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _startDate == null ? null : _pickEndDate,
                                  style: _dateButtonStyle(selected: _endDate != null),
                                  icon: const Icon(Icons.calendar_today, size: 16),
                                  label: Text(
                                    _endDate == null ? 'End date' : DateFormat('MMM d, y').format(_endDate!),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              TextButton(
                                onPressed: _clearFilters,
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                                  minimumSize: const Size(0, 0),
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text('Clear'),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Total appointments: ${filtered.length} / $totalAppointments',
                                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                                  ),
                                ),
                                Text(
                                  'Earnings: ₹$earnings',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Status sub-filters
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _buildStatusChip('All', 'all'),
                                  const SizedBox(width: 8),
                                  _buildStatusChip('Confirmed', 'confirmed'),
                                  const SizedBox(width: 8),
                                  _buildStatusChip('Pending', 'pending'),
                                  const SizedBox(width: 8),
                                  _buildStatusChip('Cancelled', 'cancelled'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? _searchQuery.trim().isNotEmpty
                          ? _SearchEmptyState(query: _searchQuery)
                          : const _EmptyState()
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
        ? 'Online'
        : 'In-clinic';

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
        onTap: null,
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

/// _SearchEmptyState.
class _SearchEmptyState extends StatelessWidget {
  final String query;

  /// _SearchEmptyState.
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
