/// lib\presentation\screens\admin\admin_doctor_appointments_by_doctor_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/presentation/widgets/admin_guard.dart';
import 'package:tpex_healthcare/presentation/widgets/app_search_field.dart';
import 'package:tpex_healthcare/services/admin_service.dart';

// Admin screen: shows all appointments for a specific doctor.
//
// This is opened from AdminAppointmentDoctorsScreen when the admin taps on a doctor.
// The screen:
// - Loads appointment summary counts (appointments + patients)
// - Displays a list of appointment rows with patient + booking details
class AdminDoctorAppointmentsByDoctorScreen extends StatefulWidget {
  final String doctorId;
  final String? doctorName;

  /// AdminDoctorAppointmentsByDoctorScreen.
  const AdminDoctorAppointmentsByDoctorScreen({
    super.key,
    required this.doctorId,
    this.doctorName,
  });

  @override
  /// createState.
  State<AdminDoctorAppointmentsByDoctorScreen> createState() => _AdminDoctorAppointmentsByDoctorScreenState();
}

/// _AdminDoctorAppointmentsByDoctorScreenState.
class _AdminDoctorAppointmentsByDoctorScreenState extends State<AdminDoctorAppointmentsByDoctorScreen> {
  final AdminService _adminService = AdminService();

  final TextEditingController _searchController = TextEditingController();

  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _payload;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _filterAppointments(List<Map<String, dynamic>> appointments) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return appointments;

