import 'package:flutter/material.dart';
import 'package:tpex_healthcare/presentation/screens/auth/login_screen.dart';
import 'package:tpex_healthcare/services/storage_service.dart';
import 'package:tpex_healthcare/services/user_service.dart';

class AdminGuard extends StatefulWidget {
  final Widget child;

  const AdminGuard({super.key, required this.child});

  @override
  State<AdminGuard> createState() => _AdminGuardState();
}

class _AdminGuardState extends State<AdminGuard> {
  bool _checking = true;
  bool _allowed = false;

  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final loggedIn = await StorageService.isLoggedIn();
    bool allowed = false;

    if (loggedIn) {
      try {
        final res = await _userService.getMyUser();
        final role = (res['role'] ?? '').toString().trim().toLowerCase();
        final isAdmin = res['isAdmin'] == true || role == 'admin';
        allowed = isAdmin;

        if (isAdmin) {
          await StorageService.saveUserRole('admin');
        }
      } catch (_) {
        allowed = false;
      }
    }

    if (!mounted) return;
    setState(() {
      _checking = false;
      _allowed = allowed;
    });

    if (!allowed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_allowed) {
      return const Scaffold(body: SizedBox.shrink());
    }

    return widget.child;
  }
}
