
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    try {
      tz.initializeTimeZones();
      final String timeZoneName = (await FlutterTimezone.getLocalTimezone()).toString();
      tz.setLocalLocation(tz.getLocation(timeZoneName));

    } catch (e) {
      debugPrint("Failed to parse local timezone, falling back to UTC: $e");
      tz.setLocalLocation(tz.getLocation('Europe/London'));
    }

    // Linux-specific settings
    const LinuxInitializationSettings initializationSettingsLinux =
        LinuxInitializationSettings(defaultActionName: 'Open notification');

    // Android-specific settings
    final bool? isAllowed = await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.canScheduleExactNotifications();

    if (isAllowed == false) {
      await _notifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestExactAlarmsPermission();
    }
    const AndroidInitializationSettings androidSettings = 
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS-specific settings
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Combine settings and initialize
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
      linux: initializationSettingsLinux,
    );

    await _notifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (details) {
      },
    );
  }

  Future<void> scheduleRepeatingNotification({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    required String frequency,
  }) async { 
    // try {
    print("------------------------------------------------------------------------------");
    print("------------------------------------------------------------------------------");

    var now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    print(scheduledDate);
    
    // If the time has already passed today, schedule for next time
    if (scheduledDate.isBefore(now)) {
      if (frequency == 'Daily') {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      } else if (frequency == 'Weekly') {
        scheduledDate = scheduledDate.add(const Duration(days: 7));
      } else if (frequency == 'Monthly') {
        scheduledDate = tz.TZDateTime(tz.local, scheduledDate.year, scheduledDate.month + 1, scheduledDate.day, scheduledDate.hour, scheduledDate.minute);
      }
    }

    var matchComponents = frequency == 'Daily' 
        ? DateTimeComponents.time 
        : DateTimeComponents.dayOfWeekAndTime;

    await _notifications.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'tracker_reminders', 
          'Tracker Reminders',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: matchComponents,
    );
  
    print("------------------------------------------------------------------------------");
    print("------------------------------------------------------------------------------");
  } 
  // catch (e) {4
  //   debugPrint("Notification scheduling unsupported on this platform");
  // }
  // }

  Future<bool> requestPermissions() async {
    final iosPlugin = _notifications.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (iosPlugin != null) {
      var granted = await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      var granted = await androidPlugin.requestNotificationsPermission();
      return granted ?? false;
    }
    return false;
  }

  Future<void> cancelNotification(int id) async {
    try {
      await _notifications.cancel(id: id);
    } catch (e) {
      debugPrint("Exception caused in cancelling notification: $e");
    }
  }

  Future<void> testNotif() async {
    await _notifications.show(
      id: 0,
      title: 'Test',
      body: 'Does this work?',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'tracker_reminders', 
          'Tracker Reminders',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}