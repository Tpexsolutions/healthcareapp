// bottom_nav_bar.dart
// - Bottom navigation bar widget
// - Navigation tabs
// - Tab switching logic
//
// BottomNavBar is the main shell of the app after login.
// It shows 4 tabs:
// - Home
// - Doctors
// - Appointments (role-based)
// - Profile
//
// IndexedStack is used so each tab keeps its state when switching.
// _buildNavItem builds a single icon-only nav item with a small background animation.
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/presentation/screens/doctor/doctor_patients_tab.dart';
import 'package:tpex_healthcare/presentation/screens/doctor/doctor_detail_screen.dart';
import 'package:tpex_healthcare/presentation/screens/doctor/doctor_list_screen.dart';
import 'package:tpex_healthcare/presentation/screens/auth/login_screen.dart';
import 'package:tpex_healthcare/presentation/screens/chat/chat_list_screen.dart';
import 'package:tpex_healthcare/presentation/screens/home/home_screen.dart';
import 'package:tpex_healthcare/presentation/screens/appointment/role_based_appointments_screen.dart';
import 'package:tpex_healthcare/presentation/screens/profile/profile_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/loading_indicator.dart';
import 'package:tpex_healthcare/services/doctor_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

/// BottomNavBar.
class BottomNavBar extends StatefulWidget {
  /// BottomNavBar.
  const BottomNavBar({super.key, this.initialIndex = 0});

  static const double navBarHeight = 82;

  static void openProfile(BuildContext context) {
    final state = context.findAncestorStateOfType<_BottomNavBarState>();
    if (state != null) {
      state._openProfile();
      return;
    }

    StorageService.isLoggedIn().then((loggedIn) {
      if (!loggedIn) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      );
    });
  }

  final int initialIndex;

  @override
  /// createState.
  State<BottomNavBar> createState() => _BottomNavBarState();
}

/// _BottomNavBarState.
class _BottomNavBarState extends State<BottomNavBar> {
  // Current selected tab.
  int _currentIndex = 0;

  bool _pendingDoctorHandled = false;

  bool _loggedIn = false;
  bool _isDoctor = false;

  late final Future<List<dynamic>> _sessionFuture;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex < 0 ? 0 : widget.initialIndex;
    _sessionFuture = Future.wait([
      StorageService.isLoggedIn(),
      StorageService.getUserRole(),
    ]);

    _sessionFuture.then((data) {
      if (!mounted) return;
      final loggedIn = (data[0] as bool?) ?? false;
      final role = ((data[1] as String?) ?? '').trim();
      _loggedIn = loggedIn;
      _isDoctor = loggedIn && role == 'doctor';
    });

    _consumePendingDoctorLink();
  }

  void _openProfile() {
    if (!_loggedIn) return;
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  void _consumePendingDoctorLink() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_pendingDoctorHandled) return;
      final doctorId = (await StorageService.getPendingDoctorId())?.trim() ?? '';
      if (doctorId.isEmpty) return;

      _pendingDoctorHandled = true;

      try {
        final doctor = await DoctorService().getDoctorById(doctorId);
        if (!mounted) return;
        if (doctor == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Doctor not found')),
          );
          return;
        }
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => DoctorDetailScreen(doctor: doctor)),
        );
        await StorageService.clearPendingDoctorId();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    });
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    final selectedColor = Colors.grey.shade800;
    final unselectedColor = Colors.grey.shade500;
    final selectedBg = Colors.grey.shade200;

    return FutureBuilder<List<dynamic>>(
      future: _sessionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: LoadingIndicator()));
        }

        final loggedIn = (snapshot.data?[0] as bool?) ?? false;
        final role = ((snapshot.data?[1] as String?) ?? '').trim();
        final isDoctor = loggedIn && role == 'doctor';

        final loggedOutScreen = const LoginScreen();

        if (!loggedIn) {
          return loggedOutScreen;
        }

        final screens = <Widget>[
          /// HomeScreen.
          loggedIn ? const HomeScreen() : loggedOutScreen,
          /// DoctorListScreen.
          loggedIn ? const DoctorListScreen() : loggedOutScreen,
          loggedIn ? const ChatListScreen() : loggedOutScreen,
          /// RoleBasedAppointmentsScreen.
          loggedIn ? const RoleBasedAppointmentsScreen() : loggedOutScreen,
          if (isDoctor)
            /// DoctorPatientsScreen.
            loggedIn ? DoctorPatientsScreen() : loggedOutScreen,
        ];

        final maxIndex = screens.length - 1;
        if (_currentIndex > maxIndex) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            setState(() {
              _currentIndex = 0;
            });
          });
        }

        /// PopScope.
        return PopScope(
          canPop: _currentIndex == 0,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && _currentIndex != 0) {
              setState(() {
                _currentIndex = 0;
              });
            }
          },
          child: Scaffold(
            body: IndexedStack(
              index: _currentIndex,
              children: screens,
            ),
            bottomNavigationBar: SafeArea(
              top: false,
              child: Container(
                height: BottomNavBar.navBarHeight,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Colors.grey.shade200, width: 1),
                  ),
                ),
                child: BottomNavigationBar(
                  currentIndex: _currentIndex,
                  onTap: (index) {
                    // Switch tabs.
                    if (index == 1) {
                      DoctorService.notifyDoctorStatusChanged();
                    }
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  type: BottomNavigationBarType.fixed,
                  backgroundColor: Colors.white,
                  elevation: 0,
                  showSelectedLabels: false,
                  showUnselectedLabels: false,
                  selectedFontSize: 0,
                  unselectedFontSize: 0,
                  selectedItemColor: selectedColor,
                  unselectedItemColor: unselectedColor,
                  items: [
                    _buildNavItem(
                      index: 0,
                      icon: Icons.home,
                      selectedBg: selectedBg,
                      selectedColor: selectedColor,
                      unselectedColor: unselectedColor,
                    ),
                    _buildNavItem(
                      index: 1,
                      icon: Icons.medical_services_outlined,
                      selectedBg: selectedBg,
                      selectedColor: selectedColor,
                      unselectedColor: unselectedColor,
                    ),
                    _buildNavItem(
                      index: 2,
                      icon: Icons.chat_bubble_outline,
                      selectedBg: selectedBg,
                      selectedColor: selectedColor,
                      unselectedColor: unselectedColor,
                    ),
                    _buildNavItem(
                      index: 3,
                      icon: Icons.calendar_month_outlined,
                      selectedBg: selectedBg,
                      selectedColor: selectedColor,
                      unselectedColor: unselectedColor,
                    ),
                    if (isDoctor)
                      _buildNavItem(
                        index: 4,
                        icon: Icons.people_outline,
                        selectedBg: selectedBg,
                        selectedColor: selectedColor,
                        unselectedColor: unselectedColor,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// _buildNavItem.
  BottomNavigationBarItem _buildNavItem({
    required int index,
    required IconData icon,
    required Color selectedBg,
    required Color selectedColor,
    required Color unselectedColor,
  }) {
    // Builds a single icon-only nav item with a small background animation.
    final isSelected = _currentIndex == index;
    /// BottomNavigationBarItem.
    return BottomNavigationBarItem(
      label: '',
      icon: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: isSelected ? selectedBg : Colors.transparent,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 26,
            color: isSelected ? selectedColor : unselectedColor,
          ),
        ),
      ),
    );
  }
}
