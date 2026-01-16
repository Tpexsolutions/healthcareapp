import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tpex_healthcare/services/auth_service.dart';

import 'otp_screen.dart';

class GoogleGmailOtpLogin {
  static const String _webClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID', defaultValue: '');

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

      try {
        final AuthService authService = AuthService();
        await authService.sendOtp(email);
      } finally {
        if (context.mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('OTP sent successfully to your Gmail'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => OtpScreen(email: email)),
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
