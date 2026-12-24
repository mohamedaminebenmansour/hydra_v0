import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// « 4 saisies ne sont pas parties. Ouvrez HYDRA. » Some brands stop the
/// background work: this is the second safeguard (SYNC.md §3).
abstract interface class Reminder {
  Future<void> set(DateTime at, ReminderWords words);
  Future<void> clear();
}

class ReminderWords {
  const ReminderWords({
    required this.title,
    required this.body,
    required this.channel,
  });
  final String title;
  final String body;

  /// The name shown in the settings of Android.
  final String channel;
}

/// The next time the clock shows [hour].
DateTime nextHour(DateTime now, int hour) {
  final today = DateTime(now.year, now.month, now.day, hour);
  return today.isAfter(now)
      ? today
      : DateTime(now.year, now.month, now.day + 1, hour);
}

class PhoneReminder implements Reminder {
  static const _id = 1;
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> _open() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    _ready = true;
  }

  @override
  Future<void> set(DateTime at, ReminderWords words) async {
    await _open();
    await _plugin.zonedSchedule(
      id: _id,
      title: words.title,
      body: words.body,
      scheduledDate: tz.TZDateTime.from(at, tz.UTC),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails('waiting', words.channel),
      ),
      // An exact hour would need a permission, for a few minutes.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> clear() => _plugin.cancel(id: _id);
}
