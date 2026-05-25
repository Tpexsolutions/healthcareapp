import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_home_screen.dart';
import 'package:tpex_healthcare/presentation/screens/common/bottom_nav_bar.dart';
import 'package:tpex_healthcare/presentation/screens/patient_register/patient_register_screen.dart';
import 'package:tpex_healthcare/presentation/screens/register_as/register_as_screen.dart';
import 'package:tpex_healthcare/services/auth_service.dart';
import 'package:tpex_healthcare/services/e2ee_service.dart';
import 'package:tpex_healthcare/services/push_notification_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

// OTP REMOVED: import 'otp_screen.dart';

class GoogleGmailOtpLogin {
  static const String _webClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID', defaultValue: '');

  static DateTime? _cooldownStartedAt;
  static int _cooldownSeconds = 30;
  static Timer? _cooldownTimer;
  static int _cooldownRemainingSeconds = 0;

  static void _startCooldown({required int seconds}) {
    final safeSeconds = seconds < 0 ? 0 : seconds;
    _cooldownTimer?.cancel();
    _cooldownStartedAt = DateTime.now();
    _cooldownSeconds = safeSeconds;
    _cooldownRemainingSeconds = safeSeconds;

    if (safeSeconds == 0) return;

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_cooldownRemainingSeconds <= 1) {
        _cooldownRemainingSeconds = 0;
        t.cancel();
        return;
      }
      _cooldownRemainingSeconds--;
    });
  }

  static int _getRemainingCooldownSeconds() {
    final startedAt = _cooldownStartedAt;
    if (startedAt == null) return 0;
    final elapsed = DateTime.now().difference(startedAt).inSeconds;
    final remaining = _cooldownSeconds - elapsed;
    return remaining > 0 ? remaining : 0;
  }

  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: _webClientId.isEmpty ? null : _webClientId,
    scopes: const <String>['email'],
  );

  static Future<void> start(BuildContext context) async {
    if (kIsWeb && _webClientId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Google login is not configured for Web. Run with --dart-define=GOOGLE_WEB_CLIENT_ID=YOUR_WEB_CLIENT_ID',
            style: GoogleFonts.inter(),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final remaining = _getRemainingCooldownSeconds();
    if (remaining > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'You can login again after $remaining seconds.',
            style: GoogleFonts.inter(),
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    GoogleSignInAccount? account;

    try {
      // Try silent sign-in first to reuse the last account when possible.
      account = await _googleSignIn.signInSilently();
      account ??= await _googleSignIn.signIn();

      // User cancelled the Google account picker.
      if (account == null) return;

      final email = account.email.trim();
      if (email.isEmpty) {
        throw Exception('Could not detect Gmail address');
      }

      if (!context.mounted) return;

      // Show loader only for the OTP request.
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      Map<String, dynamic>? loginResult;
      try {
        final AuthService authService = AuthService();
        loginResult = await authService.directLogin(email);
      } finally {
        if (context.mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }

      if (!context.mounted) return;

      final result = loginResult ?? <String, dynamic>{};
      final success = result['success'] == true;
      final token = result['accessToken'] as String?;

      if (!success || token == null || token.trim().isEmpty) {
        final message = (result['message'] ?? 'Login failed').toString().trim();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message.isEmpty ? 'Login failed' : message, style: GoogleFonts.inter()),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      await StorageService.saveAuthToken(token);
      await StorageService.saveUserEmail(email);
      await StorageService.saveLogin();

      final userId = ((result['user'] as Map?)?['id'] ?? '').toString().trim();
      await PushNotificationService.login(userId);

      try {
        await E2eeService().ensureInitialized();
        await E2eeService().publishMyBundle();
      } catch (_) {}

      final isRegistered = result['isRegistered'] == true;
      final backendRole = result['role'] as String?;

      if (isRegistered && backendRole != null && backendRole.trim().isNotEmpty) {
        await StorageService.saveUserRole(backendRole);
        if (backendRole == 'patient') {
          await StorageService.setPatientProfileCompleted(true);
        }
      }

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login successful!'),
          backgroundColor: Colors.green,
        ),
      );

      final hasRole = await StorageService.hasSelectedUserRole();
      final role = hasRole ? await StorageService.getUserRole() : null;
      final patientCompleted = (role == 'patient') ? await StorageService.isPatientProfileCompleted() : true;

      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) {
            if (backendRole == 'admin') return const AdminHomeScreen();
            if (isRegistered) return const BottomNavBar();
            if (!hasRole) return const RegisterAsScreen();
            if (role == 'patient' && !patientCompleted) {
              return const PatientRegisterScreen();
            }
            return const BottomNavBar();
          },
        ),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
            style: GoogleFonts.inter(),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
