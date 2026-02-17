import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/services/doctor_service.dart';

class SessionTimingScreen extends StatefulWidget {
  const SessionTimingScreen({super.key});

  @override
  State<SessionTimingScreen> createState() => _SessionTimingScreenState();
}

class _SessionTimingScreenState extends State<SessionTimingScreen> {
  final DoctorService _doctorService = DoctorService();

  bool _loading = true;
  bool _saving = false;

  String _fullName = '';
  String _phone = '';
  String _specialty = '';

  String _highestDegree = '';
  String _instituteName = '';
  int _yearOfPassing = 0;

  String _clinicAddress = '';
  String _state = '';
  String _city = '';
  String _pinCode = '';

  String _aadharNumber = '';
  String _secondaryIdType = 'Pan Card';
  String _secondaryIdNumber = '';

  String _councilName = '';
  String _registrationNumber = '';
  int _registrationYear = 0;
  int _totalExperience = 0;

  bool _setTimeForAllDays = true;
  bool _sessionOneEnabled = true;
  TimeOfDay? _sessionOneFrom;
  TimeOfDay? _sessionOneTo;
  bool _sessionTwoEnabled = true;
  TimeOfDay? _sessionTwoFrom;
  TimeOfDay? _sessionTwoTo;

  @override
  void initState() {
    super.initState();
    _load();
  }

  TimeOfDay? _parseHHmm(String? value) {
    final v = (value ?? '').trim();
    if (!RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(v)) return null;
    final parts = v.split(':');
    final hh = int.tryParse(parts[0]);
    final mm = int.tryParse(parts[1]);
    if (hh == null || mm == null) return null;
    return TimeOfDay(hour: hh, minute: mm);
  }

