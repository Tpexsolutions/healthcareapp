// online_consultation_screen.dart
// - Lists doctors available for teleconsultation
// - Provides quick access to chat/video flow

import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/utils/helpers.dart';
import 'package:tpex_healthcare/data/models/doctor_model.dart';
import 'package:tpex_healthcare/presentation/screens/chat/doctor_chat_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/doctor_card.dart';

/// OnlineConsultationScreen.
class OnlineConsultationScreen extends StatefulWidget {
  /// OnlineConsultationScreen.
  const OnlineConsultationScreen({super.key});

  @override
  /// createState.
  State<OnlineConsultationScreen> createState() =>
      _OnlineConsultationScreenState();
}

/// _OnlineConsultationScreenState.
class _OnlineConsultationScreenState extends State<OnlineConsultationScreen> {
  List<DoctorModel> _doctors = [];
  bool _isLoading = true;
  String? _error;

  @override
  /// initState.
  void initState() {
    super.initState();
    _loadDoctors();
  }

  /// _loadDoctors.
  Future<void> _loadDoctors() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // This screen currently uses a local asset JSON file as a data source.
      // In a production setup this would be replaced by an API call.
      final jsonList =
          await Helpers.loadAndParseJson('assets/data/doctors.json');
      final doctors = jsonList
          .map((json) => DoctorModel.fromJson(json))
          // Online consult list only shows doctors marked available.
          .where((doc) => doc.isAvailable)
          .toList();

      setState(() {
        _doctors = doctors;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load doctors: $e';
        _isLoading = false;
      });
    }
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Scaffold.
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF0F7FB),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadDoctors,
            color: AppColors.primary,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Online consultation',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                ),
                /// SizedBox.
                const SizedBox(height: 8),
                Text(
                  'Connect with experienced doctors over secure video or audio calls.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                /// SizedBox.
                const SizedBox(height: 16),
                _buildInfoCard(),
                /// SizedBox.
                const SizedBox(height: 20),
                if (_isLoading)
                  /// Padding.
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_error != null)
                  _buildError()
                else if (_doctors.isEmpty)
                  _buildEmptyState()
                else
                  ..._doctors.map(
                    (doctor) => DoctorCard(
                      doctor: doctor,
                      onTap: () {
                        // Demo chat experience: local-only (no backend messaging).
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DoctorChatScreen(doctor: doctor),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// _buildInfoCard.
  Widget _buildInfoCard() {
    /// Container.
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.videocam_outlined,
              color: AppColors.primary,
            ),
          ),
          /// SizedBox.
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Available 9 AM – 9 PM',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                ),
                /// SizedBox.
                const SizedBox(height: 4),
                Text(
                  'Consult in English, Hindi, and 6+ Indian languages.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// _buildError.
  Widget _buildError() {
    /// Column.
    return Column(
      children: [
        Text(
          _error!,
          style: const TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        /// SizedBox.
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: _loadDoctors,
          child: const Text('Retry'),
        ),
      ],
    );
  }

  /// _buildEmptyState.
  Widget _buildEmptyState() {
    /// Column.
    return Column(
      children: [
        /// Icon.
        const Icon(
          Icons.medical_information_outlined,
          size: 64,
          color: AppColors.textSecondary,
        ),
        /// SizedBox.
        const SizedBox(height: 12),
        Text(
          'No online doctors available right now.',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
          textAlign: TextAlign.center,
        ),
        /// SizedBox.
        const SizedBox(height: 8),
        Text(
          'Please check back soon or book an in-clinic visit.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

