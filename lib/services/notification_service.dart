// notification_service.dart
// - Notification service
// - Appointment reminder scheduling
// - Notification management

// This service schedules local notifications for appointments.
// Example: remind the user 30 minutes before the appointment time.

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/services/storage_service.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// NotificationService.
class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  // Initializes the notification plugin and time zone data.
  static Future<void> init() async {
    // Initialize the plugin only once.
    if (_initialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings();
    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _notificationsPlugin.initialize(initializationSettings);
    // Required for scheduling notifications at an exact local time.
    tz.initializeTimeZones();
    _initialized = true;
  }

  static Future<void> requestPermissions() async {
    if (!_initialized) await init();

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
  }

  static Future<void> cancelAll() async {
    if (!_initialized) await init();
    await _notificationsPlugin.cancelAll();
  }

  // Schedules a reminder for an upcoming appointment.
  // The reminder is scheduled 30 minutes before the appointment time.
  static Future<void> scheduleAppointmentReminder({
    required String appointmentId,
    required String doctorName,
    required DateTime appointmentDateTime,
  }) async {
    final enabled = await StorageService.getAppointmentRemindersEnabled();
    if (!enabled) return;

    // Ensure notifications are ready.
    if (!_initialized) await init();

    final reminderTime = appointmentDateTime.subtract(
      /// Duration.
      const Duration(minutes: 30),
    );

    // If the appointment is too close / already passed, skip scheduling.
    if (reminderTime.isBefore(DateTime.now())) {
      return;
    }

    final tzReminderTime = tz.TZDateTime.from(reminderTime, tz.local);

    final formattedTime = DateFormat('h:mm a').format(appointmentDateTime);

    await _notificationsPlugin.zonedSchedule(
      appointmentId.hashCode,
      'Upcoming appointment',
      'Appointment with $doctorName at $formattedTime',
      tzReminderTime,
      /// NotificationDetails.
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'appointment_reminders',
          'Appointment Reminders',
          channelDescription: 'Reminders for upcoming appointments',
          importance: Importance.max,
          priority: Priority.high,
          ticker: 'ticker',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // Cancels the scheduled reminder for a given appointment.
  static Future<void> cancelReminder(String appointmentId) async {
    if (!_initialized) await init();
    await _notificationsPlugin.cancel(appointmentId.hashCode);
  }
}
