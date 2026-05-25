/// lib\presentation\screens\doctor_register\steps\timing_step.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/doctor_register_data.dart';
import 'package:tpex_healthcare/presentation/screens/doctor_register/doctor_register_widgets.dart';

// timing_step.dart
//
// Step 5 (final) of the doctor registration flow.
//
// This step collects the doctor's availability timings.
// The UI allows enabling/disabling two sessions:
// - Morning session (from/to)
// - Evening session (from/to)
//
// When the user taps "Complete Registration", the parent flow validates the
// timings and submits the full multipart registration request.
class TimingStep extends StatefulWidget {
  final DoctorRegisterData data;
  final VoidCallback onBack;
  final VoidCallback onRegister;
  final bool isSubmitting;
  final int currentStep;
  final int totalSteps;

  /// TimingStep.
  const TimingStep({
    super.key,
    required this.data,
    required this.onBack,
    required this.onRegister,
    this.isSubmitting = false,
    this.currentStep = 5,
    this.totalSteps = 5,
  });

  @override
  /// createState.
  State<TimingStep> createState() => _TimingStepState();
}

/// _TimingStepState.
class _TimingStepState extends State<TimingStep> {
  // Opens a TimePicker and returns the selected TimeOfDay.
  Future<void> _pickTime({
    required TimeOfDay? current,
    required ValueChanged<TimeOfDay> onSelected,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: current ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked == null) return;
    onSelected(picked);
  }

  /// _format.
  String _format(TimeOfDay? t) {
    // Helper to format time or show a placeholder.
    if (t == null) return '--:-- --';
    return t.format(context);
  }

  /// _submit.
  void _submit() {
    // Delegates to parent (DoctorRegisterFlowScreen) to run final submission.
    widget.onRegister();
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // isSubmitting disables the final button to prevent double submits.
    return DoctorRegisterScaffold(
      title: 'Timing & Availability',
      subtitle: 'Set your consultation timings',
      onBack: widget.onBack,
      onNext: _submit,
      backLabel: 'Back',
      nextLabel: 'Complete Registration',
      currentStep: widget.currentStep,
      totalSteps: widget.totalSteps,
      isNextEnabled: !widget.isSubmitting,
      child: _AllDaysTiming(
        data: widget.data,
        format: _format,
        pickTime: _pickTime,
        onChanged: () => setState(() {}),
      ),
    );
  }
}

/// _AllDaysTiming.
class _AllDaysTiming extends StatelessWidget {
  final DoctorRegisterData data;
  /// Function.
  final String Function(TimeOfDay?) format;
  /// Function.
  final Future<void> Function({required TimeOfDay? current, required ValueChanged<TimeOfDay> onSelected}) pickTime;
  final VoidCallback onChanged;

  /// _AllDaysTiming.
  const _AllDaysTiming({
    required this.data,
    required this.format,
    required this.pickTime,
    required this.onChanged,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // The UI always displays all days as available.
    // Actual availability is controlled by the session checkboxes + times.
    final daysOfWeek = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    /// Column.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Set Consultation Hours',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        /// SizedBox.
        const SizedBox(height: 8),
        Text(
          'Configure your available time slots for consultations',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        /// SizedBox.
        const SizedBox(height: 20),
        // Days of week
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Available Days',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              /// SizedBox.
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: daysOfWeek.map((day) {
                  /// Container.
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primaryContainer),
                    ),
                    child: Text(
                      day,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        /// SizedBox.
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _SessionBlock(
                title: 'Morning Session',
                enabled: data.sessionOneEnabled,
                onToggle: (v) {
                  data.sessionOneEnabled = v;
                  onChanged();
                },
                fromLabel: format(data.sessionOneFrom),
                toLabel: format(data.sessionOneTo),
                onPickFrom: () => pickTime(
                  current: data.sessionOneFrom,
                  onSelected: (t) {
                    data.sessionOneFrom = t;
                    onChanged();
                  },
                ),
                onPickTo: () => pickTime(
                  current: data.sessionOneTo,
                  onSelected: (t) {
                    data.sessionOneTo = t;
                    onChanged();
                  },
                ),
              ),
            ),
            /// SizedBox.
            const SizedBox(width: 14),
            Expanded(
              child: _SessionBlock(
                title: 'Evening Session',
                enabled: data.sessionTwoEnabled,
                onToggle: (v) {
                  data.sessionTwoEnabled = v;
                  onChanged();
                },
                fromLabel: format(data.sessionTwoFrom),
                toLabel: format(data.sessionTwoTo),
                onPickFrom: () => pickTime(
                  current: data.sessionTwoFrom,
                  onSelected: (t) {
                    data.sessionTwoFrom = t;
                    onChanged();
                  },
                ),
                onPickTo: () => pickTime(
                  current: data.sessionTwoTo,
                  onSelected: (t) {
                    data.sessionTwoTo = t;
                    onChanged();
                  },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        // Appointment Duration Selector
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.timer_outlined, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Time Per Appointment',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Select how long each appointment should be',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [15, 20, 30, 45, 60, 90, 120].map((duration) {
                  final isSelected = data.appointmentDuration == duration;
                  return ChoiceChip(
                    label: Text('$duration min'),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        data.appointmentDuration = duration;
                        onChanged();
                      }
                    },
                    backgroundColor: AppColors.surfaceVariant,
                    selectedColor: AppColors.primarySoft,
                    labelStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                        color: isSelected ? AppColors.primary : AppColors.outline,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// _SessionBlock.
class _SessionBlock extends StatelessWidget {
  final String title;
  final bool enabled;
  final ValueChanged<bool> onToggle;
  final String fromLabel;
  final String toLabel;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;

  /// _SessionBlock.
  const _SessionBlock({
    required this.title,
    required this.enabled,
    required this.onToggle,
    required this.fromLabel,
    required this.toLabel,
    required this.onPickFrom,
    required this.onPickTo,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // A session block contains:
    // - A checkbox to enable/disable
    // - Two time pickers (From/To)
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: enabled ? Colors.white : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: enabled ? AppColors.primary : AppColors.outline,
          width: enabled ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Theme(
                data: theme.copyWith(
                  checkboxTheme: theme.checkboxTheme.copyWith(
                    fillColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? AppColors.primary
                          : AppColors.surface,
                    ),
                    side: BorderSide(color: AppColors.outline),
                  ),
                ),
                child: Checkbox(
                  value: enabled,
                  onChanged: (v) => onToggle(v ?? false),
                ),
              ),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: enabled ? AppColors.textPrimary : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          /// SizedBox.
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _TimeField(
                  label: 'From',
                  value: fromLabel,
                  onTap: enabled ? onPickFrom : null,
                ),
              ),
              /// SizedBox.
              const SizedBox(width: 12),
              Expanded(
                child: _TimeField(
                  label: 'To',
                  value: toLabel,
                  onTap: enabled ? onPickTo : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// _TimeField.
class _TimeField extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onTap;

  /// _TimeField.
  const _TimeField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Reusable time picker field used inside a session block.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: onTap == null ? AppColors.textSecondary : AppColors.textPrimary,
          ),
        ),
        /// SizedBox.
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: onTap == null ? AppColors.surfaceVariant : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: onTap == null ? AppColors.outline : AppColors.primary,
                width: onTap == null ? 1 : 1.5,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: onTap == null ? AppColors.textTertiary : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.access_time_rounded,
                  size: 18,
                  color: onTap == null ? AppColors.textTertiary : AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

