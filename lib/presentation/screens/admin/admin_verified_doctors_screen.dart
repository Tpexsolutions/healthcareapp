/// lib\presentation\screens\admin\admin_verified_doctors_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_doctor_approval_detail_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/app_search_field.dart';
import 'package:tpex_healthcare/services/admin_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

// Admin screen: shows the list of verified/approved doctors.
//
// Admin can:
// - Refresh the list
// - Tap a doctor to open the doctor's details screen
//
// Token is loaded to allow authenticated profile photo loading.
class AdminVerifiedDoctorsScreen extends StatefulWidget {
  /// AdminVerifiedDoctorsScreen.
  const AdminVerifiedDoctorsScreen({super.key});

  @override
  /// createState.
  State<AdminVerifiedDoctorsScreen> createState() => _AdminVerifiedDoctorsScreenState();
}

/// _AdminVerifiedDoctorsScreenState.
class _AdminVerifiedDoctorsScreenState extends State<AdminVerifiedDoctorsScreen> {
  final AdminService _adminService = AdminService();

  final TextEditingController _searchController = TextEditingController();

  String? _token;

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
        d['email'],
        d['phone'],
        d['specialty'],
        d['id'],
      ].where((v) => v != null).map((v) => v.toString()).join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList(growable: false);
  }

  @override
  /// initState.
  void initState() {
    super.initState();
    // Token used for authenticated image headers.
    _loadToken();
    // Load list of verified doctors.
    _load();
  }

  /// _loadToken.
  Future<void> _loadToken() async {
    final token = await StorageService.getAuthToken();
    if (!mounted) return;
    setState(() {
      _token = token;
    });
  }

  /// _load.
  Future<void> _load() async {
    // Fetch all doctors with approvalStatus=approved.
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final doctors = await _adminService.listVerifiedDoctors();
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
    final filteredDoctors = _filterDoctors(_doctors);

    /// Scaffold.
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Verified Doctors',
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
                                    Center(child: Text('No verified doctors')),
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
                              : ListView.builder(
                                  padding: const EdgeInsets.all(12),
                                  itemCount: filteredDoctors.length,
                                  itemBuilder: (context, index) {
                                    final d = filteredDoctors[index];
                                    final id = (d['id'] ?? '').toString();
                                    final name = (d['fullName'] ?? '').toString();
                                    final email = (d['email'] ?? '').toString();
                                    final phone = (d['phone'] ?? '').toString();
                                    final photoUrl = (d['photoUrl'] ?? d['profilePhotoUrl'] ?? '').toString();

                                    /// Card.
                                    return Card(
                                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      child: InkWell(
                                        onTap: () async {
                                          // Opens doctor details (read-only view in this context).
                                          if (id.trim().isEmpty) return;
                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => AdminDoctorApprovalDetailScreen(doctorId: id),
                                            ),
                                          );
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              _DoctorAvatar(url: photoUrl, token: _token),
                                              /// SizedBox.
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      name.isEmpty ? 'Doctor' : name,
                                                      style: const TextStyle(
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                    /// SizedBox.
                                                    const SizedBox(height: 6),
                                                    if (email.trim().isNotEmpty) Text(email),
                                                    if (phone.trim().isNotEmpty) Text(phone),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// _DoctorAvatar.
class _DoctorAvatar extends StatelessWidget {
  final String url;
  final String? token;

  /// _DoctorAvatar.
  const _DoctorAvatar({required this.url, required this.token});

  @override
  /// build.
  Widget build(BuildContext context) {
    final normalized = url.trim();
    if (normalized.isEmpty) {
      /// CircleAvatar.
      return const CircleAvatar(radius: 22, child: Icon(Icons.person));
    }

    final headers = (token == null || token!.trim().isEmpty)
        ? null
        : <String, String>{'Authorization': 'Bearer ${token!.trim()}'};

    /// CircleAvatar.
    return CircleAvatar(
      radius: 22,
      backgroundColor: Colors.grey.shade200,
      child: ClipOval(
        child: Image.network(
          normalized,
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          headers: headers,
          errorBuilder: (_, __, ___) => const Icon(Icons.person),
        ),
      ),
    );
  }
}
