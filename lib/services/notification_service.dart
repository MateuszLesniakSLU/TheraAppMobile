import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'thera_channel';
  static const String _channelName = 'TheraApp Notifications';
  static const int _dailyNotifId = 1001;

  Future<void> init() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);
    await _plugin.initialize(settings);

    tz.initializeTimeZones();
  }

  Future<void> showInstant(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(_dailyNotifId, title, body, details);
  }

  Future<void> scheduleDaily(int hour, int minute) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);

    final now = DateTime.now();
    var schedule = DateTime(now.year, now.month, now.day, hour, minute);
    if (schedule.isBefore(now)) {
      schedule = schedule.add(const Duration(days: 1));
    }

    final tzSchedule = tz.TZDateTime.from(schedule, tz.local);

    await _plugin.zonedSchedule(
      _dailyNotifId,
      'TheraApp',
      'Pamiętaj, aby wypełnić dzisiejszą ankietę',
      tzSchedule,
      details,
      androidAllowWhileIdle: true,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelReminder() async {
    await _plugin.cancel(_dailyNotifId);
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}
