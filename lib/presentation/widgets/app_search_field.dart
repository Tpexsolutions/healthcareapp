import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';

class AppSearchField extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onDebouncedChanged;
  final String hintText;
  final bool readOnly;
  final VoidCallback? onTap;
  final bool autofocus;
  final Duration debounceDuration;
  final EdgeInsetsGeometry contentPadding;
  final double borderRadius;

  const AppSearchField({
    super.key,
    required this.controller,
    this.onChanged,
    this.onDebouncedChanged,
    this.hintText = 'Search',
    this.readOnly = false,
    this.onTap,
    this.autofocus = false,
    this.debounceDuration = Duration.zero,
    this.contentPadding = const EdgeInsets.fromLTRB(16, 14, 12, 14),
    this.borderRadius = 18,
  });

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    widget.onChanged?.call(widget.controller.text);

    if (widget.onDebouncedChanged != null) {
      _debounceTimer?.cancel();
      _debounceTimer = Timer(widget.debounceDuration, () {
        if (mounted) {
          widget.onDebouncedChanged?.call(widget.controller.text);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final showClear = widget.controller.text.trim().isNotEmpty;

    return TextField(
      controller: widget.controller,
      readOnly: widget.readOnly,
      onTap: widget.onTap,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: widget.hintText,
        prefixIcon: const Icon(Icons.search, color: AppColors.textTertiary),
        suffixIcon: !showClear
            ? null
            : IconButton(
                icon: const Icon(Icons.close, color: AppColors.textTertiary),
                onPressed: () {
                  widget.controller.clear();
                },
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: widget.contentPadding,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
        ),
      ),
    );
  }
}
