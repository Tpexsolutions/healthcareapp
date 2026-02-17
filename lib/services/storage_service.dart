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
// - Current user ID (derived from JWT)

import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tpex_healthcare/data/datasources/remote/api_client.dart';
import 'package:tpex_healthcare/services/push_notification_service.dart';

// StorageService is a simple wrapper around Hive.
// Each method opens the same "session" box and saves/reads values by key.
class StorageService {
  static const String _sessionBoxName = 'sessionBox';
  static const String _isLoggedInKey = 'isLoggedIn';
  static const String _userRoleKey = 'userRole';
  static const String _patientProfileCompletedKey = 'patientProfileCompleted';
  static const String _authTokenKey = 'authToken';
  static const String _userIdKey = 'userId';
  static const String _userEmailKey = 'userEmail';
  static const String _pendingDoctorIdKey = 'pendingDoctorId';
  static const String _appointmentRemindersEnabledKey = 'appointmentRemindersEnabled';

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  static String _normalizeBearerToken(String token) {
    var t = token.trim();
    while (t.toLowerCase().startsWith('bearer ')) {
      t = t.substring(7).trim();
    }
    return t;
  }

  static String? _decodeJwtSub(String token) {
    try {
      final parts = token.split('.');
      if (parts.length < 2) return null;
      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final m = jsonDecode(decoded);
      if (m is Map && m['sub'] != null) {
        final v = m['sub'].toString().trim();
        return v.isEmpty ? null : v;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static bool _useSecureStorageForToken() {
    if (kIsWeb) return false;
    return true;
  }

  static Future<String?> getUserId() async {
    final box = await Hive.openBox(_sessionBoxName);
    final v = (box.get(_userIdKey) ?? '').toString().trim();
    return v.isEmpty ? null : v;
  }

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
    final normalizedToken = _normalizeBearerToken(token);
    try {
      final sub = _decodeJwtSub(normalizedToken);
      if (sub != null && sub.trim().isNotEmpty) {
        final box = await Hive.openBox(_sessionBoxName);
        await box.put(_userIdKey, sub);
      }
    } catch (_) {
      // Ignore.
    }
    if (_useSecureStorageForToken()) {
      await _secureStorage.write(key: _authTokenKey, value: normalizedToken);
      final box = await Hive.openBox(_sessionBoxName);
      await box.delete(_authTokenKey);
      return;
    }
    final box = await Hive.openBox(_sessionBoxName);
    await box.put(_authTokenKey, normalizedToken);
  }

  /// getAuthToken.
  static Future<String?> getAuthToken() async {
    // Reads the JWT/access token.
    if (_useSecureStorageForToken()) {
      final secureToken = await _secureStorage.read(key: _authTokenKey);
      if (secureToken != null && secureToken.trim().isNotEmpty) {
        final normalized = _normalizeBearerToken(secureToken);
        return normalized.isEmpty ? null : normalized;
      }

      final box = await Hive.openBox(_sessionBoxName);
      final legacyToken = box.get(_authTokenKey);
      if (legacyToken is String && legacyToken.trim().isNotEmpty) {
        final normalized = _normalizeBearerToken(legacyToken);
        if (normalized.isNotEmpty) {
          await _secureStorage.write(key: _authTokenKey, value: normalized);
        }
        await box.delete(_authTokenKey);
        return normalized.isEmpty ? null : normalized;
      }

      return null;
    }
    final box = await Hive.openBox(_sessionBoxName);
    final raw = (box.get(_authTokenKey) ?? '').toString();
    final normalized = _normalizeBearerToken(raw);
    return normalized.isEmpty ? null : normalized;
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

  /// savePendingDoctorId.
  static Future<void> savePendingDoctorId(String doctorId) async {
    final box = await Hive.openBox(_sessionBoxName);
    await box.put(_pendingDoctorIdKey, doctorId);
  }

  /// getPendingDoctorId.
  static Future<String?> getPendingDoctorId() async {
    final box = await Hive.openBox(_sessionBoxName);
    return box.get(_pendingDoctorIdKey);
  }

  /// clearPendingDoctorId.
  static Future<void> clearPendingDoctorId() async {
    final box = await Hive.openBox(_sessionBoxName);
    await box.delete(_pendingDoctorIdKey);
  }

  static Future<void> setAppointmentRemindersEnabled(bool enabled) async {
    final box = await Hive.openBox(_sessionBoxName);
    await box.put(_appointmentRemindersEnabledKey, enabled);
  }

  static Future<bool> getAppointmentRemindersEnabled() async {
    final box = await Hive.openBox(_sessionBoxName);
    return box.get(_appointmentRemindersEnabledKey, defaultValue: true);
  }

  /// logout.
  static Future<void> logout() async {
    // Clears everything stored in the session box.
    try {
      await PushNotificationService.logout();
    } catch (_) {
      // Ignore.
    }
    try {
      ApiClient().removeAuthToken();
    } catch (_) {
      // Ignore.
    }
    if (_useSecureStorageForToken()) {
      await _secureStorage.delete(key: _authTokenKey);
    }
    final box = await Hive.openBox(_sessionBoxName);
    await box.clear();
  }
}
