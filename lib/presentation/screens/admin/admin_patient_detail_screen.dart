/// lib\presentation\screens\admin\admin_patient_detail_screen.dart
///
/// Auto-generated documentation comments.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/presentation/widgets/admin_guard.dart';
import 'package:tpex_healthcare/services/admin_service.dart';

// Admin screen: shows detailed information for a single patient.
//
// Opened when the admin taps a patient in AdminPatientsScreen.
// The screen:
// - Loads patient details from the backend
// - Tries to download the profile photo (if photoUrl exists)
// - Supports pull-to-refresh to reload
class AdminPatientDetailScreen extends StatefulWidget {
  final String patientId;

  /// AdminPatientDetailScreen.
  const AdminPatientDetailScreen({super.key, required this.patientId});

  @override
  /// createState.
  State<AdminPatientDetailScreen> createState() => _AdminPatientDetailScreenState();
}

/// _AdminPatientDetailScreenState.
class _AdminPatientDetailScreenState extends State<AdminPatientDetailScreen> {
  final AdminService _adminService = AdminService();

  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _patient;

  Uint8List? _photoBytes;

  @override
  /// initState.
  void initState() {
    super.initState();
    // Load patient details when the screen opens.
    _load();
  }

  // Fetch patient details and (optionally) the avatar bytes.
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await _adminService.getPatientDetails(widget.patientId);
      final patient = (res['patient'] as Map?)?.cast<String, dynamic>();

      Uint8List? photo;
      final photoUrl = (patient?['photoUrl'] ?? patient?['profilePhotoUrl'] ?? '').toString().trim();
      if (photoUrl.isNotEmpty) {
        // Download avatar bytes; failures are ignored and photo stays null.
        // We use bytes (Image.memory) to keep the UI consistent with list caching
        // and to allow the AdminService to apply auth/headers if needed.
        try {
          photo = await _adminService.downloadBytes(photoUrl);
        } catch (_) {
          photo = null;
        }
      }

      if (!mounted) return;
      setState(() {
        _patient = patient;
        _photoBytes = photo;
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

  /// _kv.
  Widget _kv(String k, String v) {
    // Simple key-value row to display patient properties.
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
      return AdminGuard(child: const Scaffold(body: Center(child: CircularProgressIndicator())));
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
                      'Patient Details',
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

    final p = _patient ?? const <String, dynamic>{};

    final fullName = (p['fullName'] ?? '').toString();
    final email = (p['email'] ?? '').toString();
    final phone = (p['phone'] ?? '').toString();
    final gender = (p['gender'] ?? '').toString();
    final currentLocation = (p['currentLocation'] ?? '').toString();

    final dobRaw = p['dob'];
    // Backend may serialize dates as ISO strings; handle both DateTime and String.
    final dob = dobRaw is String ? DateTime.tryParse(dobRaw) : dobRaw is DateTime ? dobRaw : null;

    final createdAtRaw = p['createdAt'];
    // Same parsing approach for createdAt.
    final createdAt = createdAtRaw is String
        ? DateTime.tryParse(createdAtRaw)
        : createdAtRaw is DateTime
            ? createdAtRaw
            : null;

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
                    'Patient Details',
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
                        child: CircleAvatar(
                          radius: 48,
                          backgroundColor: Colors.grey.shade200,
                          child: _photoBytes == null
                              ? const Icon(Icons.person, size: 42)
                              : ClipOval(
                                  child: Image.memory(
                                    _photoBytes!,
                                    width: 96,
                                    height: 96,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                        ),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 12),
                      _kv('Full Name', fullName),
                      _kv('Email', email),
                      _kv('Phone', phone),
                      _kv('Gender', gender),
                      _kv('DOB', dob != null ? DateFormat('y-MM-dd').format(dob) : ''),
                      _kv('Location', currentLocation),
                      _kv('Created At', createdAt != null ? DateFormat('y-MM-dd HH:mm').format(createdAt) : ''),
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
