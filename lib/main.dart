// main.dart
 //
 // This is the starting point of the Flutter app.
 // It does 3 main things:
 // 1) Initializes local storage and notifications
 // 2) Starts the Flutter app (runApp)
 // 3) Sets up the top-level MaterialApp (theme + first screen)
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tpex_healthcare/core/theme/app_theme.dart';
import 'package:tpex_healthcare/data/repositories/appointment_repository_backend.dart';
import 'package:tpex_healthcare/presentation/blocs/appointment/appointment_bloc.dart';
import 'package:tpex_healthcare/presentation/screens/splash/splash_screen.dart';
import 'package:tpex_healthcare/services/notification_service.dart';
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

  // Launch the Flutter UI.
  runApp(const TpexHealthcareApp());
}

/// TpexHealthcareApp.
class TpexHealthcareApp extends StatelessWidget {
  /// TpexHealthcareApp.
  const TpexHealthcareApp({super.key});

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
        title: 'Tpex Healthcare',
        theme: AppTheme.lightTheme,
        // SplashScreen decides where to go next (login / role selection / home).
        home: const SplashScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
