// text_input_field.dart
// - Reusable text input field
// - Uses global InputDecorationTheme with subtle extras

import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';

/// TextInputField.
class TextInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final TextInputType keyboardType;
  /// Function.
  final String? Function(String?)? validator;
  final Widget? prefixIcon;
  final bool obscureText;

  /// TextInputField.
  const TextInputField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.prefixIcon,
    this.obscureText = false,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    /// TextFormField.
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: theme.textTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: prefixIcon,
      ),
      validator: validator,
    );
  }
}


