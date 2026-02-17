// main.dart
 //
 // This is the starting point of the Flutter app.
 // It does 3 main things:
 // 1) Initializes local storage and notifications
 // 2) Starts the Flutter app (runApp)
 // 3) Sets up the top-level MaterialApp (theme + first screen)
import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tpex_healthcare/core/theme/app_theme.dart';
import 'package:tpex_healthcare/data/repositories/appointment_repository_backend.dart';
import 'package:tpex_healthcare/presentation/blocs/appointment/appointment_bloc.dart';
import 'package:tpex_healthcare/presentation/screens/doctor/doctor_detail_screen.dart';
import 'package:tpex_healthcare/presentation/screens/splash/splash_screen.dart';
import 'package:tpex_healthcare/services/doctor_service.dart';
import 'package:tpex_healthcare/services/notification_service.dart';
import 'package:tpex_healthcare/services/push_notification_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

/// main.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
  // Prepare Hive local storage so we can save login/session data.
  await StorageService.init();
  } catch (e) {
    debugPrint('StorageService initialization failed: $e');
  }
  
  try {
  // Prepare local notifications (used for appointment reminders).
  await NotificationService.init();
  } catch (e) {
    debugPrint('NotificationService initialization failed: $e');
  }

  try {
    await PushNotificationService.init();
  } catch (e) {
    debugPrint('PushNotificationService initialization failed: $e');
  }

  // Launch the Flutter UI.
  runApp(const TpexHealthcareApp());
}

/// TpexHealthcareApp.
class TpexHealthcareApp extends StatefulWidget {
  /// TpexHealthcareApp.
  const TpexHealthcareApp({super.key});

  @override
  State<TpexHealthcareApp> createState() => _TpexHealthcareAppState();
}

class _TpexHealthcareAppState extends State<TpexHealthcareApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSub;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    try {
      final uri = await _appLinks.getInitialLink();
      if (uri != null) {
        await _handleIncomingUri(uri, openImmediately: true);
      }
    } catch (_) {}

    _linkSub = _appLinks.uriLinkStream.listen(
      (uri) {
        _handleIncomingUri(uri, openImmediately: true);
      },
      onError: (_) {},
    );
  }

  String? _parseDoctorId(Uri uri) {
    if (uri.scheme != 'tpexhealthcare') return null;

    if (uri.host == 'doctor') {
      if (uri.pathSegments.isEmpty) return null;
      return uri.pathSegments.first.trim();
    }

    final seg = uri.pathSegments;
    if (seg.length >= 2 && seg.first == 'doctor') {
      return seg[1].trim();
    }

    return null;
  }

  Future<void> _handleIncomingUri(Uri uri, {required bool openImmediately}) async {
    final doctorId = _parseDoctorId(uri);
    if (doctorId == null || doctorId.isEmpty) return;

    await StorageService.savePendingDoctorId(doctorId);

    if (openImmediately) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openDoctorById(doctorId);
      });
      return;
    }

    // For non-immediate handling, we just keep the pending doctorId.
  }

  Future<void> _openDoctorById(String doctorId) async {
    try {
      final doctor = await DoctorService().getDoctorById(doctorId);
      if (doctor == null) return;

      _navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => DoctorDetailScreen(doctor: doctor),
        ),
      );
      await StorageService.clearPendingDoctorId();
    } catch (_) {}
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    super.dispose();
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    // MultiBlocProvider is used to provide app-wide BLoCs.
    // Right now we register only AppointmentBloc.
    return MultiBlocProvider(
      providers: [
        BlocProvider<AppointmentBloc>(
          create: (_) => AppointmentBloc(
            appointmentRepository: AppointmentRepositoryBackend(),
          ),
        ),
      ],
      child: MaterialApp(
        navigatorKey: _navigatorKey,
        title: 'Tpex Healthcare',
        theme: AppTheme.lightTheme,
        // SplashScreen decides where to go next (login / role selection / home).
        home: const SplashScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
