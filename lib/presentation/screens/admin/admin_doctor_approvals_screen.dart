/// lib\presentation\screens\admin\admin_doctor_approvals_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/api_endpoints.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_home_screen.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_doctor_approval_detail_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/admin_guard.dart';
import 'package:tpex_healthcare/services/admin_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

// Admin screen: lists doctors who are pending approval.
//
// Admin can tap a doctor to open the details screen and approve them.
// If the detail screen returns "changed == true", this list reloads.
//
// Token is used to load authenticated profile photos for doctors.
// Refresh behavior: list is reloaded when the refresh indicator is pulled.
class AdminDoctorApprovalsScreen extends StatefulWidget {
  /// AdminDoctorApprovalsScreen.
  const AdminDoctorApprovalsScreen({super.key});

  @override
  /// createState.
  State<AdminDoctorApprovalsScreen> createState() => _AdminDoctorApprovalsScreenState();
}

/// _AdminDoctorApprovalsScreenState.
class _AdminDoctorApprovalsScreenState extends State<AdminDoctorApprovalsScreen> {
  final AdminService _adminService = AdminService();

  String? _token;

  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _doctors = const [];

  @override
  /// initState.
  void initState() {
    super.initState();
    // Token is used for authenticated profile-photo loading.
    // Some backends protect media URLs; we attach Authorization headers in Image.network.
    _loadToken();
    // Load initial list of pending doctors.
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

  // Fetches all doctors with approvalStatus=pending.
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Admin API returns a list of doctor maps; we keep them as Map<String,dynamic>
      // because the admin UI needs to display many fields (and not just one model).
      final doctors = await _adminService.listPendingDoctors();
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
    /// AdminScaffold.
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
                  padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Doctor Approvals',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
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
                                        Center(child: Text('No pending doctors')),
                                      ],
                                    )
                                  : ListView.separated(
                                      itemCount: _doctors.length,
                                      separatorBuilder: (_, __) => const Divider(height: 1),
                                      itemBuilder: (context, index) {
                                        final d = _doctors[index];
                                        final id = (d['id'] ?? '').toString();
                                        final name = (d['fullName'] ?? '').toString();
                                        final email = (d['email'] ?? '').toString();
                                        final specialty = (d['specialty'] ?? '').toString();
                                        final status = (d['approvalStatus'] ?? 'pending').toString();
                                        final photoUrl = (d['photoUrl'] ?? d['profilePhotoUrl'] ?? '').toString();

                                        /// ListTile.
                                        return ListTile(
                                          leading: _DoctorAvatar(
                                            url: photoUrl,
                                            token: _token,
                                          ),
                                          title: Text(name.isEmpty ? 'Doctor' : name),
                                          subtitle: Text(
                                            [
                                              if (specialty.trim().isNotEmpty) specialty.trim(),
                                              if (email.trim().isNotEmpty) email.trim(),
                                            ].join('\n'),
                                          ),
                                          trailing: Text(status),
                                          onTap: () async {
                                            // Open doctor detail page. If approval happens there, refresh this list.
                                            if (id.trim().isEmpty) return;
                                            // Detail screen returns `true` when it made an update (approve).
                                            // We use that return value instead of relying on global events.
                                            final changed = await Navigator.push<bool>(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => AdminDoctorApprovalDetailScreen(doctorId: id),
                                              ),
                                            );
                                            if (changed == true) {
                                              /// _load.
                                              await _load();
                                            }
                                          },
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
      return const CircleAvatar(child: Icon(Icons.person));
    }

    Map<String, String>? headers;
    final t = token?.trim() ?? '';
    final uri = Uri.tryParse(normalized);
    final baseUri = Uri.parse(ApiEndpoints.baseUrl);
    final trusted = uri != null && uri.isAbsolute && uri.host == baseUri.host;
    if (t.isNotEmpty && trusted) {
      headers = <String, String>{'Authorization': 'Bearer $t'};
    }

    /// CircleAvatar.
    return CircleAvatar(
      backgroundColor: Colors.grey.shade200,
      child: ClipOval(
        child: Image.network(
          normalized,
          width: 40,
          height: 40,
          fit: BoxFit.cover,
          headers: headers,
          errorBuilder: (_, __, ___) => const Icon(Icons.person),
        ),
      ),
    );
  }
}