    return appointments.where((a) {
      final patient = (a['patient'] as Map?)?.cast<String, dynamic>() ?? const {};

      final dateTimeRaw = a['dateTime'];
      final dateTime = dateTimeRaw is String
          ? DateTime.tryParse(dateTimeRaw)
          : dateTimeRaw is DateTime
              ? dateTimeRaw
              : null;
      final formattedDate = dateTime != null ? DateFormat('MMM d, y').format(dateTime) : '';

      final haystack = [
        patient['fullName'],
        patient['phone'],
        patient['email'],
        a['patientName'],
        a['patientRelation'],
        a['timeSlot'],
        a['status'],
        a['consultationType'],
        a['paymentStatus'],
        a['fee'],
        formattedDate,
      ].where((v) => v != null).map((v) => v.toString()).join(' ').toLowerCase();

      return haystack.contains(query);
    }).toList(growable: false);
  }

  @override
  /// initState.
  void initState() {
    super.initState();
    // Load the doctor-specific appointment payload once the screen is created.
    _load();
  }

  // Fetches appointment data for the given doctorId.
  // The response includes counts and an appointments list.
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await _adminService.getDoctorAppointments(widget.doctorId);
      if (!mounted) return;
      setState(() {
        _payload = res;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleName = (widget.doctorName ?? '').trim();

    /// Scaffold.
    return AdminGuard(
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    titleName.isEmpty ? 'Doctor Appointments' : titleName,
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                        ? Center(child: Text(_error!))
                        : _buildBody(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Builds the summary chips and the appointment list.
  Widget _buildBody() {
    final payload = _payload ?? const {};
    // Payload contains summary counts + the appointment list.
    // We keep it as a map since admin screens display multiple nested fields.
    final appointmentCount = (payload['appointmentCount'] ?? 0) as num;
    final patientCount = (payload['patientCount'] ?? 0) as num;

    final rawAppointments = (payload['appointments'] as List?) ?? const [];
    final appointments = rawAppointments
        .map((e) => (e as Map).cast<String, dynamic>())
        .toList(growable: false);

    final filteredAppointments = _filterAppointments(appointments);

    /// Column.
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: _StatChip(
                  label: 'Appointments',
                  value: appointmentCount.toInt().toString(),
                ),
              ),
              /// SizedBox.
              const SizedBox(width: 12),
              Expanded(
                child: _StatChip(
                  label: 'Patients',
                  value: patientCount.toInt().toString(),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: AppSearchField(
            controller: _searchController,
            hintText: 'Search appointments…',
            onChanged: (_) => setState(() {}),
          ),
        ),
        /// SizedBox.
        const SizedBox(height: 8),
        Expanded(
          child: appointments.isEmpty
              ? const Center(child: Text('No appointments for this doctor'))
              : filteredAppointments.isEmpty
                  ? const Center(child: Text('No matching appointments'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredAppointments.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => _AdminAppointmentTile(filteredAppointments[index]),
                  ),
                ),
        ),
      ],
    );
  }
}

/// _StatChip.
class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  /// _StatChip.
  const _StatChip({required this.label, required this.value});

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Container.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

/// _AdminAppointmentTile.
class _AdminAppointmentTile extends StatelessWidget {
  final Map<String, dynamic> appointment;

  /// _AdminAppointmentTile.
  const _AdminAppointmentTile(this.appointment);

  @override
  /// build.
  Widget build(BuildContext context) {
    // Each appointment row includes embedded patient details.
    // `patient` is the account owner who booked.
    // `patientName`/`patientRelation` describe who the booking is for.
    final patient = (appointment['patient'] as Map?)?.cast<String, dynamic>() ?? const {};

    final patientFullName = (patient['fullName'] as String?) ?? '';
    final patientPhone = (patient['phone'] as String?) ?? '';
    final patientEmail = (patient['email'] as String?) ?? '';

    final bookedForName = (appointment['patientName'] as String?) ?? 'Self';
    final relation = (appointment['patientRelation'] as String?) ?? 'self';

    final relationLower = relation.trim().toLowerCase();
    final bookedLower = bookedForName.trim().toLowerCase();
    // Normalize the "Booked for" label for readability.
    final bookedForLine = (relationLower == 'self' || relationLower.isEmpty)
        ? 'Booked for: ${bookedLower == 'self' ? 'Self' : bookedForName}'
        : 'Booked for: $bookedForName (${relation.toUpperCase()})';

    // Backend may return dateTime as ISO string or DateTime.
    final dateTimeRaw = appointment['dateTime'];
    final dateTime = dateTimeRaw is String
        ? DateTime.tryParse(dateTimeRaw)
        : dateTimeRaw is DateTime
            ? dateTimeRaw
            : null;

    final timeSlot = (appointment['timeSlot'] as String?) ?? '';
    final status = (appointment['status'] as String?) ?? '';
    final fee = ((appointment['fee'] as num?) ?? 0).toInt();

    final consultationType = (appointment['consultationType'] as String?) ?? '';
    final paymentStatus = (appointment['paymentStatus'] as String?) ?? '';

    final statusColor = status == 'confirmed'
        ? Colors.green
        : status == 'cancelled'
            ? Colors.red
            : Colors.orange;

    final formattedDate = dateTime != null ? DateFormat('MMM d, y').format(dateTime) : '';

    /// Card.
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text(patientFullName.isNotEmpty ? patientFullName : 'Patient'),
          subtitle: Text(
            '${formattedDate.isNotEmpty ? formattedDate : ''}${formattedDate.isNotEmpty && timeSlot.isNotEmpty ? ' • ' : ''}$timeSlot\n'
            '$bookedForLine\n'
            '${patientPhone.isNotEmpty ? patientPhone : ''}${patientPhone.isNotEmpty && patientEmail.isNotEmpty ? ' • ' : ''}${patientEmail.isNotEmpty ? patientEmail : ''}\n'
            'Fee: ₹$fee\n'
            '${consultationType.isNotEmpty ? 'Type: $consultationType' : ''}${consultationType.isNotEmpty && paymentStatus.isNotEmpty ? ' • ' : ''}${paymentStatus.isNotEmpty ? 'Payment: $paymentStatus' : ''}',
          ),
          isThreeLine: true,
          trailing: Text(
            status,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: statusColor),
          ),
        ),
      ),
    );
  }
}