  String? _toHHmm(TimeOfDay? t) {
    if (t == null) return null;
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  Future<void> _pickTime({required TimeOfDay? current, required ValueChanged<TimeOfDay> onSelected}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: current ?? TimeOfDay.now(),
      builder: (context, child) {
        final base = Theme.of(context);
        final cs = base.colorScheme;
        return Theme(
          data: base.copyWith(
            useMaterial3: true,
            colorScheme: cs.copyWith(
              primary: AppColors.primary,
              secondary: AppColors.primary,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: AppColors.surface,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                textStyle: base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: AppColors.surface,
              hourMinuteShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              hourMinuteColor: MaterialStateColor.resolveWith((states) {
                if (states.contains(MaterialState.selected)) return AppColors.primarySoft;
                return AppColors.surfaceVariant;
              }),
              hourMinuteTextColor: MaterialStateColor.resolveWith((states) {
                if (states.contains(MaterialState.selected)) return AppColors.primary;
                return AppColors.textPrimary;
              }),
              dayPeriodShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              dayPeriodColor: MaterialStateColor.resolveWith((states) {
                if (states.contains(MaterialState.selected)) return AppColors.primarySoft;
                return AppColors.surfaceVariant;
              }),
              dayPeriodTextColor: MaterialStateColor.resolveWith((states) {
                if (states.contains(MaterialState.selected)) return AppColors.primary;
                return AppColors.textPrimary;
              }),
              dayPeriodBorderSide: const BorderSide(color: AppColors.outline),
              dialBackgroundColor: AppColors.surfaceVariant,
              dialHandColor: AppColors.primary,
              dialTextColor: MaterialStateColor.resolveWith((states) {
                if (states.contains(MaterialState.selected)) return AppColors.onPrimary;
                return AppColors.textPrimary;
              }),
              entryModeIconColor: AppColors.primary,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked == null) return;
    onSelected(picked);
  }

  Future<void> _load() async {
    try {
      setState(() => _loading = true);

      final res = await _doctorService.getMyDoctorProfile();
      final doctor = Map<String, dynamic>.from(res['doctor'] as Map);
      final qualification = Map<String, dynamic>.from((doctor['qualification'] ?? {}) as Map);
      final clinicAddress = Map<String, dynamic>.from((doctor['clinicAddress'] ?? {}) as Map);
      final identity = Map<String, dynamic>.from((doctor['identity'] ?? {}) as Map);
      final experience = Map<String, dynamic>.from((doctor['experience'] ?? {}) as Map);
      final timing = Map<String, dynamic>.from((doctor['timing'] ?? {}) as Map);

      _fullName = (doctor['fullName'] ?? '').toString();
      _phone = (doctor['phone'] ?? '').toString();
      _specialty = (doctor['specialty'] ?? '').toString();

      _highestDegree = (qualification['highestDegree'] ?? '').toString();
      _instituteName = (qualification['instituteName'] ?? '').toString();
      _yearOfPassing = ((qualification['yearOfPassing'] as num?) ?? 0).toInt();

      _clinicAddress = (clinicAddress['clinicAddress'] ?? '').toString();
      _state = (clinicAddress['state'] ?? '').toString();
      _city = (clinicAddress['city'] ?? '').toString();
      _pinCode = (clinicAddress['pinCode'] ?? '').toString();

      _aadharNumber = (identity['aadharNumber'] ?? '').toString();
      _secondaryIdType = (identity['secondaryIdType'] ?? 'Pan Card').toString();
      _secondaryIdNumber = (identity['secondaryIdNumber'] ?? '').toString();

      _councilName = (experience['councilName'] ?? '').toString();
      _registrationNumber = (experience['registrationNumber'] ?? '').toString();
      _registrationYear = ((experience['registrationYear'] as num?) ?? 0).toInt();
      _totalExperience = ((experience['totalExperience'] as num?) ?? 0).toInt();

      setState(() {
        _setTimeForAllDays = timing['setTimeForAllDays'] == true;
        _sessionOneEnabled = timing['sessionOneEnabled'] == true;
        _sessionTwoEnabled = timing['sessionTwoEnabled'] == true;
        _sessionOneFrom = _parseHHmm(timing['sessionOneFrom']?.toString());
        _sessionOneTo = _parseHHmm(timing['sessionOneTo']?.toString());
        _sessionTwoFrom = _parseHHmm(timing['sessionTwoFrom']?.toString());
        _sessionTwoTo = _parseHHmm(timing['sessionTwoTo']?.toString());
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (_saving) return;

    try {
      setState(() => _saving = true);

      if (_sessionOneEnabled && (_sessionOneFrom == null || _sessionOneTo == null)) {
        throw Exception('Please select morning session times');
      }
      if (_sessionTwoEnabled && (_sessionTwoFrom == null || _sessionTwoTo == null)) {
        throw Exception('Please select evening session times');
      }
      if (!_sessionOneEnabled && !_sessionTwoEnabled) {
        throw Exception('At least one session must be enabled');
      }

      await _doctorService.updateMyDoctorProfile(
        fullName: _fullName.trim(),
        phone: _phone.trim(),
        specialty: _specialty.trim(),
        highestDegree: _highestDegree.trim(),
        instituteName: _instituteName.trim(),
        yearOfPassing: _yearOfPassing,
        clinicAddress: _clinicAddress.trim(),
        state: _state.trim(),
        city: _city.trim(),
        pinCode: _pinCode.trim(),
        aadharNumber: _aadharNumber.trim(),
        secondaryIdType: _secondaryIdType.trim(),
        secondaryIdNumber: _secondaryIdNumber.trim(),
        councilName: _councilName.trim(),
        registrationNumber: _registrationNumber.trim(),
        registrationYear: _registrationYear,
        totalExperience: _totalExperience,
        setTimeForAllDays: _setTimeForAllDays,
        sessionOneEnabled: _sessionOneEnabled,
        sessionOneFrom: _sessionOneEnabled ? _toHHmm(_sessionOneFrom) : null,
        sessionOneTo: _sessionOneEnabled ? _toHHmm(_sessionOneTo) : null,
        sessionTwoEnabled: _sessionTwoEnabled,
        sessionTwoFrom: _sessionTwoEnabled ? _toHHmm(_sessionTwoFrom) : null,
        sessionTwoTo: _sessionTwoEnabled ? _toHHmm(_sessionTwoTo) : null,
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _timeField({
    required ThemeData theme,
    required bool enabled,
    required String label,
    required TimeOfDay? value,
    required VoidCallback? onTap,
  }) {
    final timeLabel = value == null ? '--:--' : value.format(context);

    return Material(
      color: enabled ? Colors.white : AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(14),
      elevation: enabled ? 1.5 : 0,
      shadowColor: AppColors.shadow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: enabled ? AppColors.primary.withValues(alpha: 0.45) : AppColors.outline,
              width: enabled ? 1.3 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  color: enabled
                      ? theme.colorScheme.primary.withValues(alpha: 0.12)
                      : AppColors.outline.withValues(alpha: 0.20),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.access_time_rounded,
                  size: 18,
                  color: enabled ? theme.colorScheme.primary : AppColors.textTertiary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: enabled ? AppColors.textSecondary : AppColors.textTertiary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      timeLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: enabled ? AppColors.textPrimary : AppColors.textTertiary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 22,
                color: enabled ? AppColors.textTertiary : AppColors.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sessionCard({
    required ThemeData theme,
    required String title,
    required IconData icon,
    required bool enabled,
    required ValueChanged<bool> onToggle,
    required TimeOfDay? from,
    required TimeOfDay? to,
    required VoidCallback? onPickFrom,
    required VoidCallback? onPickTo,
  }) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      shadowColor: AppColors.shadow,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outline.withValues(alpha: 0.65)),
        ),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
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
                  child: Icon(icon, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Switch.adaptive(
                  value: enabled,
                  onChanged: (v) => onToggle(v),
                  activeColor: theme.colorScheme.primary,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _timeField(
                    theme: theme,
                    enabled: enabled,
                    label: 'From',
                    value: from,
                    onTap: enabled ? onPickFrom : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _timeField(
                    theme: theme,
                    enabled: enabled,
                    label: 'To',
                    value: to,
                    onTap: enabled ? onPickTo : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sessionCard(
                              theme: theme,
                              title: 'Morning Session',
                              icon: Icons.wb_sunny_outlined,
                              enabled: _sessionOneEnabled,
                              onToggle: (v) => setState(() => _sessionOneEnabled = v),
                              from: _sessionOneFrom,
                              to: _sessionOneTo,
                              onPickFrom: () => _pickTime(
                                current: _sessionOneFrom,
                                onSelected: (t) => setState(() => _sessionOneFrom = t),
                              ),
                              onPickTo: () => _pickTime(
                                current: _sessionOneTo,
                                onSelected: (t) => setState(() => _sessionOneTo = t),
                              ),
                            ),
                            const SizedBox(height: 14),
                            _sessionCard(
                              theme: theme,
                              title: 'Evening Session',
                              icon: Icons.nights_stay_outlined,
                              enabled: _sessionTwoEnabled,
                              onToggle: (v) => setState(() => _sessionTwoEnabled = v),
                              from: _sessionTwoFrom,
                              to: _sessionTwoTo,
                              onPickFrom: () => _pickTime(
                                current: _sessionTwoFrom,
                                onSelected: (t) => setState(() => _sessionTwoFrom = t),
                              ),
                              onPickTo: () => _pickTime(
                                current: _sessionTwoTo,
                                onSelected: (t) => setState(() => _sessionTwoTo = t),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          elevation: 1,
                          shadowColor: AppColors.shadow,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _saving
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'Save',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: AppColors.onPrimary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
