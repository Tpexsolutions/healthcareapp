/// lib\presentation\screens\admin\admin_appointment_doctors_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_home_screen.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_doctor_appointments_by_doctor_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/admin_guard.dart';
import 'package:tpex_healthcare/presentation/widgets/app_search_field.dart';
import 'package:tpex_healthcare/services/admin_service.dart';

// Admin screen: shows a list of doctors who have appointment bookings.
//
// The admin can tap any doctor row to open the detailed appointment list
// for that doctor.
class AdminAppointmentDoctorsScreen extends StatefulWidget {
  /// AdminAppointmentDoctorsScreen.
  const AdminAppointmentDoctorsScreen({super.key});

  @override
  /// createState.
  State<AdminAppointmentDoctorsScreen> createState() => _AdminAppointmentDoctorsScreenState();
}

/// _AdminAppointmentDoctorsScreenState.
class _AdminAppointmentDoctorsScreenState extends State<AdminAppointmentDoctorsScreen> {
  final AdminService _adminService = AdminService();

  final TextEditingController _searchController = TextEditingController();

  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _doctors = const [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _filterDoctors(List<Map<String, dynamic>> doctors) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return doctors;

    return doctors.where((d) {
      final haystack = [
        d['fullName'],
        d['doctorId'],
        d['email'],
        d['specialty'],
        d['appointmentCount'],
        d['patientCount'],
      ].where((v) => v != null).map((v) => v.toString()).join(' ').toLowerCase();

      return haystack.contains(query);
    }).toList(growable: false);
  }

  @override
  /// initState.
  void initState() {
    super.initState();
    // Load initial list.
    _load();
  }

  // Fetches the list of doctors along with appointment/patient counts.
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Backend returns rows like:
      // { doctorId, fullName, appointmentCount, patientCount }
      final doctors = await _adminService.listAppointmentDoctors();
      if (!mounted) return;
      setState(() {
        _doctors = doctors;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredDoctors = _filterDoctors(_doctors);

    /// Scaffold.
    return AdminGuard(
      child: PopScope(
        onPopInvoked: (didPop) {
          if (didPop) return;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const AdminHomeScreen()),
            );
          });
        },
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
                      'Appointments Booked',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                  child: AppSearchField(
                    controller: _searchController,
                    hintText: 'Search by name…',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: _error != null
                              ? ListView(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  children: [
                                    /// SizedBox.
                                    const SizedBox(height: 200),
                                    Center(child: Text(_error!)),
                                  ],
                                )
                              : _doctors.isEmpty
                                  ? ListView(
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      children: const [
                                        SizedBox(height: 200),
                                        Center(child: Text('No doctors found')),
                                      ],
                                    )
                                  : filteredDoctors.isEmpty
                                      ? ListView(
                                          physics: const AlwaysScrollableScrollPhysics(),
                                          children: const [
                                            SizedBox(height: 200),
                                            Center(child: Text('No matching doctors')),
                                          ],
                                        )
                                      : ListView.separated(
                                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
                                          itemCount: filteredDoctors.length,
                                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                                          itemBuilder: (context, index) {
                                            final d = filteredDoctors[index];
                                            final doctorId = (d['doctorId'] ?? '').toString();
                                            final fullName = (d['fullName'] ?? '').toString();
                                            final appointmentCount = (d['appointmentCount'] ?? 0) as num;
                                            final patientCount = (d['patientCount'] ?? 0) as num;

                                            /// ListTile.
                                            return Card(
                                              elevation: 1,
                                              shadowColor: Colors.black12,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(14),
                                              ),
                                              child: ListTile(
                                                contentPadding: const EdgeInsets.symmetric(
                                                  horizontal: 14,
                                                  vertical: 6,
                                                ),
                                                title: Text(fullName.isEmpty ? 'Doctor' : fullName),
                                                subtitle: Text(
                                                  'Appointments: ${appointmentCount.toInt()}   Patients: ${patientCount.toInt()}',
                                                ),
                                                trailing: const Icon(Icons.chevron_right),
                                                onTap: () {
                                                  // Drill down into appointment details for a single doctor.
                                                  if (doctorId.trim().isEmpty) return;
                                                  // This screen is a read-only admin view.
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) => AdminDoctorAppointmentsByDoctorScreen(
                                                        doctorId: doctorId,
                                                        doctorName: fullName,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            );
                                          },
                                        ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
