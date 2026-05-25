import 'dart:typed_data';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/presentation/screens/doctor/doctor_patient_history_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/app_search_field.dart';
import 'package:tpex_healthcare/presentation/widgets/loading_indicator.dart';
import 'package:tpex_healthcare/presentation/screens/referral/select_doctor_for_referral_screen.dart';
import 'package:tpex_healthcare/services/appointment_service.dart';
import 'package:tpex_healthcare/services/chat_socket_service.dart';
import 'package:tpex_healthcare/services/referral_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

class DoctorPatientsScreen extends StatefulWidget {
  const DoctorPatientsScreen({super.key});

  @override
  State<DoctorPatientsScreen> createState() => _DoctorPatientsScreenState();
}

class _DoctorPatientsScreenState extends State<DoctorPatientsScreen> {
  final AppointmentService _service = AppointmentService();
  final ChatSocketService _socket = ChatSocketService();
  final ReferralService _referralService = ReferralService();
  StreamSubscription<Map<String, dynamic>>? _appointmentChangedSub;
  late Future<List<Map<String, dynamic>>> _future;
  final TextEditingController _searchController = TextEditingController();

  final Map<String, Future<Uint8List?>> _avatarFutures = {};

  Future<Uint8List?> _getAvatarBytes(String patientId) {
    return _avatarFutures.putIfAbsent(
      patientId,
      () => _service.getMyDoctorPatientProfilePhotoBytes(patientId: patientId),
    );
  }

  @override
  void initState() {
    super.initState();
    _future = _load();

    unawaited(
      _socket.connect().catchError((_) {}),
    );

    _appointmentChangedSub = _socket.onAppointmentChanged.listen((_) {
      if (!mounted) return;
      unawaited(_refresh());
    });
  }

  @override
  void dispose() {
    _appointmentChangedSub?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final res = await _service.getMyDoctorPatients();
    final raw = (res['patients'] as List?) ?? const [];
    return raw.map((e) => (e as Map).cast<String, dynamic>()).toList(growable: false);
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  Future<void> _startReferral({
    required String patientId,
  }) async {
    final id = patientId.trim();
    if (id.isEmpty) return;

    final selected = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const SelectDoctorForReferralScreen(),
      ),
    );

    if (!mounted) return;
    if (selected == null) return;
    if (selected is! dynamic) return;

    final toDoctorId = (selected.id?.toString() ?? '').trim();
    if (toDoctorId.isEmpty) return;

    try {
      await _referralService.createReferral(patientId: id, toDoctorId: toDoctorId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Referral sent')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: AppSearchField(
                controller: _searchController,
                hintText: 'Search patients…',
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: LoadingIndicator());
                  }

                  if (snapshot.hasError) {
                    final message = snapshot.error.toString().replaceFirst('Exception: ', '');
                    return _ErrorState(message: message, onRetry: _refresh);
                  }

                  final patients = snapshot.data ?? const [];
                  if (patients.isEmpty) {
                    return const _EmptyState();
                  }

                  final query = _searchController.text.trim().toLowerCase();
                  final filtered = query.isEmpty
                      ? patients
                      : patients.where((row) {
                          final patient = (row['patient'] as Map?)?.cast<String, dynamic>() ?? const {};
                          final fullName = (patient['fullName'] as String?) ?? '';
                          final email = (patient['email'] as String?) ?? '';
                          final phone = (patient['phone'] as String?) ?? '';
                          final gender = (patient['gender'] as String?) ?? '';
                          final location = (patient['currentLocation'] as String?) ?? '';
                          final haystack = '$fullName $email $phone $gender $location'.toLowerCase();
                          return haystack.contains(query);
                        }).toList(growable: false);

                  if (filtered.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No patients found',
                          style: AppTextStyles.titleSmall.copyWith(color: AppColors.textSecondary),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final row = filtered[index];
                        final patient = (row['patient'] as Map?)?.cast<String, dynamic>() ?? const {};
                        final id = (patient['id'] as String?) ?? '';
                        final fullName = (patient['fullName'] as String?) ?? '';
                        final email = (patient['email'] as String?) ?? '';
                        final phone = (patient['phone'] as String?) ?? '';
                        final gender = (patient['gender'] as String?) ?? '';
                        final location = (patient['currentLocation'] as String?) ?? '';
                        final dobRaw = patient['dob'];
                        final dob = dobRaw is String ? DateTime.tryParse(dobRaw) : null;
                        final age = dob == null
                            ? null
                            : (DateTime.now().difference(dob).inDays / 365.25).floor();
                        final appointmentCount = ((row['appointmentCount'] as num?) ?? 0).toInt();

                        final lastRaw = row['lastAppointment'];
                        final last = lastRaw is String ? DateTime.tryParse(lastRaw) : null;
                        final lastText = last != null ? DateFormat('MMM d, y').format(last) : '';

                        final titleText = fullName.trim().isEmpty ? 'Patient' : fullName.trim();
                        final line1 = [
                          if (phone.trim().isNotEmpty) phone.trim(),
                          if (email.trim().isNotEmpty) email.trim(),
                        ].join(' • ');
                        final line2 = [
                          if (gender.trim().isNotEmpty) 'Gender: ${gender.trim()}',
                          if (age != null) 'Age: $age',
                          if (location.trim().isNotEmpty) 'Location: ${location.trim()}',
                        ].join('  •  ');
                        final line3 = [
                          'Visits: $appointmentCount',
                          if (lastText.isNotEmpty) 'Last: $lastText',
                        ].join('  •  ');

                        return Card(
                          elevation: 1,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            onTap: id.trim().isEmpty
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DoctorPatientHistoryScreen(
                                          patientId: id,
                                          patientName: fullName,
                                        ),
                                      ),
                                    );
                                  },
                            leading: SizedBox(
                              width: 44,
                              height: 44,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  color: AppColors.primarySoft,
                                  child: id.trim().isEmpty
                                      ? const Icon(Icons.person_outline, color: AppColors.primary)
                                      : FutureBuilder<Uint8List?>(
                                          future: _getAvatarBytes(id),
                                          builder: (context, snap) {
                                            if (snap.connectionState != ConnectionState.done) {
                                              return const Icon(Icons.person_outline, color: AppColors.primary);
                                            }
                                            final bytes = snap.data;
                                            if (bytes == null || bytes.isEmpty) {
                                              return const Icon(Icons.person_outline, color: AppColors.primary);
                                            }
                                            return Image.memory(bytes, fit: BoxFit.cover);
                                          },
                                        ),
                                ),
                              ),
                            ),
                            title: Text(
                              titleText,
                              style: AppTextStyles.titleSmall,
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                [
                                  if (line1.isNotEmpty) line1,
                                  if (line2.isNotEmpty) line2,
                                  line3,
                                ].join('\n'),
                                style: AppTextStyles.bodySmall,
                              ),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                TextButton(
                                  onPressed: id.trim().isEmpty
                                      ? null
                                      : () => _startReferral(patientId: id),
                                  child: const Text('Referral'),
                                ),
                                const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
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
        child: Text(
          'No patients yet',
          style: AppTextStyles.titleSmall.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message.isEmpty ? 'Failed to load patients' : message,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => onRetry(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
