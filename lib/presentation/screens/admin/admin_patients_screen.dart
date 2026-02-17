/// lib\presentation\screens\admin\admin_patients_screen.dart
///
/// Auto-generated documentation comments.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_home_screen.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_patient_detail_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/admin_guard.dart';
import 'package:tpex_healthcare/presentation/widgets/app_search_field.dart';
import 'package:tpex_healthcare/services/admin_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

// Admin screen: shows a list of all registered patients.
//
// The admin can:
// - Pull to refresh to reload from server
// - Tap a patient to open the patient detail screen
//
// This screen also downloads and caches patient avatars for faster scrolling.
class AdminPatientsScreen extends StatefulWidget {
  /// AdminPatientsScreen.
  const AdminPatientsScreen({super.key});

  @override
  /// createState.
  State<AdminPatientsScreen> createState() => _AdminPatientsScreenState();
}

/// _AdminPatientsScreenState.
class _AdminPatientsScreenState extends State<AdminPatientsScreen> {
  final AdminService _adminService = AdminService();

  final TextEditingController _searchController = TextEditingController();

  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _patients = const [];

  // Simple in-memory cache keyed by avatar URL.
  // This avoids re-downloading images during list scrolling/rebuilds.
  // Note: each row uses a FutureBuilder; caching keeps this from causing a
  // network call every time Flutter rebuilds list items.
  final Map<String, Uint8List> _avatarCache = <String, Uint8List>{};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _filterPatients(List<Map<String, dynamic>> patients) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return patients;

    return patients.where((p) {
      final haystack = [
        p['fullName'],
        p['email'],
        p['phone'],
        p['currentLocation'],
        p['id'],
      ].where((v) => v != null).map((v) => v.toString()).join(' ').toLowerCase();

      return haystack.contains(query);
    }).toList(growable: false);
  }

  @override
  /// initState.
  void initState() {
    super.initState();
    // Load patient list on first render.
    _load();
  }

  // Fetch the patient list from the backend.
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final patients = await _adminService.listPatients();
      if (!mounted) return;
      setState(() {
        _patients = patients;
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

  /// _getAvatarBytes.
  Future<Uint8List?> _getAvatarBytes(String url) async {
    // Small in-memory cache to avoid re-downloading avatar images.
    // We download bytes (instead of using Image.network directly) so we can reuse
    // the same bytes across rebuilds and keep the scroll experience smooth.
    final normalized = url.trim();
    if (normalized.isEmpty) return null;

    final cached = _avatarCache[normalized];
    if (cached != null) return cached;

    try {
      final bytes = await _adminService.downloadBytes(normalized);
      _avatarCache[normalized] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredPatients = _filterPatients(_patients);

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
                      'Patients',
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
                              : _patients.isEmpty
                                  ? ListView(
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      children: const [
                                        SizedBox(height: 200),
                                        Center(child: Text('No patients found')),
                                      ],
                                    )
                                  : filteredPatients.isEmpty
                                      ? ListView(
                                          physics: const AlwaysScrollableScrollPhysics(),
                                          children: const [
                                            SizedBox(height: 200),
                                            Center(child: Text('No matching patients')),
                                          ],
                                        )
                                      : ListView.separated(
                                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
                                          itemCount: filteredPatients.length,
                                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                                          itemBuilder: (context, index) {
                                            final p = filteredPatients[index];
                                            final id = (p['id'] ?? '').toString();
                                            final fullName = (p['fullName'] ?? '').toString();
                                            final email = (p['email'] ?? '').toString();
                                            final phone = (p['phone'] ?? '').toString();
                                            final location = (p['currentLocation'] ?? '').toString();
                                            final photoUrl = (p['photoUrl'] ?? p['profilePhotoUrl'] ?? '').toString();

                                            final subtitleParts = <String>[];
                                            if (email.trim().isNotEmpty) subtitleParts.add(email);
                                            if (phone.trim().isNotEmpty) subtitleParts.add(phone);
                                            if (location.trim().isNotEmpty) subtitleParts.add(location);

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
                                                leading: FutureBuilder<Uint8List?>(
                                                  future: _getAvatarBytes(photoUrl),
                                                  builder: (context, snapshot) {
                                                    // Each row resolves its avatar asynchronously.
                                                    // Cached results return immediately and skip network.
                                                    final bytes = snapshot.data;
                                                    if (bytes == null) {
                                                      /// CircleAvatar.
                                                      return const CircleAvatar(child: Icon(Icons.person));
                                                    }

                                                    /// CircleAvatar.
                                                    return CircleAvatar(
                                                      backgroundColor: Colors.grey.shade200,
                                                      child: ClipOval(
                                                        child: Image.memory(
                                                          bytes,
                                                          width: 40,
                                                          height: 40,
                                                          fit: BoxFit.cover,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                                title: Text(fullName.trim().isEmpty ? 'Patient' : fullName),
                                                subtitle: subtitleParts.isEmpty
                                                    ? null
                                                    : Text(subtitleParts.join(' • ')),
                                                trailing: const Icon(Icons.chevron_right),
                                                onTap: () {
                                                  // Open patient details.
                                                  if (id.trim().isEmpty) return;
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) => AdminPatientDetailScreen(patientId: id),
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
