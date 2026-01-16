/// lib\presentation\screens\auth\login_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tpex_healthcare/services/auth_service.dart';

import 'google_gmail_otp_login.dart';
import 'otp_screen.dart';

// LoginScreen is the first authentication screen.
//
// The user enters their email and taps "Get OTP".
// The app requests an OTP from the backend and then navigates to OtpScreen.
class LoginScreen extends StatefulWidget {
  /// LoginScreen.
  const LoginScreen({super.key});

  @override
  /// createState.
  State<LoginScreen> createState() => _LoginScreenState();
}

/// _LoginScreenState.
class _LoginScreenState extends State<LoginScreen> {
  // Reads the email typed by the user.
  final TextEditingController emailController = TextEditingController();
  // Used to validate the email form field.
  final _formKey = GlobalKey<FormState>();
  // Used to disable the button and show a loader while requesting OTP.
  bool _isLoading = false;
  // Calls the backend endpoints for sendOtp / verifyOtp.
  final AuthService _authService = AuthService();

  @override
  /// dispose.
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  /// _buildSocialButton.
  Widget _buildSocialButton({
    required String text,
    required String iconPath,
    required VoidCallback onPressed,
  }) {
    // UI helper to show a social login button (currently not implemented).
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFEEEEEE)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(iconPath, width: 22, height: 22),
            /// SizedBox.
            const SizedBox(width: 12),
            Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 16,
                color: const Color(0xFF1A1C1E),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    /// Scaffold.
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // App Logo
                  Image.asset(
                    'assets/icons/appicon.png',
                    width: 130,
                    height: 130,
                  ),
                  
                  /// SizedBox.
                  const SizedBox(height: 12),
                  
                  // App Name
                  Text(
                    'Tpex Health Care',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0D1B2A),
                    ),
                  ),
                  
                  /// SizedBox.
                  const SizedBox(height: 40),

                  // Welcome Texts
                  Text(
                    'Hi, Welcome Back!',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A1C1E),
                    ),
                  ),
                  /// SizedBox.
                  const SizedBox(height: 8),
                  Text(
                    'Hope you’re doing fine.',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: const Color(0xFF7C7C7C),
                    ),
                  ),
                  
                  /// SizedBox.
                  const SizedBox(height: 40),
              
                  // Email Input Field
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    // Email validation: required + basic email format.
                    validator: (value) {
                      final v = value?.trim() ?? '';
                      if (v.isEmpty) return 'Please enter your email';
                      final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                      if (!emailRegex.hasMatch(v)) return 'Please enter a valid email';
                      return null;
                    },
                    decoration: InputDecoration(
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: Color(0xFFAFAFAF),
                        size: 20,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 18),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: theme.colorScheme.primary),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Colors.redAccent),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
                      ),
                    ),
                  ),

                  /// SizedBox.
                  const SizedBox(height: 24),
                  
                  // Get OTP Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : () async {
                        // Only continue if the email form is valid.
                        if (_formKey.currentState!.validate()) {
                          setState(() => _isLoading = true);
                          final email = emailController.text.trim();
                          try {
                            // Ask backend to send the OTP to the email.
                            await _authService.sendOtp(email);
                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              /// SnackBar.
                              const SnackBar(
                                content: Text('OTP sent successfully to your email'),
                                backgroundColor: Colors.green,
                              ),
                            );

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                // Next screen: OTP verification.
                                builder: (_) => OtpScreen(email: email),
                              ),
                            );
                          } catch (e) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(e.toString().replaceFirst('Exception: ', '')),
                                backgroundColor: Colors.red,
                              ),
                            );
                          } finally {
                            if (mounted) {
                              setState(() => _isLoading = false);
                            }
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        disabledBackgroundColor: theme.colorScheme.primary.withOpacity(0.6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              'Get OTP',
                              style: GoogleFonts.inter(
                                fontSize: 18, 
                                fontWeight: FontWeight.w600, 
                                color: theme.colorScheme.onPrimary
                              ),
                            ),
                    ),
                  ),
                  
                  /// SizedBox.
                  const SizedBox(height: 40),
                  
                  // "or" Divider
                  Row(
                    children: [
                      /// Expanded.
                      const Expanded(child: Divider(thickness: 1, color: Color(0xFFF0F0F0))),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'or', 
                          style: GoogleFonts.inter(color: const Color(0xFF7C7C7C), fontSize: 16)
                        ),
                      ),
                      /// Expanded.
                      const Expanded(child: Divider(thickness: 1, color: Color(0xFFF0F0F0))),
                    ],
                  ),
                  
                  /// SizedBox.
                  const SizedBox(height: 40),
                  
                  // Social Login Buttons
                  _buildSocialButton(
                    text: 'Continue with Google',
                    iconPath: 'assets/icons/google_logo.png',
                    onPressed: () => GoogleGmailOtpLogin.start(context),
                  ),
                  /// SizedBox.
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}