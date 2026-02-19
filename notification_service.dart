import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:muslim_libya/services/prayer_times_service.dart';

class NotificationService {
  static NotificationService? _instance;
  static NotificationService get instance => _instance ??= NotificationService._();
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Africa/Tripoli'));

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions on Android 13+
    if (Platform.isAndroid) {
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
  }

  Future<void> schedulePrayerNotifications(PrayerTimesModel times) async {
    await cancelAllNotifications();

    final prayers = [
      _PrayerSchedule(name: 'الفجر', time: times.fajr, id: 1),
      _PrayerSchedule(name: 'الظهر', time: times.dhuhr, id: 2),
      _PrayerSchedule(name: 'العصر', time: times.asr, id: 3),
      _PrayerSchedule(name: 'المغرب', time: times.maghrib, id: 4),
      _PrayerSchedule(name: 'العشاء', time: times.isha, id: 5),
    ];

    for (final prayer in prayers) {
      if (prayer.time.isAfter(DateTime.now())) {
        await _schedulePrayer(prayer);
        // Pre-adhan alert 10 min before
        await _schedulePreAlert(prayer);
      }
    }
  }

  Future<void> _schedulePrayer(_PrayerSchedule prayer) async {
    final androidDetails = AndroidNotificationDetails(
      'prayer_channel',
      'أوقات الصلاة',
      channelDescription: 'إشعارات أوقات الصلاة',
      importance: Importance.max,
      priority: Priority.high,
      sound: const RawResourceAndroidNotificationSound('adhan'),
      enableVibration: true,
      styleInformation: const BigTextStyleInformation(''),
      icon: '@mipmap/ic_launcher',
      largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
    );

    await _plugin.zonedSchedule(
      prayer.id,
      'حان وقت ${prayer.name}',
      'الصلاة خير من النوم 🕌',
      tz.TZDateTime.from(prayer.time, tz.local),
      NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'prayer_${prayer.name}',
    );
  }

  Future<void> _schedulePreAlert(_PrayerSchedule prayer) async {
    final preAlertTime = prayer.time.subtract(const Duration(minutes: 10));
    if (preAlertTime.isBefore(DateTime.now())) return;

    const androidDetails = AndroidNotificationDetails(
      'pre_prayer_channel',
      'تنبيه قبل الأذان',
      channelDescription: 'تنبيه قبل موعد الأذان بـ 10 دقائق',
      importance: Importance.high,
      priority: Priority.high,
      enableVibration: true,
    );

    await _plugin.zonedSchedule(
      prayer.id + 10,
      'استعد لصلاة ${prayer.name}',
      'موعد ${prayer.name} بعد 10 دقائق ⏰',
      tz.TZDateTime.from(preAlertTime, tz.local),
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'pre_prayer_${prayer.name}',
    );
  }

  Future<void> showInstantNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'general_channel',
      'إشعارات عامة',
      channelDescription: 'الإشعارات العامة للتطبيق',
      importance: Importance.high,
      priority: Priority.high,
    );

    await _plugin.show(
      999,
      title,
      body,
      const NotificationDetails(android: androidDetails),
      payload: payload,
    );
  }

  Future<void> scheduleKhatmaReminder(TimeOfDay time) async {
    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const androidDetails = AndroidNotificationDetails(
      'khatma_channel',
      'تذكير الختمة',
      channelDescription: 'تذكير يومي بقراءة الختمة',
      importance: Importance.high,
      priority: Priority.high,
      enableVibration: true,
    );

    await _plugin.zonedSchedule(
      100,
      'وردك اليومي من القرآن',
      'لم تقرأ ورد اليوم بعد، اقرأه الآن 📖',
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }

  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id);
  }
}

class _PrayerSchedule {
  final String name;
  final DateTime time;
  final int id;
  _PrayerSchedule({required this.name, required this.time, required this.id});
}
