// home_screen.dart
//
// HomeScreen is the app's main dashboard tab.
//
// What it does:
// - Shows a header (greeting + location)
// - Shows the main service cards (physical appointment / online consultation)
// - Uses simple navigation callbacks to open other screens
//
// It also tries to display the best name/location for the logged-in user by:
// 1) Fetching the patient profile (if the user is a patient)
// 2) Otherwise fetching the doctor profile (if the user is a doctor)
// 3) Falling back to the stored email
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/data/repositories/appointment_repository_backend.dart';
import 'package:tpex_healthcare/domain/entities/appointment_entity.dart';
import 'package:tpex_healthcare/presentation/screens/appointment/my_appointments_screen.dart';
import 'package:tpex_healthcare/presentation/screens/doctor/doctor_list_screen.dart';
import 'package:tpex_healthcare/presentation/screens/doctor/doctor_detail_screen.dart';
import 'package:tpex_healthcare/presentation/screens/common/bottom_nav_bar.dart';
import 'package:tpex_healthcare/presentation/screens/home/widgets/home_header_section.dart';
import 'package:tpex_healthcare/presentation/screens/home/widgets/home_services_section.dart';
import 'package:tpex_healthcare/presentation/screens/referral/referral_details_screen.dart';
import 'package:tpex_healthcare/services/appointment_service.dart';
import 'package:tpex_healthcare/services/doctor_service.dart';
import 'package:tpex_healthcare/services/patient_service.dart';
import 'package:tpex_healthcare/services/referral_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';
import 'package:tpex_healthcare/services/user_service.dart';

/// HomeScreen.
class HomeScreen extends StatefulWidget {
  /// HomeScreen.
  const HomeScreen({super.key});

  @override
  /// createState.
  State<HomeScreen> createState() => _HomeScreenState();
}

class _LatestAppointmentSection extends StatelessWidget {
  final Future<AppointmentEntity?> future;
  final ValueChanged<AppointmentEntity> onTap;
  final VoidCallback onRetry;

