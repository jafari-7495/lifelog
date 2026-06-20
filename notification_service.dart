import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static NotificationService? _instance;
  static NotificationService get instance =>
      _instance ??= NotificationService._();
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  // ── Init ─────────────────────────────────────────────────────────────────────

  Future<void> init() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Tehran'));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _initialized = true;
  }

  void _onNotificationTap(NotificationResponse response) {
    // می‌تونیم اینجا navigate کنیم
  }

  Future<bool> requestPermission() async {
    final result = await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    return result ?? false;
  }

  // ── یادآوری روزانه ───────────────────────────────────────────────────────────

  /// هر شب ساعت ۹ یادآوری ثبت خاطره
  Future<void> scheduleDailyMemoryReminder() async {
    await _plugin.zonedSchedule(
      1,
      '📖 وقت ثبت خاطره',
      'امروز چه اتفاقی افتاد؟ یه خاطره ثبت کن!',
      _nextInstanceOf(21, 0), // ساعت ۲۱:۰۰
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_memory',
          'یادآوری روزانه',
          channelDescription: 'یادآوری برای ثبت خاطره',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// هر صبح ساعت ۸ «این روز در گذشته»
  Future<void> scheduleOnThisDayReminder(String? memoryText) async {
    if (memoryText == null) return;
    await _plugin.zonedSchedule(
      2,
      '🌟 این روز، یک سال پیش',
      memoryText.length > 60
          ? '${memoryText.substring(0, 60)}...'
          : memoryText,
      _nextInstanceOf(8, 0), // ساعت ۸:۰۰
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'on_this_day',
          'این روز در گذشته',
          channelDescription: 'خاطرات همین روز سال پیش',
          importance: Importance.defaultImportance,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// یادآوری برای یه task خاص
  Future<void> scheduleTaskReminder({
    required int id,
    required String taskTitle,
    required DateTime reminderTime,
  }) async {
    await _plugin.zonedSchedule(
      id,
      '✅ یادآوری کار',
      taskTitle,
      tz.TZDateTime.from(reminderTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_reminder',
          'یادآوری وظیفه',
          channelDescription: 'یادآوری برای انجام کار',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  Future<void> cancel(int id) async {
    await _plugin.cancel(id);
  }

  tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  // ── راه‌اندازی اولیه همه نوتیف‌ها ────────────────────────────────────────────

  Future<void> setupAll({String? onThisDayText}) async {
    await cancelAll();
    await scheduleDailyMemoryReminder();
    await scheduleOnThisDayReminder(onThisDayText);
  }
}
