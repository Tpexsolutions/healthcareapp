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
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/presentation/screens/consultation/online_consultation_screen.dart';
import 'package:tpex_healthcare/presentation/screens/doctor/doctor_list_screen.dart';
import 'package:tpex_healthcare/presentation/screens/home/widgets/home_header_section.dart';
import 'package:tpex_healthcare/presentation/screens/home/widgets/home_services_section.dart';
import 'package:tpex_healthcare/services/doctor_service.dart';
import 'package:tpex_healthcare/services/patient_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

/// HomeScreen.
class HomeScreen extends StatefulWidget {
  /// HomeScreen.
  const HomeScreen({super.key});

  @override
  /// createState.
  State<HomeScreen> createState() => _HomeScreenState();
}

/// _HomeScreenState.
class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final PatientService _patientService = PatientService();
  final DoctorService _doctorService = DoctorService();
  final Dio _dio = Dio();

  String _displayName = '';
  String _locationText = '';

  StreamSubscription<Position>? _positionSub;
  DateTime? _lastReverseGeocodeAt;
  String? _lastReverseGeocodeKey;

  @override
  /// initState.
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Load greeting name/location once when the home screen opens.
    _loadDisplayName();
    _startLocationUpdates();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _positionSub?.cancel();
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
        if (!mounted) return;
        setState(() {
          _locationText = 'Location permission required';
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

        final text = await _resolveLocationText(pos);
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
      if (!mounted) return;
      setState(() {
        _locationText = 'Location';
      });
    }
  }

  Future<String> _resolveLocationText(Position pos) async {
    try {
      final places = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      final p = places.isNotEmpty ? places.first : null;

      final parts = <String>[
        if ((p?.subLocality ?? '').trim().isNotEmpty) p!.subLocality!.trim(),
        if ((p?.locality ?? '').trim().isNotEmpty) p!.locality!.trim(),
        if ((p?.administrativeArea ?? '').trim().isNotEmpty) p!.administrativeArea!.trim(),
      ];

      if (parts.isNotEmpty) {
        return parts.join(', ');
      }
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

      final parts = <String>[
        for (final k in ['suburb', 'neighbourhood', 'village', 'town', 'city', 'state'])
          if ((address?[k] ?? '').toString().trim().isNotEmpty)
            address![k].toString().trim(),
      ];

      if (parts.isNotEmpty) {
        return parts.take(3).join(', ');
      }
    } catch (_) {}

    return '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}';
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
                // "Consult doctor" takes the user to the doctor list.
                onConsultDoctor: () =>
                    _navigateTo(context, const DoctorListScreen()),
                specialities: const <String>[],
                onSpecialityTap: (label) => _showComingSoon(context, label),
              ),
              /// SizedBox.
              const SizedBox(height: 14),
              HomeServicesSection(
                // Both the "book" and "see all" actions reuse the same doctor list.
                onBookDoctorVisit: () =>
                    _navigateTo(context, const DoctorListScreen()),
                onOnlineConsultation: () =>
                    _navigateTo(context, const OnlineConsultationScreen()),
                onComingSoon: (featureName) =>
                    _showComingSoon(context, featureName),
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
