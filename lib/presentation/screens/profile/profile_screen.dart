// profile_screen.dart
// - Profile screen UI
// - User profile display
// - Profile editing

// ProfileScreen is the "My Profile" tab.
//
// What it shows:
// - Profile photo (downloaded from the backend if available)
// - User name + phone number
// - Doctor approval status badge (only for doctor accounts)
// - A list of actions (Edit Profile, Settings, Logout, etc.)
//
// What it does:
// - Loads profile data depending on role (doctor vs patient)
// - Lets user pick a profile photo and uploads it using UserService
// - Opens EditProfileScreen and reloads the profile after saving
// - Handles logout and clears local session via StorageService

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/services/doctor_service.dart';
import 'package:tpex_healthcare/services/patient_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';
import 'package:tpex_healthcare/services/user_service.dart';
import 'package:tpex_healthcare/presentation/screens/auth/login_screen.dart';
import 'package:tpex_healthcare/presentation/screens/profile/edit_profile_screen.dart';

/// ProfileScreen.
class ProfileScreen extends StatefulWidget {
  /// ProfileScreen.
  const ProfileScreen({super.key});

  @override
  /// createState.
  State<ProfileScreen> createState() => _ProfileScreenState();
}

/// _ProfileScreenState.
class _ProfileScreenState extends State<ProfileScreen> {
  // Services used to fetch profile details.
  final PatientService _patientService = PatientService();
  final DoctorService _doctorService = DoctorService();
  final UserService _userService = UserService();

  String _fullName = '';
  String _phone = '';
  String? _doctorApprovalStatus;
  bool? _doctorIsOnline;
  bool _isDoctorRole = false;
  bool _isLoading = true;

  Uint8List? _profilePhotoBytes;
  bool _uploadingPhoto = false;
  bool _updatingOnlineStatus = false;

  @override
  /// initState.
  void initState() {
    super.initState();
    // Load profile as soon as the screen opens.
    _loadProfile();
  }

