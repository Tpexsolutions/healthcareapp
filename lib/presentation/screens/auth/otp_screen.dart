/// lib\presentation\screens\auth\otp_screen.dart
///
/// Auto-generated documentation comments.
import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/presentation/screens/admin/admin_home_screen.dart';
import 'package:tpex_healthcare/presentation/screens/common/bottom_nav_bar.dart';
import 'package:tpex_healthcare/presentation/screens/patient_register/patient_register_screen.dart';
import 'package:tpex_healthcare/presentation/screens/register_as/register_as_screen.dart';
import 'package:tpex_healthcare/services/auth_service.dart';
import 'package:tpex_healthcare/services/push_notification_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';
import 'package:tpex_healthcare/services/e2ee_service.dart';

// OtpScreen verifies the one-time password (OTP) sent to the user's email.
//
// Flow:
// - User enters 5 digits
// - App calls backend to verify OTP
// - On success, token + basic session data are saved in StorageService
// - Then user is routed based on role/registration status
class OtpScreen extends StatefulWidget {
  final String email;
  final int? initialResendSeconds;
  /// OtpScreen.
  const OtpScreen({
    super.key,
    required this.email,
    this.initialResendSeconds,
  });

  @override
  /// createState.
  State<OtpScreen> createState() => _OtpScreenState();
}

/// _OtpScreenState.
class _OtpScreenState extends State<OtpScreen> {

  // Controllers/focus nodes for the 5 OTP digit boxes.
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  
  // Extra focus nodes used by RawKeyboardListener (to handle backspace navigation).
  //
  // Note: RawKeyboardListener requires its own focus node to receive key events.
  // The actual text input focus is handled by `_focusNodes` (TextField focus).
  final List<FocusNode> _keyboardNodes = List.generate(6, (_) => FocusNode());

  // Used to disable the verify button and show a loader while verifying.
  bool _isVerifying = false;

  // Resend control to avoid spamming the OTP endpoint.
  bool _canResend = true;
  int _resendTimerCount = 30;
  Timer? _timer;

  final AuthService _authService = AuthService();

  // Joins the 5 input boxes into a single OTP string.
  String get _enteredOtp => _controllers.map((c) => c.text).join();

  @override
  void initState() {
    super.initState();
    final initial = widget.initialResendSeconds;
    if (initial != null && initial > 0) {
      _startCountdown(seconds: initial);
    }
  }

  @override
  /// dispose.
  void dispose() {
    _timer?.cancel();
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    for (var k in _keyboardNodes) {
      k.dispose();
    }
    super.dispose();
  }

