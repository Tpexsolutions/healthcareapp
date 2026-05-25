/// lib\presentation\screens\auth\login_screen.dart
///
/// Auto-generated documentation comments.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tpex_healthcare/services/auth_service.dart';

import 'google_gmail_otp_login.dart';
// OTP REMOVED: import 'otp_screen.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_home_screen.dart';
import 'package:tpex_healthcare/presentation/screens/common/bottom_nav_bar.dart';
import 'package:tpex_healthcare/presentation/screens/patient_register/patient_register_screen.dart';
import 'package:tpex_healthcare/presentation/screens/register_as/register_as_screen.dart';
import 'package:tpex_healthcare/services/push_notification_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';
import 'package:tpex_healthcare/services/e2ee_service.dart';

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

  Timer? _cooldownTimer;
  String? _lastOtpEmail;
  int _cooldownRemainingSeconds = 0;

  bool _isCooldownActiveFor(String email) {
    if (_cooldownRemainingSeconds <= 0) return false;
    return (_lastOtpEmail ?? '') == email.trim();
  }

  void _startCooldown({required String email, required int seconds}) {
    final safeSeconds = seconds < 0 ? 0 : seconds;
    _cooldownTimer?.cancel();
    _lastOtpEmail = email.trim();

    setState(() {
      _cooldownRemainingSeconds = safeSeconds;
    });

    if (safeSeconds == 0) return;

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_cooldownRemainingSeconds <= 1) {
        setState(() {
          _cooldownRemainingSeconds = 0;
        });
        t.cancel();
        return;
      }
      setState(() {
        _cooldownRemainingSeconds--;
      });
    });
  }

  @override
  /// dispose.
  void dispose() {
    _cooldownTimer?.cancel();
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
                  
                  // Login Button (OTP REMOVED - Direct Login)
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : () async {
                        // Only continue if the email form is valid.
                        if (_formKey.currentState!.validate()) {
                          final email = emailController.text.trim();

                          setState(() => _isLoading = true);
                          try {
                            // OTP REMOVED: Direct login without OTP verification
                            final result = await _authService.directLogin(email);
                            if (!mounted) return;

                            final success = result['success'] == true;
                            final token = result['accessToken'] as String?;

                            if (success && token != null) {
                              // Save auth data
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

                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Login successful!'),
                                  backgroundColor: Colors.green,
                                ),
                              );

                              // Navigate based on role/registration
                              final hasRole = await StorageService.hasSelectedUserRole();
                              final role = hasRole ? await StorageService.getUserRole() : null;
                              final patientCompleted = (role == 'patient')
                                  ? await StorageService.isPatientProfileCompleted()
                                  : true;

                              if (!mounted) return;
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
                            } else {
                              final message = (result['message'] ?? 'Login failed').toString().trim();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(message),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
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
                              'Login',
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.onPrimary
                              ),
                            ),
                    ),
                  ),

                  /// SizedBox.
                  const SizedBox(height: 16),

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