  const _LatestAppointmentSection({
    required this.future,
    required this.onTap,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Upcoming Appointment',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        FutureBuilder<AppointmentEntity?>(
          future: future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return Container(
                height: 92,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.outline),
                ),
              );
            }

            if (snap.hasError) {
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.error),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Could not load upcoming appointment',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: onRetry,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final appt = snap.data;
            if (appt == null) {
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event_note_outlined, color: AppColors.textTertiary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'No upcoming appointments',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            final local = appt.dateTime.toLocal();
            final locale = Localizations.localeOf(context).toString();
            final dateText = DateFormat('EEE, MMM d', locale).format(local);
            final timeText = MaterialLocalizations.of(context)
                .formatTimeOfDay(TimeOfDay.fromDateTime(local));
            final type = appt.consultationType.trim().toLowerCase();
            final typeLabel = (type == 'online_chat' || type == 'online_video') ? 'Online' : 'In Clinic';

            return InkWell(
              onTap: () => onTap(appt),
              borderRadius: BorderRadius.circular(18),
              child: Ink(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white, AppColors.primarySoft],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  children: [
                    _LastAppointmentAvatar(photoUrl: appt.doctor.photoUrl),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appt.doctor.name.trim().isEmpty ? 'Doctor' : appt.doctor.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            appt.doctor.specialty.trim().isEmpty
                                ? 'Not specified'
                                : appt.doctor.specialty,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$dateText • $timeText • $typeLabel',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// _HomeScreenState.
class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final PatientService _patientService = PatientService();
  final DoctorService _doctorService = DoctorService();
  final AppointmentRepositoryBackend _appointmentRepo = AppointmentRepositoryBackend();
  final Dio _dio = Dio();
  final UserService _userService = UserService();
  final ReferralService _referralService = ReferralService();

  String _displayName = '';
  String _locationText = '';

  Uint8List? _profilePhotoBytes;

  bool _isPatient = false;
  Future<Map<String, dynamic>?> _pendingReferralFuture = Future.value(null);
  Future<AppointmentEntity?> _lastAppointmentFuture = Future.value(null);
  Future<AppointmentEntity?> _latestAppointmentFuture = Future.value(null);

  StreamSubscription<Position>? _positionSub;
  StreamSubscription<void>? _appointmentsChangedSub;
  DateTime? _lastReverseGeocodeAt;
  String? _lastReverseGeocodeKey;

  Future<Map<String, dynamic>?> _fetchPendingReferral() async {
    try {
      final res = await _referralService.getMyPendingReferral();
      final r = res['referral'];
      if (r is Map) {
        return r.cast<String, dynamic>();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  String _sanitizeCityOneWord(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';

    final withoutNumbers = trimmed.replaceAll(RegExp(r'[\p{N}]', unicode: true), ' ');
    final onlyLettersAndSpace =
        withoutNumbers.replaceAll(RegExp(r'[^\p{L}\s]', unicode: true), ' ');
    final collapsed = onlyLettersAndSpace.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (collapsed.isEmpty) return '';
    return collapsed.split(' ').first;
  }

  bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  bool _isLikelyEmulatorDefault(Position pos) {
    final lat = pos.latitude;
    final lon = pos.longitude;
    final isNearMountainView = (lat - 37.4219983).abs() < 0.08 && (lon - (-122.084)).abs() < 0.08;
    return isNearMountainView;
  }

  bool _shouldUseNetworkFallback(Position pos) {
    if (!_isAndroid) return false;
    if (_isLikelyEmulatorDefault(pos)) return true;
    if (pos.accuracy <= 0) return true;
    if (pos.accuracy >= 5000) return true;
    return false;
  }

  Future<String> _resolveNetworkLocationText() async {
    try {
      final res = await _dio.get(
        'https://ipapi.co/json/',
        options: Options(
          headers: <String, dynamic>{
            'User-Agent': 'tpex_healthcare/1.0',
            'Accept': 'application/json',
          },
        ),
      );

      final data = (res.data as Map?)?.cast<String, dynamic>();
      final cityRaw = (data?['city'] ?? '').toString().trim();
      final regionRaw = (data?['region'] ?? '').toString().trim();
      final fallbackRaw = cityRaw.isNotEmpty ? cityRaw : regionRaw;
      final city = _sanitizeCityOneWord(fallbackRaw);
      return city.isEmpty ? 'Location' : city;
    } catch (_) {
      return 'Location';
    }
  }

  @override
  /// initState.
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Load greeting name/location once when the home screen opens.
    _loadDisplayName();
    _loadProfilePhoto();
    _loadRoleAndLastAppointment();
    _appointmentsChangedSub = AppointmentService.appointmentsChanged.listen((_) {
      if (!mounted) return;
      if (!_isPatient) return;
      setState(() {
        _lastAppointmentFuture = _fetchLastAppointment();
        _latestAppointmentFuture = _fetchLatestAppointment();
      });
    });
    _startLocationUpdates();
  }

  Future<void> _loadProfilePhoto() async {
    Uint8List? photo;
    try {
      final resUser = await _userService.getMyUser();
      final user = (resUser['user'] as Map?)?.cast<String, dynamic>();
      final photoObj = (user?['profilePhoto'] as Map?)?.cast<String, dynamic>();
      final fileId = (photoObj?['fileId'] ?? '').toString().trim();
      if (fileId.isNotEmpty) {
        photo = await _userService.downloadFileBytes(fileId);
      }
    } catch (_) {
      photo = null;
    }

    if (!mounted) return;
    setState(() {
      _profilePhotoBytes = photo;
    });
  }

  Future<void> _loadRoleAndLastAppointment() async {
    final role = (await StorageService.getUserRole())?.trim() ?? '';
    final isPatient = role != 'doctor' && role != 'admin';

    if (!mounted) return;
    setState(() {
      _isPatient = isPatient;
      _pendingReferralFuture = isPatient ? _fetchPendingReferral() : Future.value(null);
      _lastAppointmentFuture = isPatient ? _fetchLastAppointment() : Future.value(null);
      _latestAppointmentFuture = isPatient ? _fetchLatestAppointment() : Future.value(null);
    });
  }

  Future<AppointmentEntity?> _fetchLastAppointment() async {
    final list = await _appointmentRepo.getUserAppointments();
    if (list.isEmpty) return null;
    return list.first;
  }

  Future<AppointmentEntity?> _fetchLatestAppointment() async {
    final list = await _appointmentRepo.getUserAppointments();
    if (list.isEmpty) return null;

    final now = DateTime.now();
    AppointmentEntity? best;
    for (final appt in list) {
      final dt = appt.dateTime.toLocal();
      if (dt.isBefore(now)) continue;
      if (best == null || dt.isBefore(best.dateTime.toLocal())) {
        best = appt;
      }
    }
    return best;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _positionSub?.cancel();
    _appointmentsChangedSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startLocationUpdates();
    }
  }

  /// _loadDisplayName.
  Future<void> _loadDisplayName() async {
    // Resolve the best display name and location text.
    //
    // We try patient profile first, then doctor profile, then fallback to email.
    String resolvedName = '';
    // Location is handled via real-time GPS (see _startLocationUpdates).

    try {
      // If the user has a patient profile, use it.
      final res = await _patientService.getMyPatientProfile();
      final patient = (res['patient'] as Map?)?.cast<String, dynamic>();
      resolvedName = (patient?['fullName'] ?? '').toString();
    } catch (_) {
      // Ignore: patient may not exist for this user.
    }

    if (resolvedName.trim().isEmpty) {
      try {
        // If patient profile did not exist, try doctor profile.
        final res = await _doctorService.getMyDoctorProfile();
        final doctor = (res['doctor'] as Map?)?.cast<String, dynamic>();
        resolvedName = (doctor?['fullName'] ?? '').toString();
      } catch (_) {
        // Ignore: doctor may not exist for this user.
      }
    }

    if (resolvedName.trim().isEmpty) {
      // Final fallback: show the email stored locally.
      resolvedName = (await StorageService.getUserEmail()) ?? '';
    }

    if (!mounted) return;
    setState(() {
      _displayName = resolvedName;
    });
  }

  Future<void> _startLocationUpdates() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() {
          _locationText = 'Enable location';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        final fallback = await _resolveNetworkLocationText();
        if (!mounted) return;
        setState(() {
          _locationText = fallback == 'Location' ? 'Location permission required' : fallback;
        });
        return;
      }

      Future<void> updateFromPosition(Position pos) async {
        final key = '${pos.latitude.toStringAsFixed(3)},${pos.longitude.toStringAsFixed(3)}';
        final now = DateTime.now();
        if (_lastReverseGeocodeKey == key && _lastReverseGeocodeAt != null) {
          final diff = now.difference(_lastReverseGeocodeAt!);
          if (diff.inSeconds < 20) return;
        }

        _lastReverseGeocodeKey = key;
        _lastReverseGeocodeAt = now;

        final text = _shouldUseNetworkFallback(pos)
            ? await _resolveNetworkLocationText()
            : await _resolveLocationText(pos);
        if (!mounted) return;
        setState(() {
          _locationText = text;
        });
      }

      final current = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      await updateFromPosition(current);

      _positionSub?.cancel();
      _positionSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 50,
        ),
      ).listen((pos) {
        updateFromPosition(pos);
      });
    } catch (_) {
      final fallback = await _resolveNetworkLocationText();
      if (!mounted) return;
      setState(() {
        _locationText = fallback;
      });
    }
  }

  Future<String> _resolveLocationText(Position pos) async {
    try {
      final places = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      final p = places.isNotEmpty ? places.first : null;

      final cityCandidate = (p?.locality ?? '').trim().isNotEmpty
          ? p!.locality!.trim()
          : (p?.subAdministrativeArea ?? '').trim().isNotEmpty
              ? p!.subAdministrativeArea!.trim()
              : (p?.administrativeArea ?? '').trim();

      final city = _sanitizeCityOneWord(cityCandidate);
      if (city.isNotEmpty) return city;
    } catch (_) {}

    try {
      final res = await _dio.get(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: <String, dynamic>{
          'format': 'jsonv2',
          'lat': pos.latitude,
          'lon': pos.longitude,
          'zoom': 14,
          'addressdetails': 1,
        },
        options: Options(
          headers: <String, dynamic>{
            'User-Agent': 'tpex_healthcare/1.0',
            'Accept': 'application/json',
          },
        ),
      );

      final data = (res.data as Map?)?.cast<String, dynamic>();
      final address = (data?['address'] as Map?)?.cast<String, dynamic>();

      final keys = ['city', 'town', 'village', 'county', 'state'];
      String raw = '';
      for (final k in keys) {
        final v = (address?[k] ?? '').toString().trim();
        if (v.isNotEmpty) {
          raw = v;
          break;
        }
      }

      final city = _sanitizeCityOneWord(raw);
      if (city.isNotEmpty) return city;
    } catch (_) {}

    return 'Location';
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    // The UI is made of a header + services section.
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeaderSection(
                displayName: _displayName,
                locationText: _locationText,
                profilePhotoBytes: _profilePhotoBytes,
                onProfileTap: () {
                  BottomNavBar.openProfile(context);
                },
                // "Consult doctor" takes the user to the doctor list.
                onConsultDoctor: () =>
                    _navigateTo(context, const DoctorListScreen()),
                specialities: const <String>[],
                onSpecialityTap: (label) => _showComingSoon(context, label),
              ),
              const SizedBox(height: 14),
              HomeServicesSection(
                // Both the "book" and "see all" actions reuse the same doctor list.
                onBookDoctorVisit: () =>
                    _navigateTo(context, const DoctorListScreen()),
                onOnlineConsultation: () =>
                    _navigateTo(context, const DoctorListScreen()),
                onComingSoon: (featureName) =>
                    _showComingSoon(context, featureName),
                showFindDoctor: _isPatient,
                betweenProblemAndDoctors: !_isPatient
                    ? null
                    : Column(
                        children: [
                          FutureBuilder<Map<String, dynamic>?>(
                            future: _pendingReferralFuture,
                            builder: (context, snap) {
                              if (snap.connectionState != ConnectionState.done) {
                                return const SizedBox.shrink();
                              }
                              final referral = snap.data;
                              if (referral == null) {
                                return const SizedBox.shrink();
                              }

                              final toDoctor = (referral['toDoctor'] is Map)
                                  ? (referral['toDoctor'] as Map).cast<String, dynamic>()
                                  : const <String, dynamic>{};
                              final toName = (toDoctor['fullName']?.toString() ?? '').trim();

                              return Column(
                                children: [
                                  Card(
                                    elevation: 1,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: ListTile(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                      leading: const Icon(Icons.campaign_outlined, color: AppColors.primary),
                                      title: Text(
                                        'Referral',
                                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                              fontWeight: FontWeight.w900,
                                              color: AppColors.textPrimary,
                                            ),
                                      ),
                                      subtitle: Text(
                                        toName.isEmpty
                                            ? 'A doctor referred you'
                                            : 'You have been referred to $toName',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: AppColors.textSecondary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                                      onTap: () async {
                                        await Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => ReferralDetailsScreen(referral: referral),
                                          ),
                                        );
                                        if (!mounted) return;
                                        setState(() {
                                          _pendingReferralFuture = _fetchPendingReferral();
                                        });
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                ],
                              );
                            },
                          ),
                          _LastAppointmentSection(
                            future: _lastAppointmentFuture,
                            onTap: (appt) => _navigateTo(context, DoctorDetailScreen(doctor: appt.doctor)),
                            onRetry: () =>
                                setState(() => _lastAppointmentFuture = _fetchLastAppointment()),
                          ),
                          const SizedBox(height: 14),
                          _LatestAppointmentSection(
                            future: _latestAppointmentFuture,
                            onTap: (appt) => _navigateTo(context, DoctorDetailScreen(doctor: appt.doctor)),
                            onRetry: () => setState(
                              () => _latestAppointmentFuture = _fetchLatestAppointment(),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  /// _navigateTo.
  void _navigateTo(BuildContext context, Widget page) {
    // Basic navigation helper for this screen.
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  /// _showComingSoon.
  void _showComingSoon(BuildContext context, String feature) {
    // Lightweight placeholder for features that are not implemented yet.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature coming soon!')),
    );
  }
}

class _LastAppointmentSection extends StatelessWidget {
  final Future<AppointmentEntity?> future;
  final ValueChanged<AppointmentEntity> onTap;
  final VoidCallback onRetry;

  const _LastAppointmentSection({
    required this.future,
    required this.onTap,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Last Appointment',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        FutureBuilder<AppointmentEntity?>(
          future: future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return Container(
                height: 92,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.outline),
                ),
              );
            }

            if (snap.hasError) {
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.error),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Could not load last appointment',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: onRetry,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final appt = snap.data;
            if (appt == null) {
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event_note_outlined, color: AppColors.textTertiary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'No appointments yet',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            final local = appt.dateTime.toLocal();
            final locale = Localizations.localeOf(context).toString();
            final dateText = DateFormat('EEE, MMM d', locale).format(local);
            final timeText = MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(local));
            final type = appt.consultationType.trim().toLowerCase();
            final typeLabel = (type == 'online_chat' || type == 'online_video') ? 'Online' : 'In Clinic';

            return InkWell(
              onTap: () => onTap(appt),
              borderRadius: BorderRadius.circular(18),
              child: Ink(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white, AppColors.primarySoft],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  children: [
                    _LastAppointmentAvatar(photoUrl: appt.doctor.photoUrl),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appt.doctor.name.trim().isEmpty ? 'Doctor' : appt.doctor.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            appt.doctor.specialty.trim().isEmpty ? 'Not specified' : appt.doctor.specialty,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$dateText • $timeText • $typeLabel',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _LastAppointmentAvatar extends StatelessWidget {
  final String photoUrl;

  const _LastAppointmentAvatar({required this.photoUrl});

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl.trim().isNotEmpty;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 56,
        height: 56,
        color: AppColors.surfaceVariant,
        child: hasPhoto
            ? Image.network(
                photoUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.person, color: AppColors.textTertiary),
              )
            : const Icon(Icons.person, color: AppColors.textTertiary),
      ),
    );
  }
}
