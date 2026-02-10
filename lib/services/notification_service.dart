import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import '../data/models/product.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Handle notification tap
      },
    );

    tz.initializeTimeZones();
    final String timeZoneName = await FlutterTimezone.getLocalTimezone();
    try {
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      debugPrint('Failed to set local timezone: $e');
      // Fallback or default usage
    }

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    
    // Request Exact Alarm permission (Android 12+)
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestExactAlarmsPermission();
  }

  // --- 1. Schedule Multiple Alerts (Simulating continuous reminders) ---
  static Future<void> scheduleExpiryNotification({
    required Product product,
  }) async {
    final now = DateTime.now();
    final expiry = product.expiryDate;

    // A. 3 Days Before (Warning)
    final threeDaysBefore = expiry.subtract(const Duration(days: 3));
    if (threeDaysBefore.isAfter(now)) {
      await _scheduleSingle(
        _notificationsPlugin,
        (product.id! + "_3day").hashCode,
        'Expiring Soon: ${product.name}',
        'Use ${product.name} within 3 days!',
        threeDaysBefore,
      );
    }

    // B. DAY OF EXPIRY - "Every 3 hours" Request
    // We will schedule 5 alerts for the expiry day: 8am, 11am, 2pm, 5pm, 8pm
    final times = [8, 11, 14, 17, 20];

    for (int hour in times) {
       final alertTime = DateTime(expiry.year, expiry.month, expiry.day, hour, 0);

       if (alertTime.isAfter(now)) {
          await _scheduleSingle(
            _notificationsPlugin,
            (product.id! + "_$hour").hashCode,
            'URGENT: ${product.name} Expires Today!',
            'Consume ${product.name} NOW before it goes bad! (Reminder)',
            alertTime,
          );
       }
    }
  }

  // --- Medicine Reminder ---
  static Future<void> scheduleMedicineReminder({
    required int id,
    required String medicineName,
    required String dosage,
    required TimeOfDay time,
  }) async {
    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    
    // If time is in the past today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    
    debugPrint('🔔 Scheduling Medicine Reminder for: $scheduledDate (ID: $id)');

    try {
      await _notificationsPlugin.zonedSchedule(
        id,
        '💊 Medicine Reminder: $medicineName',
        'Time to take $dosage of $medicineName',
        tz.TZDateTime.from(scheduledDate, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'medicine_reminders_v2', 
            'Medicine Reminders (Alarm)',
            channelDescription: 'High priority medicine alarms',
            importance: Importance.max,
            priority: Priority.max, // Max priority
            icon: '@mipmap/ic_launcher',
            enableVibration: true,
            playSound: true,
            audioAttributesUsage: AudioAttributesUsage.alarm,
            category: AndroidNotificationCategory.alarm,
            fullScreenIntent: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.alarmClock, // Force Alarm Clock Mode
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      debugPrint('✅ Medicine Reminder Scheduled Successfully');
    } catch (e) {
      debugPrint('❌ Medicine reminder scheduling error: $e');
    }
  }

  // --- Show immediate medicine reminder (for testing) ---
  static Future<void> showMedicineReminderNow({
    required String medicineName,
    required String dosage,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'medicine_reminders_v2', // Match channel ID
      'Medicine Reminders (Alarm)',
      channelDescription: 'High priority medicine alarms',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      enableVibration: true,
      playSound: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      category: AndroidNotificationCategory.alarm,
      fullScreenIntent: true,
    );

    await _notificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      '💊 Medicine Reminder: $medicineName',
      'Time to take $dosage of $medicineName',
      const NotificationDetails(android: androidDetails),
    );
  }

  // --- Cancel by ID ---
  static Future<void> cancel(int id) async {
    await _notificationsPlugin.cancel(id);
  }

  static Future<void> _scheduleSingle(
    FlutterLocalNotificationsPlugin plugin,
    int id,
    String title,
    String body,
    DateTime scheduledDate,
  ) async {
    try {
      await plugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'expiry_channel',
            'Expiry Alerts',
            channelDescription: 'Crucial expiry notifications',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      // Handle scheduling error (e.g., date in past)
    }
  }

  // --- 2. Welcome "Email" Notification ---
  static Future<void> showWelcomeNotification(String userName) async {
    await showImmediateNotification(
      title: 'Welcome to ExpireSensor, $userName! 👋',
      body: 'We will notify you via this app about expiring products (Email simulation enabled).',
      notificationsPlugin: _notificationsPlugin,
    );
  }

  static Future<void> cancelNotification({
    required String productId,
  }) async {
    // Cancel all possible ID variants
    await _notificationsPlugin.cancel((productId + "_3day").hashCode);
    for (int h in [8, 11, 14, 17, 20]) {
       await _notificationsPlugin.cancel((productId + "_$h").hashCode);
    }
  }

  static Future<void> showImmediateNotification({
    required String title,
    required String body,
    required FlutterLocalNotificationsPlugin notificationsPlugin,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'general',
      'General Notifications',
      channelDescription: 'General app notifications',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: '@mipmap/ic_launcher',
    );

    await notificationsPlugin.show(
      DateTime.now().millisecond,
      title,
      body,
      const NotificationDetails(android: androidDetails),
    );
  }
}
