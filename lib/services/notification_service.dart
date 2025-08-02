import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

const AndroidNotificationChannel mainChannel = AndroidNotificationChannel(
  'main_channel_id',
  'Main Notifications',
  description: 'Main notification channel for the app',
  importance: Importance.max,
);

abstract class AppNotificationService {
  Future<void> init();
  Future<void> requestPermissions();
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  });
  Future<void> scheduleDailyReminder();
  Future<void> scheduleRecurringReminder();
  Future<void> cancelNotification(int id);
}

class MobileNotificationService implements AppNotificationService {
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final List<Map<String, String>> _randomNotifications = [
    {
      'title': 'مرحباً يا ماما!',
      'body': 'كيف حال طفلك اليوم؟ نحن هنا لمساعدتك.',
    },
    {
      'title': 'نصيحة اليوم',
      'body': 'هل تأكدتي من حصول طفلك على قسط كافٍ من النوم؟',
    },
  ];

  @override
  Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('app_icon');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(android: androidSettings, iOS: iosSettings);

    tz.initializeTimeZones();

    await _notificationsPlugin.initialize(initializationSettings);

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(mainChannel);
  }

  @override
  Future<void> requestPermissions() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _notificationsPlugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();
      // ✨ FIX: Only request the essential notification permission.
      // The second request for exact alarms was removed to prevent the crash.
      await androidImplementation?.requestNotificationsPermission();
    }
  }

  @override
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    if (scheduledDate.isBefore(DateTime.now())) {
      return;
    }
    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          mainChannel.id,
          mainChannel.name,
          channelDescription: mainChannel.description,
          importance: Importance.max,
          priority: Priority.high,
          icon: 'app_icon',
        ),
        iOS: const DarwinNotificationDetails(
          sound: 'default.wav',
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  @override
  Future<void> scheduleDailyReminder() async {
    await _notificationsPlugin.zonedSchedule(
      99,
      'مرحباً بكِ في ماما مهجة!',
      'لا تنسي متابعة صحتك وصحة طفلك اليوم.',
      _nextInstanceOfTenAM(),
      NotificationDetails(
        android: AndroidNotificationDetails(
          mainChannel.id,
          mainChannel.name,
          channelDescription: mainChannel.description,
          importance: Importance.defaultImportance,
          icon: 'app_icon',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> scheduleRecurringReminder() async {
    final random = Random();
    final randomMessage =
        _randomNotifications[random.nextInt(_randomNotifications.length)];

    await _notificationsPlugin.zonedSchedule(
      100,
      randomMessage['title']!,
      randomMessage['body']!,
      tz.TZDateTime.now(tz.local).add(const Duration(seconds: 10)),
      NotificationDetails(
        android: AndroidNotificationDetails(
          mainChannel.id,
          mainChannel.name,
          channelDescription: mainChannel.description,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }

  tz.TZDateTime _nextInstanceOfTenAM() {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      10,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}

class DesktopNotificationService implements AppNotificationService {
  @override
  Future<void> init() async {}
  @override
  Future<void> requestPermissions() async {}
  @override
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {}
  @override
  Future<void> scheduleDailyReminder() async {}
  @override
  Future<void> scheduleRecurringReminder() async {}
  @override
  Future<void> cancelNotification(int id) async {}
}
