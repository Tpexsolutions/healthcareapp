/// lib\presentation\screens\admin\admin_profile_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/presentation/screens/auth/login_screen.dart';
import 'package:tpex_healthcare/services/admin_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

// Admin utility screen:
// - Allows the current admin to grant admin access to another user (by email)
// - Allows the admin to logout
class AdminProfileScreen extends StatefulWidget {
  /// AdminProfileScreen.
  const AdminProfileScreen({super.key});

  @override
  /// createState.
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

/// _AdminProfileScreenState.
class _AdminProfileScreenState extends State<AdminProfileScreen> {
  final AdminService _adminService = AdminService();
  final TextEditingController _emailController = TextEditingController();

  // Used to disable the save button while the request is in-flight.
  bool _saving = false;

  @override
  /// dispose.
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  /// _isValidEmail.
  bool _isValidEmail(String email) {
    // Basic email format validation.
    final v = email.trim();
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return emailRegex.hasMatch(v);
  }

  /// _addAdmin.
  Future<void> _addAdmin() async {
    // Calls admin API to add another admin user.
    final email = _emailController.text.trim().toLowerCase();
    if (!_isValidEmail(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(content: Text('Please enter a valid email')),
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      // Backend grants admin role to the provided email.
      await _adminService.addAdmin(email);
      if (!mounted) return;
      _emailController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(content: Text('Admin added successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _saving = false;
      });
    }
  }

  /// _logout.
  Future<void> _logout() async {
    // Clears stored auth/session data and returns to LoginScreen.
    // This ensures admin-only screens cannot be reached via back button.
    await StorageService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Scaffold.
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Text.
              const Text(
                'Make another user Admin',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              /// SizedBox.
              const SizedBox(height: 12),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),
              /// SizedBox.
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _saving ? null : _addAdmin,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Save'),
                ),
              ),
              /// Spacer.
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: _logout,
                  child: const Text('Logout'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