  Future<void> _toggleOnlineStatus() async {
    if (!_isDoctorRole) return;
    if (_updatingOnlineStatus) return;

    final current = _doctorIsOnline ?? false;
    final next = !current;

    setState(() {
      _updatingOnlineStatus = true;
      _doctorIsOnline = next;
    });

    try {
      await _doctorService.updateMyOnlineStatus(isOnline: next);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _doctorIsOnline = current;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _updatingOnlineStatus = false;
        });
      }
    }
  }

  /// _loadProfile.
  Future<void> _loadProfile() async {
    // Loads:
    // 1) base user (for profile photo)
    // 2) role (doctor/patient)
    // 3) role-specific profile fields (name/phone/approval status)
    Uint8List? resolvedPhotoBytes;

    try {
      if (mounted) {
        setState(() {
          _isLoading = true;
        });
      }

      try {
        // Profile photo belongs to the base "user" object, not doctor/patient.
        final resUser = await _userService.getMyUser();
        final user = (resUser['user'] as Map?)?.cast<String, dynamic>();
        final photo = (user?['profilePhoto'] as Map?)?.cast<String, dynamic>();
        final fileId = (photo?['fileId'] ?? '').toString().trim();
        if (fileId.isNotEmpty) {
          resolvedPhotoBytes = await _userService.downloadFileBytes(fileId);
        }
      } catch (_) {
        // Ignore.
      }

      final role = await StorageService.getUserRole();
      _isDoctorRole = role == 'doctor';

      if (role == 'doctor') {
        // Doctors show approval status.
        final res = await _doctorService.getMyDoctorProfile();
        final doctor = (res['doctor'] as Map?)?.cast<String, dynamic>();
        if (doctor != null) {
          _fullName = (doctor['fullName'] ?? '').toString();
          _phone = (doctor['phone'] ?? '').toString();
          _doctorApprovalStatus = (doctor['approvalStatus'] ?? '').toString();
          _doctorIsOnline = (doctor['isOnline'] as bool?) ?? false;
        }
      } else {
        // Patients do not have approval status.
        final res = await _patientService.getMyPatientProfile();
        final patient = (res['patient'] as Map?)?.cast<String, dynamic>();
        if (patient != null) {
          _fullName = (patient['fullName'] ?? '').toString();
          _phone = (patient['phone'] ?? '').toString();
          _doctorApprovalStatus = null;
          _doctorIsOnline = null;
        }
      }
    } catch (_) {
      // Keep UI minimal; no extra UI changes.
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _profilePhotoBytes = resolvedPhotoBytes;
        });
      }
    }
  }

  /// _pickAndUploadProfilePhoto.
  Future<void> _pickAndUploadProfilePhoto() async {
    // Allows selecting an image file from device and uploading it.
    // After upload, we re-download bytes from backend when possible.
    if (_uploadingPhoto) return;

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.single;
    final bytes = file.bytes;
    final fileName = (file.name).trim();

    if (bytes == null || bytes.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(
          content: Text('Unable to read selected image. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _uploadingPhoto = true);
    try {
      // Upload the selected bytes to the backend.
      final res = await _userService.updateMyProfilePhoto(bytes: bytes, fileName: fileName);
      final user = (res['user'] as Map?)?.cast<String, dynamic>();
      final photo = (user?['profilePhoto'] as Map?)?.cast<String, dynamic>();
      final fileId = (photo?['fileId'] ?? '').toString().trim();

      Uint8List resolvedBytes = Uint8List.fromList(bytes);
      if (fileId.isNotEmpty) {
        // Prefer the backend version (it may process/resize images).
        resolvedBytes = await _userService.downloadFileBytes(fileId);
      }

      if (!mounted) return;
      setState(() {
        _profilePhotoBytes = resolvedBytes;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        /// SnackBar.
        const SnackBar(content: Text('Profile photo updated'), backgroundColor: Colors.green),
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
        setState(() => _uploadingPhoto = false);
      }
    }
  }

  /// _formatPhone.
  String _formatPhone(String phone) {
    // Simple formatting for display.
    final p = phone.trim();
    if (p.isEmpty) return '';
    if (p.startsWith('+')) return p;
    if (p.length == 10) return '+91 $p';
    return p;
  }

  /// _openEditProfile.
  Future<void> _openEditProfile() async {
    // Opens the EditProfileScreen and refreshes this screen if saved.
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          initialFullName: _fullName,
          initialPhone: _phone,
        ),
      ),
    );

    if (saved == true) {
      /// _loadProfile.
      await _loadProfile();
    }
  }

  /// _handleLogout.
  Future<void> _handleLogout() async {
    // Shows a confirmation bottom sheet, then clears local session and routes to login.
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (context) {
        final theme = Theme.of(context);
        /// Container.
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Logout',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                ),
                /// SizedBox.
                const SizedBox(height: 12),
                /// Divider.
                const Divider(height: 1, color: AppColors.outline),
                /// SizedBox.
                const SizedBox(height: 18),
                Text(
                  'Are you sure you want to log out?',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                ),
                /// SizedBox.
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context, false),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.neutralButton,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                    ),
                    /// SizedBox.
                    const SizedBox(width: 14),
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          child: Text(
                            'Yes, Logout',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed == true) {
      await StorageService.logout();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
        (route) => false,
      );
    }
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    // Compute UI-only values.
    final displayName = _fullName.trim();
    final displayPhone = _formatPhone(_phone);
    final theme = Theme.of(context);

    final statusRaw = (_doctorApprovalStatus ?? '').trim().toLowerCase();
    final isDoctor = _isDoctorRole;
    final statusLabel = statusRaw == 'approved' ? 'Approved' : 'Pending';
    final statusColor = statusRaw == 'approved' ? Colors.green : Colors.orange;

    final isOnline = _doctorIsOnline ?? false;
    final onlineLabel = isOnline ? 'Online' : 'Offline';
    final onlineColor = isOnline ? Colors.green : Colors.red;

    /// Scaffold.
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                // Pull-to-refresh simply reloads profile values.
                onRefresh: _loadProfile,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      /// SizedBox.
                      const SizedBox(height: 12),
                      /// SizedBox.
                      const SizedBox(height: 12),
                      Center(
                        child: Stack(
                          children: [
                            // Profile avatar uses downloaded image bytes when available.
                            CircleAvatar(
                              radius: 72,
                              backgroundColor: AppColors.surfaceVariant,
                              backgroundImage:
                                  _profilePhotoBytes == null ? null : MemoryImage(_profilePhotoBytes!),
                              child: _profilePhotoBytes != null
                                  ? null
                                  : Icon(
                                      Icons.person,
                                      size: 56,
                                      color: AppColors.textTertiary,
                                    ),
                            ),
                            Positioned(
                              right: 2,
                              bottom: 2,
                              child: Material(
                                color: Colors.transparent,
                                shape: const CircleBorder(),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  // Edit icon triggers file picker + upload.
                                  onTap: _pickAndUploadProfilePhoto,
                                  customBorder: const CircleBorder(),
                                  child: Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: _uploadingPhoto
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                              ),
                                            )
                                          : const Icon(
                                              Icons.edit,
                                              size: 18,
                                              color: Colors.white,
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 14),
                      Text(
                        displayName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 6),
                      Text(
                        displayPhone,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      if (isDoctor) ...[
                        /// SizedBox.
                        const SizedBox(height: 10),
                        // Doctor accounts show approval status (pending/approved).
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: statusColor.withValues(alpha: 0.35)),
                              ),
                              child: Text(
                                'Status: $statusLabel',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: statusColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Material(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: _updatingOnlineStatus ? null : _toggleOnlineStatus,
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: onlineColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: onlineColor.withValues(alpha: 0.35)),
                                  ),
                                  child: Text(
                                    onlineLabel,
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: onlineColor,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      /// SizedBox.
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Material(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              _ProfileRow(
                                icon: Icons.manage_accounts_outlined,
                                title: 'Edit Profile',
                                onTap: _openEditProfile,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  topRight: Radius.circular(12),
                                ),
                              ),
                              /// Divider.
                              const Divider(height: 1, color: AppColors.outline),
                              _ProfileRow(
                                icon: Icons.favorite_border,
                                title: 'Favorite',
                                onTap: () {},
                              ),
                              /// Divider.
                              const Divider(height: 1, color: AppColors.outline),
                              _ProfileRow(
                                icon: Icons.notifications_none_outlined,
                                title: 'Notifications',
                                onTap: () {},
                              ),
                              /// Divider.
                              const Divider(height: 1, color: AppColors.outline),
                              _ProfileRow(
                                icon: Icons.settings_outlined,
                                title: 'Settings',
                                onTap: () {},
                              ),
                              /// Divider.
                              const Divider(height: 1, color: AppColors.outline),
                              _ProfileRow(
                                icon: Icons.help_outline,
                                title: 'Help and Support',
                                onTap: () {},
                              ),
                              /// Divider.
                              const Divider(height: 1, color: AppColors.outline),
                              _ProfileRow(
                                icon: Icons.description_outlined,
                                title: 'Terms and Conditions',
                                onTap: () {},
                              ),
                              /// Divider.
                              const Divider(height: 1, color: AppColors.outline),
                              _ProfileRow(
                                icon: Icons.logout,
                                title: 'Log Out',
                                onTap: _handleLogout,
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(12),
                                  bottomRight: Radius.circular(12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

/// _ProfileRow.
class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final BorderRadius? borderRadius;

  /// _ProfileRow.
  const _ProfileRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.borderRadius,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    // Reusable clickable row for the profile action list.
    return InkWell(
      onTap: onTap,
      borderRadius: borderRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.textPrimary),
            /// SizedBox.
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
            /// Icon.
            const Icon(
              Icons.chevron_right,
              size: 22,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
