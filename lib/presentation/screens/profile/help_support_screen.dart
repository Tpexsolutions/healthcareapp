import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Text(
              'Have questions about booking a doctor’s appointment\n'
              'using our platform, or need help with your account?\n'
              "We’re here to assist you with fast and reliable support.",
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
            ),
            const SizedBox(height: 22),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.phone, color: Colors.red),
                const SizedBox(width: 12),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.textPrimary,
                            height: 1.25,
                          ),
                      children: const [
                        TextSpan(text: 'Phone: ', style: TextStyle(fontWeight: FontWeight.w800)),
                        TextSpan(text: '+91-8690909877', style: TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.alternate_email, color: Colors.purple),
                const SizedBox(width: 12),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.textPrimary,
                            height: 1.25,
                          ),
                      children: const [
                        TextSpan(text: 'Email: ', style: TextStyle(fontWeight: FontWeight.w800)),
                        TextSpan(text: 'support@tpexhealthcare.com', style: TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on, color: Colors.red),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Visit Us:',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tpex Health Care\n'
                        'RZ 23A, 2nd floor,\n'
                        'Geetangali Park,\n'
                        'Delhi Cantonment, South Delhi,\n'
                        '110046',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                children: const [
                  TextSpan(text: 'Our customer support team is available from '),
                  TextSpan(
                    text: 'Monday\n'
                        'to Sunday, 9:00 AM to 9:00 PM',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(text: '. Feel free to reach out —\nwe’d love to help!'),
                ],
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }
}
