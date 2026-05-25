import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';
import 'package:tpex_healthcare/presentation/widgets/app_search_field.dart';
import 'package:tpex_healthcare/presentation/widgets/loading_indicator.dart';
import 'package:tpex_healthcare/services/doctor_service.dart';

class SelectDoctorForReferralScreen extends StatefulWidget {
  final String? excludeDoctorId;

  const SelectDoctorForReferralScreen({
    super.key,
    this.excludeDoctorId,
  });

  @override
  State<SelectDoctorForReferralScreen> createState() => _SelectDoctorForReferralScreenState();
}

class _SelectDoctorForReferralScreenState extends State<SelectDoctorForReferralScreen> {
  final DoctorService _doctorService = DoctorService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<DoctorEntity>> _future;

  @override
  void initState() {
    super.initState();
    _future = _doctorService.getDoctors();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exclude = (widget.excludeDoctorId ?? '').trim();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: AppSearchField(
                controller: _searchController,
                hintText: 'Search doctors…',
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<DoctorEntity>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: LoadingIndicator());
                  }

                  if (snapshot.hasError) {
                    final msg = snapshot.error.toString().replaceFirst('Exception: ', '');
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          msg,
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  final all = snapshot.data ?? const [];
                  final doctors = exclude.isEmpty
                      ? all
                      : all.where((d) => d.id.trim() != exclude).toList(growable: false);

                  final q = _searchController.text.trim().toLowerCase();
                  final filtered = q.isEmpty
                      ? doctors
                      : doctors.where((d) {
                          final hay = '${d.name} ${d.specialty} ${d.location} ${d.education}'.toLowerCase();
                          return hay.contains(q);
                        }).toList(growable: false);

                  if (filtered.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No doctors found',
                          style: AppTextStyles.titleSmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final d = filtered[index];
                      return Card(
                        elevation: 1,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          title: Text(d.name.trim().isEmpty ? 'Doctor' : d.name, style: AppTextStyles.titleSmall),
                          subtitle: Text(
                            d.specialty.trim().isEmpty ? 'Not specified' : d.specialty,
                            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                          ),
                          trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                          onTap: () {
                            Navigator.of(context).pop(d);
                          },
                        ),
                      );
                    },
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
