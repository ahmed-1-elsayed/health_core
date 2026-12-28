import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

class MealReminderTime {
  const MealReminderTime(this.hour, this.minute);

  final int hour;
  final int minute;

  static DateTime nextOccurrence(DateTime now, MealReminderTime time) {
    var next = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    return next;
  }

  String get storageValue =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  static MealReminderTime parse(String? value, MealReminderTime fallback) {
    if (value == null) return fallback;
    final pieces = value.split(':');
    if (pieces.length != 2) return fallback;
    final hour = int.tryParse(pieces[0]);
    final minute = int.tryParse(pieces[1]);
    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return fallback;
    }
    return MealReminderTime(hour, minute);
  }
}

class MealReminderService {
  MealReminderService._();

  static final MealReminderService instance = MealReminderService._();
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    timezone_data.initializeTimeZones();
    final localTimezone = await FlutterTimezone.getLocalTimezone();
    timezone.setLocalLocation(timezone.getLocation(localTimezone.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _initialized = true;
  }

  Future<void> setMealReminders(
    bool enabled, {
    required List<MealReminderTime> times,
    required String title,
    required String body,
    bool requestPermission = false,
  }) async {
    await initialize();
    if (!enabled) {
      await _plugin.cancelAll();
      return;
    }
    if (requestPermission) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final allowed = await android?.requestNotificationsPermission();
      if (allowed == false) {
        throw const MealReminderPermissionException();
      }
    }
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'meal_reminders',
        title,
        channelDescription: body,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
    );
    for (var i = 0; i < times.length; i++) {
      final time = times[i];
      final next = MealReminderTime.nextOccurrence(
        timezone.TZDateTime.now(timezone.local),
        time,
      );
      final scheduled = timezone.TZDateTime.from(next, timezone.local);
      await _plugin.zonedSchedule(
        id: i + 1,
        title: title,
        body: body,
        scheduledDate: scheduled,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }
}

class MealReminderPermissionException implements Exception {
  const MealReminderPermissionException();
}
