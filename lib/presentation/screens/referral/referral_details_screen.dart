import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/presentation/screens/common/bottom_nav_bar.dart';
import 'package:tpex_healthcare/presentation/widgets/loading_indicator.dart';
import 'package:tpex_healthcare/services/referral_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

class ReferralDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> referral;

  const ReferralDetailsScreen({
    super.key,
    required this.referral,
  });

  @override
  State<ReferralDetailsScreen> createState() => _ReferralDetailsScreenState();
}

class _ReferralDetailsScreenState extends State<ReferralDetailsScreen> {
  final ReferralService _service = ReferralService();

  bool _submitting = false;

  Map<String, dynamic> get _fromDoctor {
    final d = widget.referral['fromDoctor'];
    return d is Map ? d.cast<String, dynamic>() : <String, dynamic>{};
  }

  Map<String, dynamic> get _toDoctor {
    final d = widget.referral['toDoctor'];
    return d is Map ? d.cast<String, dynamic>() : <String, dynamic>{};
  }

  String get _referralId => (widget.referral['id']?.toString() ?? '').trim();

  Future<void> _respond(bool accept) async {
    if (_submitting) return;
    if (_referralId.isEmpty) return;

    setState(() {
      _submitting = true;
    });

    try {
      await _service.respondToReferral(referralId: _referralId, accept: accept);

      if (!mounted) return;

      if (accept) {
        final toDoctorId = (_toDoctor['id']?.toString() ?? '').trim();
        if (toDoctorId.isNotEmpty) {
          await StorageService.savePendingDoctorId(toDoctorId);
        }

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const BottomNavBar(initialIndex: 0)),
          (route) => false,
        );
        return;
      }

      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fromName = (_fromDoctor['fullName']?.toString() ?? '').trim();
    final fromSpec = (_fromDoctor['specialty']?.toString() ?? '').trim();
    final toName = (_toDoctor['fullName']?.toString() ?? '').trim();
    final toSpec = (_toDoctor['specialty']?.toString() ?? '').trim();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('You have been referred', style: AppTextStyles.titleMedium),
                      const SizedBox(height: 10),
                      Text(
                        fromName.isEmpty ? 'From: Doctor' : 'From: $fromName',
                        style: AppTextStyles.bodyMedium,
                      ),
                      if (fromSpec.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          fromSpec,
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Text(
                        toName.isEmpty ? 'To: Doctor' : 'To: $toName',
                        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w800),
                      ),
                      if (toSpec.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          toSpec,
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const Spacer(),
              if (_submitting)
                const Center(child: LoadingIndicator())
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _respond(false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.outline),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Deny'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _respond(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Accept'),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
