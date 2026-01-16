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
import 'package:tpex_healthcare/presentation/screens/chat/chat_list_screen.dart';
import 'package:tpex_healthcare/presentation/screens/doctor/doctor_patients_tab.dart';
import 'package:tpex_healthcare/presentation/screens/doctor/doctor_list_screen.dart';
import 'package:tpex_healthcare/presentation/screens/home/home_screen.dart';
import 'package:tpex_healthcare/presentation/screens/appointment/role_based_appointments_screen.dart';
import 'package:tpex_healthcare/presentation/screens/profile/profile_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/loading_indicator.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

/// BottomNavBar.
class BottomNavBar extends StatefulWidget {
  /// BottomNavBar.
  const BottomNavBar({super.key});

  @override
  /// createState.
  State<BottomNavBar> createState() => _BottomNavBarState();
}

/// _BottomNavBarState.
class _BottomNavBarState extends State<BottomNavBar> {
  // Current selected tab.
  int _currentIndex = 0;

  late final Future<String?> _roleFuture;

  @override
  void initState() {
    super.initState();
    _roleFuture = StorageService.getUserRole();
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    final selectedColor = Colors.grey.shade800;
    final unselectedColor = Colors.grey.shade500;
    final selectedBg = Colors.grey.shade200;

    return FutureBuilder<String?>(
      future: _roleFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: LoadingIndicator()));
        }

        final role = (snapshot.data ?? '').trim();
        final isDoctor = role == 'doctor';

        final screens = <Widget>[
          /// HomeScreen.
          const HomeScreen(),
          /// DoctorListScreen.
          const DoctorListScreen(),
          /// RoleBasedAppointmentsScreen.
          const RoleBasedAppointmentsScreen(),
          const ChatListScreen(),
          if (isDoctor)
            /// DoctorPatientsScreen.
            DoctorPatientsScreen(),
          /// ProfileScreen.
          const ProfileScreen(),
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
                height: 82,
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
                      icon: Icons.calendar_month_outlined,
                      selectedBg: selectedBg,
                      selectedColor: selectedColor,
                      unselectedColor: unselectedColor,
                    ),
                    _buildNavItem(
                      index: 3,
                      icon: Icons.chat_bubble_outline,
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
                    _buildNavItem(
                      index: isDoctor ? 5 : 4,
                      icon: Icons.person_outline,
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
