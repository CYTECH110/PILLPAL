import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/medication.dart';

class NotificationService {
  NotificationService._privateConstructor();

  static final NotificationService instance =
      NotificationService._privateConstructor();

  final FlutterLocalNotificationsPlugin plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init({
    void Function(NotificationResponse)? onNotificationTap,
  }) async {
    // Initialize timezone database
    tz_data.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        if (onNotificationTap != null) {
          onNotificationTap(response);
        }
      },
    );

    // Create Alarm Channel
    await _createAlarmChannel();

    final android =
        plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await android?.requestNotificationsPermission();
    await android?.requestExactAlarmsPermission();
  }

  Future<void> _createAlarmChannel() async {
    if (!Platform.isAndroid) return;

    final android =
        plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (android == null) return;

    const channel = AndroidNotificationChannel(
      'medicine_alarm',
      'Medicine Alarm',
      description: 'Medication Reminder Alarm',
      importance: Importance.max,
      playSound: true,
      enableLights: true,
      enableVibration: true,
    );

    await android.createNotificationChannel(channel);
  }

  Future<void> scheduleDailyReminder(Medication med) async {
    if (med.id == null) return;

    final androidDetails = AndroidNotificationDetails(
      'medicine_alarm',
      'Medicine Alarm',
      channelDescription: 'Medication Reminder Alarm',

      importance: Importance.max,
      priority: Priority.high,

      category: AndroidNotificationCategory.alarm,

      visibility: NotificationVisibility.public,

      fullScreenIntent: true,

      playSound: true,

      enableVibration: true,

      enableLights: true,

      autoCancel: false,

      ongoing: true,

      ticker: 'Medication Alarm',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final scheduledTime = _nextInstanceOf(
      med.hour,
      med.minute,
    );

    print("=======================================");
    print("Medication : ${med.name}");
    print("Alarm Time : $scheduledTime");
    print("=======================================");

    try {
      await plugin.zonedSchedule(
        med.id!,
        "💊 Time to take ${med.name}",
        med.dosage.isNotEmpty
            ? "Dosage: ${med.dosage}"
            : "Tap to confirm medication",

        scheduledTime,

        details,

        androidScheduleMode:
            AndroidScheduleMode.exactAllowWhileIdle,

        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,

        matchDateTimeComponents:
            DateTimeComponents.time,

        payload: med.id.toString(),
      );

      print("✅ Alarm Scheduled Successfully");

      final pending =
          await plugin.pendingNotificationRequests();

      print("Pending Notifications: ${pending.length}");

      for (final p in pending) {
        print(
          "ID:${p.id}  Title:${p.title}",
        );
      }
    } catch (e) {
      print("❌ ERROR");
      print(e);
    }
  }

  Future<void> cancelReminder(int medicationId) async {
    await plugin.cancel(medicationId);
  }

  tz.TZDateTime _nextInstanceOf(
    int hour,
    int minute,
  ) {
    final now = tz.TZDateTime.now(tz.local);

    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(
        const Duration(days: 1),
      );
    }

    return scheduled;
  }
}