  // When user taps "Resend":
  // - call sendOtp(email)
  // - start a countdown (30 seconds) before allowing resend again
  Future<void> _startResendTimer() async {
    if (!_canResend) return;
    setState(() {
      _canResend = false;
    });

    try {
      final result = await _authService.sendOtp(widget.email);
      final success = result['success'] == true;
      final seconds = success
          ? (result['cooldownSeconds'] as num?)?.toInt() ?? 30
          : (result['retryAfterSeconds'] as num?)?.toInt() ?? 30;

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          /// SnackBar.
          const SnackBar(content: Text('OTP Resent!'), backgroundColor: Colors.green),
        );
      } else {
        final message = (result['message'] ?? '').toString().trim();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message.isEmpty ? 'Please wait before requesting another OTP.' : message),
            backgroundColor: Colors.orange,
          ),
        );
      }

      _startCountdown(seconds: seconds);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _canResend = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _startCountdown({required int seconds}) {
    final safeSeconds = seconds < 0 ? 0 : seconds;
    setState(() {
      _canResend = safeSeconds == 0;
      _resendTimerCount = safeSeconds;
    });

    // Cancel any existing timer to avoid multiple timers running in parallel.
    _timer?.cancel();
    if (safeSeconds == 0) return;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_resendTimerCount <= 1) {
        setState(() {
          _resendTimerCount = 0;
          _canResend = true;
        });
        timer.cancel();
        return;
      }

      setState(() {
        _resendTimerCount--;
      });
    });
  }

  // Verify only when all 5 digits are entered.
  Future<void> _verifyOtp() async {
    if (_enteredOtp.length != 6) return;

    setState(() => _isVerifying = true);

    try {
      // Ask backend to verify OTP.
      final result = await _authService.verifyOtp(widget.email, _enteredOtp);
      final token = result['accessToken'] as String?;

      if (token == null || token.trim().isEmpty) {
        /// Exception.
        throw Exception('Missing access token from server');
      }

      // `isRegistered` means the backend already has a completed profile for this user.
      // `role` is the authoritative role when available (patient/doctor/admin).
      final isRegistered = result['isRegistered'] == true;
      final backendRole = result['role'] as String?;
      final userId = ((result['user'] as Map?)?['id'] ?? '').toString().trim();

      // Persist login session data locally.
      // This is used by SplashScreen to restore the session and route without re-login.
      await StorageService.saveAuthToken(token);
      await StorageService.saveUserEmail(widget.email);
      await StorageService.saveLogin();

      await PushNotificationService.login(userId);

      try {
        await E2eeService().ensureInitialized();
        await E2eeService().publishMyBundle();
      } catch (_) {
      }

      if (isRegistered && backendRole != null && backendRole.trim().isNotEmpty) {
        // If backend already knows the role, store it locally so SplashScreen can route.
        await StorageService.saveUserRole(backendRole);
        if (backendRole == 'patient') {
          await StorageService.setPatientProfileCompleted(true);
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(content: Text('Verification Successful'), backgroundColor: Colors.green),
      );

      // Decide the next route.
      //
      // Priority order:
      // 1) Admin -> admin dashboard
      // 2) Registered users -> main app
      // 3) Otherwise -> role selection and/or patient profile completion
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
            // Admin goes directly to admin dashboard.
            if (backendRole == 'admin') return const AdminHomeScreen();

            // If the backend says user is registered, take them to the main app.
            if (isRegistered) return const BottomNavBar();

            // Otherwise, ask the user to choose a role and complete profile if needed.
            if (!hasRole) return const RegisterAsScreen();
            if (role == 'patient' && !patientCompleted) {
              /// PatientRegisterScreen.
              return const PatientRegisterScreen();
            }
            /// BottomNavBar.
            return const BottomNavBar();
          },
        ),
        (route) => false,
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
        setState(() => _isVerifying = false);
      }
    }
  }

  // One single OTP digit input field.
  Widget _buildOtpField(int index) {
    /// Container.
    return Container(
      width: 46,
      height: 60,

      margin: const EdgeInsets.symmetric(horizontal: 3),
      child: RawKeyboardListener(
        focusNode: _keyboardNodes[index],
        onKey: (RawKeyEvent event) {
          // Detect Backspace when field is empty to move focus back.
          if (event is RawKeyDownEvent && 
              event.logicalKey == LogicalKeyboardKey.backspace && 
              _controllers[index].text.isEmpty && 
              index > 0) {
            _focusNodes[index - 1].requestFocus();
          }
        },

        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,

          style: GoogleFonts.inter(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1C1E),
            height: 1.5, // Better vertical centering
          ),
          maxLength: 1,
          decoration: InputDecoration(
            counterText: "",
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 0), // Add vertical padding
            isDense: true, // Reduces the default height
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEEEEEE), width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEEEEEE), width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          onChanged: (value) {
            // If user types a digit, move to next field.
            if (value.isNotEmpty && index < 5) {
              _focusNodes[index + 1].requestFocus();
            }
            
            // Auto-verify if all 5 digits are entered.
            if (_enteredOtp.length == 6) {
              FocusScope.of(context).unfocus();
              _verifyOtp();
            }
          },
        ),
      ),
    );
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Scaffold.
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24),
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

              // Title
              Text(
                'Verify OTP',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1C1E),
                ),
              ),
              /// SizedBox.
              const SizedBox(height: 8),
              Text(
                'Enter the code sent to ${widget.email}',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: const Color(0xFF7C7C7C),
                  height: 1.5,
                ),
              ),
              /// SizedBox.
              const SizedBox(height: 40),
              
              // OTP Fields Row
              Row(
                mainAxisAlignment: MainAxisAlignment.center, 
                children: List.generate(6, (i) => _buildOtpField(i)),
              ),
              
              /// SizedBox.
              const SizedBox(height: 40),
              
              // Verify Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isVerifying ? null : _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: AppColors.primary.withOpacity(0.6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: _isVerifying
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Verify',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              
              /// SizedBox.
              const SizedBox(height: 32),
              
              // Resend Text with Timer logic
              RichText(
                text: TextSpan(
                  style: GoogleFonts.inter(
                    color: const Color(0xFF7C7C7C),
                    fontSize: 16,
                  ),
                  children: [
                    /// TextSpan.
                    const TextSpan(text: "Didn't get the code? "),
                    TextSpan(
                      text: _canResend ? 'Resend' : 'Resend in ${_resendTimerCount}s',
                      style: TextStyle(
                        color: _canResend ? AppColors.primary : const Color(0xFF7C7C7C),
                        fontWeight: FontWeight.w600,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = _canResend ? _startResendTimer : null,
                    ),
                  ],
                ),
              ),
              /// SizedBox.
              const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}