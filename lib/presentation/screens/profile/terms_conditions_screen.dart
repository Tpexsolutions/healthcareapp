import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';

class _TermsSection {
  final String title;
  final String body;

  const _TermsSection({
    required this.title,
    required this.body,
  });
}

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sections = <_TermsSection>[
      const _TermsSection(
        title: '1. Acceptance of Terms',
        body:
            'By accessing or using this application (the “App”), you agree to be bound by these Terms and Conditions (“Terms”). If you do not agree, please do not use the App.',
      ),
      const _TermsSection(
        title: '2. About the Service',
        body:
            'The App is a healthcare booking and communication platform. Patients can browse doctor profiles, check slot availability, book appointments, view appointment history, and use in-app chat (where available). Doctors can manage their profile, session timing, availability/online status, and consultation fee. Certain admin functions may exist to manage or verify doctor onboarding.',
      ),
      const _TermsSection(
        title: '3. Eligibility',
        body:
            'You must be legally capable of entering into a contract under applicable law. If you use the App on behalf of another person, you confirm you are authorized to do so.',
      ),
      const _TermsSection(
        title: '4. Accounts, OTP Login & Security',
        body:
            'The App may use OTP-based login. You are responsible for maintaining the confidentiality of your device and account. You agree to notify us immediately if you suspect unauthorized access to your account.',
      ),
      const _TermsSection(
        title: '5. User Information & Uploaded Content',
        body:
            'You may provide personal details such as name, phone, email, gender, date of birth, and location. Doctors may also provide professional and identification information. You agree that all information you submit is accurate and up to date. You may upload a profile photo or other files; you represent that you have the legal rights to upload such content.',
      ),
      const _TermsSection(
        title: '6. Doctor Profiles & Verification',
        body:
            'Doctor profile information may be submitted by doctors and may be subject to approval. We do not guarantee that any doctor is suitable for your specific medical needs. Patients should independently verify a doctor’s qualifications where required.',
      ),
      const _TermsSection(
        title: '7. Medical Disclaimer',
        body:
            'The App is a technology platform and does not provide medical advice. For medical emergencies, contact local emergency services immediately. Always consult a qualified medical professional for diagnosis and treatment.',
      ),
      const _TermsSection(
        title: '8. Appointments',
        body:
            'When booking an appointment, you agree to provide accurate patient and appointment details. Appointment availability is managed by doctors and may change. Appointments may be rescheduled or cancelled due to unforeseen circumstances.',
      ),
      const _TermsSection(
        title: '9. Fees & Payments',
        body:
            'Consultation fees may be set by doctors. We do not store full card/bank details.',
      ),
      const _TermsSection(
        title: '10. Refunds & Cancellations',
        body:
            'Refund and cancellation outcomes may depend on appointment status, doctor policies, and payment provider rules. Any payment “pending/failed/verified” status shown in the App reflects the platform’s best available information at the time and may require confirmation with the payment provider.',
      ),
      const _TermsSection(
        title: '11. In-App Chat & Communications',
        body:
            'The App may provide chat between doctors and patients. Do not share unnecessary sensitive information. You must not use chat for unlawful, abusive, misleading, or harmful content. We may restrict chat access if required for safety, compliance, or policy enforcement.',
      ),
      const _TermsSection(
        title: '12. Prohibited Use',
        body:
            'You agree not to:\n'
            '- misuse the App, attempt unauthorized access, or disrupt services;\n'
            '- upload malware or harmful files;\n'
            '- impersonate others or provide false information;\n'
            '- violate any applicable laws, regulations, or third-party rights.',
      ),
      const _TermsSection(
        title: '13. Intellectual Property',
        body:
            'The App, including its design, code, and branding, is owned by or licensed to Tpex Health Care and is protected by applicable law. You may not copy, modify, distribute, or reverse engineer the App except as permitted by law.',
      ),
      const _TermsSection(
        title: '14. Privacy',
        body:
            'We process your information to provide the service, maintain security, and improve the product. Please avoid sharing unnecessary sensitive data. If you require a formal Privacy Policy page, contact support.',
      ),
      const _TermsSection(
        title: '15. Service Availability & Changes',
        body:
            'We may update, modify, suspend, or discontinue any part of the App at any time, including features and availability. We do not guarantee uninterrupted access.',
      ),
      const _TermsSection(
        title: '16. Limitation of Liability',
        body:
            'To the maximum extent permitted by law, Tpex Health Care will not be liable for indirect, incidental, special, or consequential damages arising from your use of the App, including issues related to appointments, medical outcomes, or third-party services.',
      ),
      const _TermsSection(
        title: '17. Termination',
        body:
            'We may suspend or terminate access to the App if you violate these Terms, for security reasons, or if required by law. You may stop using the App at any time.',
      ),
      const _TermsSection(
        title: '18. Governing Law',
        body:
            'These Terms are governed by the laws of India. Courts with appropriate jurisdiction shall have exclusive authority over disputes, subject to applicable law.',
      ),
      const _TermsSection(
        title: '19. Contact',
        body:
            'If you have questions about these Terms, contact us at:\n'
            'Email: support@tpexhealthcare.com\n'
            'Phone: +91-8690909877',
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Terms and Conditions',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Last updated: 23 Jan 2026',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: 16),
              for (final s in sections) ...[
                Text(
                  s.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.body,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
