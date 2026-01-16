/// lib\presentation\screens\doctor_register\doctor_register_widgets.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';

// doctor_register_widgets.dart
//
// This file contains reusable UI widgets used by the multi-step doctor
// registration flow (DoctorRegisterFlowScreen).
//
// The goal is to keep each step screen simple by reusing:
// - A common scaffold layout with title/subtitle and a primary action button
// - Consistent labels and text field styles
// - A consistent "pick file" field for document uploads

// Reusable scaffold for doctor registration steps
class DoctorRegisterScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final String backLabel;
  final String nextLabel;
  final int currentStep;
  final int totalSteps;
  final bool isNextEnabled;

  /// DoctorRegisterScaffold.
  const DoctorRegisterScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    required this.onBack,
    required this.onNext,
    required this.backLabel,
    required this.nextLabel,
    this.currentStep = 1,
    this.totalSteps = 5,
    this.isNextEnabled = true,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Layout:
    // - Scrollable content area
    // - Fixed bottom action button (Next / Complete)
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Content
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: AppColors.subtleBackground,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 8),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 24),
                      child,
                    ],
                  ),
                ),
              ),
            ),
            // Bottom buttons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isNextEnabled ? onNext : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                    disabledBackgroundColor: AppColors.outline,
                  ),
                  child: Text(
                    nextLabel,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// DoctorLabel.
class DoctorLabel extends StatelessWidget {
  // Small section label used above inputs.
  final String text;
  final Widget? suffix;

  /// DoctorLabel.
  const DoctorLabel({
    super.key,
    required this.text,
    this.suffix,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    /// Row.
    return Row(
      children: [
        Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        if (suffix != null) ...[
          /// SizedBox.
          const SizedBox(width: 8),
          suffix!,
        ],
      ],
    );
  }
}

/// DoctorTextField.
class DoctorTextField extends StatelessWidget {
  // Standard styled TextFormField used across steps.
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  /// Function.
  final String? Function(String?)? validator;
  final Widget? prefixIcon;
  final int? maxLines;

  /// DoctorTextField.
  const DoctorTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.validator,
    this.prefixIcon,
    this.maxLines = 1,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    /// TextFormField.
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      maxLines: maxLines,
      style: theme.textTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        prefixIcon: prefixIcon,
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(
          horizontal: prefixIcon != null ? 12 : 16,
          vertical: maxLines! > 1 ? 16 : 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
    );
  }
}

/// DoctorPickerField.
class DoctorPickerField extends StatelessWidget {
  // Styled "choose file" row used for document uploads.
  final String hint;
  final String fileName;
  final VoidCallback onPick;

  /// DoctorPickerField.
  const DoctorPickerField({
    super.key,
    required this.hint,
    required this.fileName,
    required this.onPick,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasFile = fileName.trim().isNotEmpty;
    
    /// InkWell.
    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: hasFile ? AppColors.primary : AppColors.outline,
            width: hasFile ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: hasFile
                    ? AppColors.primarySoft
                    : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                hasFile ? Iconsax.document_1 : Iconsax.document_upload,
                size: 20,
                color: hasFile ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
            /// SizedBox.
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    hasFile ? 'File selected' : hint,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: hasFile ? AppColors.textPrimary : AppColors.textSecondary,
                    ),
                  ),
                  if (hasFile) ...[
                    /// SizedBox.
                    const SizedBox(height: 2),
                    Text(
                      fileName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            /// SizedBox.
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: hasFile ? AppColors.primary : AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

/// showMockFilePicker.
Future<String?> showMockFilePicker(BuildContext context) async {
  // A demo/mock file picker used to show a bottom sheet with sample file names.
  // (In production, the app typically uses FilePicker.platform.pickFiles.)
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) {
      final theme = Theme.of(context);
      /// SafeArea.
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// SizedBox.
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outline,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            /// SizedBox.
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Select File',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            /// SizedBox.
            const SizedBox(height: 20),
            _FileOption(
              icon: Iconsax.document,
              title: 'sample_file_1.pdf',
              subtitle: 'PDF Document',
              onTap: () => Navigator.pop(context, 'sample_file_1.pdf'),
            ),
            _FileOption(
              icon: Iconsax.gallery,
              title: 'sample_file_2.jpg',
              subtitle: 'Image File',
              onTap: () => Navigator.pop(context, 'sample_file_2.jpg'),
            ),
            /// SizedBox.
            const SizedBox(height: 20),
          ],
        ),
      );
    },
  );
}

/// _FileOption.
class _FileOption extends StatelessWidget {
  // A single row option displayed in the mock file picker.
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// _FileOption.
  const _FileOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    /// InkWell.
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 24,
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
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  /// SizedBox.
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            /// Icon.
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
