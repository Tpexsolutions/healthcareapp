// storage_service.dart
// - Storage service
// - Local storage operations
// - Data persistence methods
//
// This file stores small pieces of app state locally using Hive:
// - Whether the user is logged in
// - Selected role (patient/doctor/admin)
// - Auth token for API calls
// - Logged-in email
// - Patient profile completion flag

import 'package:hive_flutter/hive_flutter.dart';

// StorageService is a simple wrapper around Hive.
// Each method opens the same "session" box and saves/reads values by key.
class StorageService {
  static const String _sessionBoxName = 'sessionBox';
  static const String _isLoggedInKey = 'isLoggedIn';
  static const String _userRoleKey = 'userRole';
  static const String _patientProfileCompletedKey = 'patientProfileCompleted';
  static const String _authTokenKey = 'authToken';
  static const String _userEmailKey = 'userEmail';

  /// init.
  static Future<void> init() async {
    // Initializes Hive (required before any box can be opened).
    await Hive.initFlutter();
  }

  /// saveLogin.
  static Future<void> saveLogin() async {
    // Marks the session as logged in.
    final box = await Hive.openBox(_sessionBoxName);
    await box.put(_isLoggedInKey, true);
  }

  /// isLoggedIn.
  static Future<bool> isLoggedIn() async {
    // Reads the login flag.
    final box = await Hive.openBox(_sessionBoxName);
    return box.get(_isLoggedInKey, defaultValue: false);
  }

  /// saveUserRole.
  static Future<void> saveUserRole(String role) async {
    // Saves the selected role (patient/doctor/admin).
    final box = await Hive.openBox(_sessionBoxName);
    await box.put(_userRoleKey, role);
  }

  /// getUserRole.
  static Future<String?> getUserRole() async {
    // Reads the saved role.
    final box = await Hive.openBox(_sessionBoxName);
    return box.get(_userRoleKey);
  }

  /// hasSelectedUserRole.
  static Future<bool> hasSelectedUserRole() async {
    // Convenience helper used on SplashScreen.
    final role = await getUserRole();
    return role != null && role.toString().trim().isNotEmpty;
  }

  /// setPatientProfileCompleted.
  static Future<void> setPatientProfileCompleted(bool completed) async {
    // Used to force patient profile completion before opening main app.
    final box = await Hive.openBox(_sessionBoxName);
    await box.put(_patientProfileCompletedKey, completed);
  }

  /// isPatientProfileCompleted.
  static Future<bool> isPatientProfileCompleted() async {
    // Reads the patient profile completion flag.
    final box = await Hive.openBox(_sessionBoxName);
    return box.get(_patientProfileCompletedKey, defaultValue: false);
  }

  /// saveAuthToken.
  static Future<void> saveAuthToken(String token) async {
    // Saves the JWT/access token.
    final box = await Hive.openBox(_sessionBoxName);
    await box.put(_authTokenKey, token);
  }

  /// getAuthToken.
  static Future<String?> getAuthToken() async {
    // Reads the JWT/access token.
    final box = await Hive.openBox(_sessionBoxName);
    return box.get(_authTokenKey);
  }

  /// saveUserEmail.
  static Future<void> saveUserEmail(String email) async {
    // Saves the logged-in email (used to prefill forms).
    final box = await Hive.openBox(_sessionBoxName);
    await box.put(_userEmailKey, email);
  }

  /// getUserEmail.
  static Future<String?> getUserEmail() async {
    // Reads the saved email.
    final box = await Hive.openBox(_sessionBoxName);
    return box.get(_userEmailKey);
  }

  /// logout.
  static Future<void> logout() async {
    // Clears everything stored in the session box.
    final box = await Hive.openBox(_sessionBoxName);
    await box.clear();
  }
}
