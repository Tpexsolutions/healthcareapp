/// lib\presentation\screens\admin\admin_doctor_approval_detail_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/api_endpoints.dart';
import 'package:tpex_healthcare/presentation/widgets/admin_guard.dart';
import 'package:tpex_healthcare/services/admin_service.dart';
import 'package:tpex_healthcare/services/file_download_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

// Admin screen: view a single doctor's full details for approval.
//
// Admin can:
// - View the doctor's profile information
// - Download uploaded verification documents (Aadhar front/back, secondary ID, registration certificate)
// - Approve/verify the doctor (if not already approved)
class AdminDoctorApprovalDetailScreen extends StatefulWidget {
  final String doctorId;
  /// AdminDoctorApprovalDetailScreen.
  const AdminDoctorApprovalDetailScreen({super.key, required this.doctorId});

  @override
  /// createState.
  State<AdminDoctorApprovalDetailScreen> createState() => _AdminDoctorApprovalDetailScreenState();
}

/// _AdminDoctorApprovalDetailScreenState.
class _AdminDoctorApprovalDetailScreenState extends State<AdminDoctorApprovalDetailScreen> {
  final AdminService _adminService = AdminService();
  final FileDownloadService _fileDownloadService = FileDownloadService();

  String? _token;

  bool _loading = true;
  bool _approving = false;
  String? _error;
  Map<String, dynamic>? _doctor;

  @override
  /// initState.
  void initState() {
    super.initState();
    // Token is used for authenticated image loading.
    _loadToken();
    // Fetch doctor details immediately.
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
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await _adminService.getDoctorForApproval(widget.doctorId);
      final doctor = (res['doctor'] as Map?)?.cast<String, dynamic>();
      if (!mounted) return;
      setState(() {
        _doctor = doctor;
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

  /// _docRefFrom.
  Map<String, dynamic>? _docRefFrom(dynamic value) {
    // Backend returns document refs as maps; we normalize the type here.
    // Expected shape (example): { fileId: '...', filename: '...' }
    if (value is Map) {
      return value.cast<String, dynamic>();
    }
    return null;
  }

  /// _downloadDoc.
  Future<void> _downloadDoc({required Map<String, dynamic>? docRef, required String fallbackName}) async {
    // Downloads a file by fileId using FileDownloadService.
    // `fileId` is used instead of downloading the original URL so auth/headers can
    // be applied consistently on the backend.
    if (docRef == null) return;

    final fileId = (docRef['fileId'] ?? '').toString();
    final filename = (docRef['filename'] ?? fallbackName).toString();
    if (fileId.trim().isEmpty) return;

    try {
      final savedTo = await _fileDownloadService.download(fileId: fileId, fileName: filename);
      if (!mounted) return;

      final msg = (savedTo == null || savedTo.trim().isEmpty)
          ? 'Download cancelled'
          : 'Saved: $savedTo';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  /// _approve.
  Future<void> _approve() async {
    // Approves/verifies the doctor via admin API. On success we pop and signal change.
    if (_approving) return;

    setState(() {
      _approving = true;
    });

    try {
      await _adminService.approveDoctor(widget.doctorId);
      if (!mounted) return;
      // Return `true` so the list screen can reload itself.
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _approving = false;
        });
      }
    }
  }

  /// _kv.
  Widget _kv(String k, String v) {
    // Reusable key-value row for details sections.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(k, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(v)),
        ],
      ),
    );
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_loading) {
      /// Scaffold.
      return AdminGuard(
        child: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    if (_error != null) {
      /// Scaffold.
      return AdminGuard(
        child: Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Doctor Details',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                Expanded(child: Center(child: Text(_error!))),
              ],
            ),
          ),
        ),
      );
    }

    final d = _doctor ?? const <String, dynamic>{};
    // The backend returns nested groups for the approval workflow.
    // We defensively cast them to maps so missing sections don't crash the UI.
    final identity = (d['identity'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
    final experience = (d['experience'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
    final qualification = (d['qualification'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
    final clinic = (d['clinicAddress'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
    final photoUrl = (d['photoUrl'] ?? d['profilePhotoUrl'] ?? '').toString();

    final approvalStatus = (d['approvalStatus'] ?? 'pending').toString();

    final aadharFront = _docRefFrom(identity['aadharFront']);
    final aadharBack = _docRefFrom(identity['aadharBack']);
    final secondaryId = _docRefFrom(identity['secondaryId']);
    final regCert = _docRefFrom(experience['doctorRegistrationCertificate']);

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
                    'Doctor Details',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Center(
                        child: _DoctorAvatar(url: photoUrl, token: _token),
                      ),
                      /// SizedBox.
                      _kv('Status', approvalStatus),
                      _kv('Full Name', (d['fullName'] ?? '').toString()),
                      _kv('Email', (d['email'] ?? '').toString()),
                      _kv('Phone', (d['phone'] ?? '').toString()),
                      _kv('Specialization', (d['specialty'] ?? '').toString()),
                      /// Divider.
                      const Divider(height: 24),
                      _kv('Highest Degree', (qualification['highestDegree'] ?? '').toString()),
                      _kv('Institute', (qualification['instituteName'] ?? '').toString()),
                      _kv('Year Of Passing', (qualification['yearOfPassing'] ?? '').toString()),
                      /// Divider.
                      const Divider(height: 24),
                      _kv('Clinic Address', (clinic['clinicAddress'] ?? '').toString()),
                      _kv('City', (clinic['city'] ?? '').toString()),
                      _kv('State', (clinic['state'] ?? '').toString()),
                      _kv('Pin Code', (clinic['pinCode'] ?? '').toString()),
                      /// Divider.
                      const Divider(height: 24),
                      // Identity details + document download buttons.
                      _kv('Aadhar Number', (identity['aadharNumber'] ?? '').toString()),
                      _kv('Secondary ID Type', (identity['secondaryIdType'] ?? '').toString()),
                      _kv('Secondary ID Number', (identity['secondaryIdNumber'] ?? '').toString()),
                      /// SizedBox.
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => _downloadDoc(docRef: aadharFront, fallbackName: 'aadhar-front.pdf'),
                        child: const Text('Download Aadhar Front'),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => _downloadDoc(docRef: aadharBack, fallbackName: 'aadhar-back.pdf'),
                        child: const Text('Download Aadhar Back'),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => _downloadDoc(docRef: secondaryId, fallbackName: 'secondary-id.pdf'),
                        child: const Text('Download Secondary ID'),
                      ),
                      /// Divider.
                      const Divider(height: 24),
                      // Registration/experience details + certificate download.
                      _kv('Council Name', (experience['councilName'] ?? '').toString()),
                      _kv('Registration Number', (experience['registrationNumber'] ?? '').toString()),
                      _kv('Registration Year', (experience['registrationYear'] ?? '').toString()),
                      _kv('Total Experience', (experience['totalExperience'] ?? '').toString()),
                      /// SizedBox.
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => _downloadDoc(
                          docRef: regCert,
                          fallbackName: 'registration-certificate.pdf',
                        ),
                        child: const Text('Download Registration Certificate'),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 24),
                      // Only show approval button for doctors that are not already approved.
                      if (approvalStatus != 'approved')
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _approving ? null : _approve,
                            child: _approving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Approve / Verify'),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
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
      radius: 48,
      backgroundColor: Colors.grey.shade200,
      child: normalized.isEmpty
          ? const Icon(Icons.person, size: 42)
          : ClipOval(
              child: Image.network(
                normalized,
                width: 96,
                height: 96,
                fit: BoxFit.cover,
                headers: headers,
                errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 42),
              ),
            ),
    );
  }
}
