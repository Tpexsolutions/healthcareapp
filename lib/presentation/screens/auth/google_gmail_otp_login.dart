import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tpex_healthcare/services/auth_service.dart';

import 'otp_screen.dart';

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

      Map<String, dynamic>? otpResult;

      try {
        final AuthService authService = AuthService();
        otpResult = await authService.sendOtp(email);
      } finally {
        if (context.mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }

      if (!context.mounted) return;
      final result = otpResult ?? <String, dynamic>{};
      final success = result['success'] == true;
      final initialResendSeconds = (result['cooldownSeconds'] as num?)?.toInt() ?? 30;

      if (success) {
        _startCooldown(seconds: initialResendSeconds);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('OTP sent successfully to your Gmail'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        final message = (result['message'] ?? '').toString().trim();
        final retryAfterSeconds = (result['retryAfterSeconds'] as num?)?.toInt() ?? 30;
        _startCooldown(seconds: retryAfterSeconds);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message.isEmpty
                  ? 'You can login again after $retryAfterSeconds seconds.'
                  : message,
              style: GoogleFonts.inter(),
            ),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OtpScreen(
            email: email,
            initialResendSeconds: initialResendSeconds,
          ),
        ),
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
