import 'package:onesignal_flutter/onesignal_flutter.dart';

class PushNotificationService {
  static bool _initialized = false;

  static const String _oneSignalAppId = String.fromEnvironment(
    'ONESIGNAL_APP_ID',
    defaultValue: '',
  );

  static Future<void> init() async {
    if (_initialized) return;
    if (_oneSignalAppId.trim().isEmpty) {
      _initialized = true;
      return;
    }

    OneSignal.initialize(_oneSignalAppId);
    await OneSignal.Notifications.requestPermission(true);

    _initialized = true;
  }

  static Future<void> login(String externalUserId) async {
    if (!_initialized) await init();
    if (_oneSignalAppId.trim().isEmpty) return;
    final id = externalUserId.trim();
    if (id.isEmpty) return;
    OneSignal.login(id);
  }

  static Future<void> logout() async {
    if (!_initialized) await init();
    if (_oneSignalAppId.trim().isEmpty) return;
    OneSignal.logout();
  }
}
