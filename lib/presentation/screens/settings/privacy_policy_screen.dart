import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text('Privacy Policy'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Last updated: 23 Jan 2026',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                'We respect your privacy. This policy describes what information we collect, how we use it, and the choices you have when using the app.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
              ),
              const SizedBox(height: 16),
              _section(
                context,
                title: 'Information we collect',
                body:
                    'We may collect information you provide such as name, phone number, email, gender, date of birth, and location. Doctors may provide professional and verification details. We also collect appointment and usage data needed to deliver the service.',
              ),
              _section(
                context,
                title: 'How we use your information',
                body:
                    'We use information to create and manage your account, enable appointment booking, communicate important updates, provide support, and improve app performance and safety.',
              ),
              _section(
                context,
                title: 'Sharing',
                body:
                    'We do not sell your personal information. We may share limited information with service providers (for example, notifications or payment processing) only as required to provide the service and as permitted by law.',
              ),
              _section(
                context,
                title: 'Notifications',
                body:
                    'If you enable appointment reminders, we schedule local notifications on your device. You can disable reminders from Settings at any time.',
              ),
              _section(
                context,
                title: 'Contact',
                body:
                    'If you have questions about privacy, contact us at support@tpexhealthcare.com or +91-8690909877.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(BuildContext context, {required String title, required String body}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
          ),
        ],
      ),
    );
  }
}
