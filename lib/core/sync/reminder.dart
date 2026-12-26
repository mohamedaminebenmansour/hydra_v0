import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// « 4 saisies ne sont pas parties. Ouvrez HYDRA. » Some brands stop the
/// background work: this is the second safeguard (SYNC.md §3).
///
/// The second message, « le bureau a répondu », exists only for who said yes
/// (T184).
abstract interface class Reminder {
  Future<void> set(DateTime at, ReminderWords words);
  Future<void> clear();

  /// Asks the permission of Android. False: refused, now or before.
  Future<bool> allowed();

  /// [at] null: now.
  Future<void> news(DateTime? at, ReminderWords words);
  Future<void> clearNews();

  /// [onNews] when the person touches the news, also when it opened the app.
  Future<void> listen(void Function() onNews);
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
  static const _newsId = 2;
  static const _news = 'news';
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  void Function() _onNews = () {};

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> _open() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (touched) {
        if (touched.payload == _news) _onNews();
      },
    );
    _ready = true;
  }

  @override
  Future<void> set(DateTime at, ReminderWords words) async {
    await _open();
    await _android?.requestNotificationsPermission();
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

  @override
  Future<bool> allowed() async {
    await _open();
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> news(DateTime? at, ReminderWords words) async {
    await _open();
    final how = NotificationDetails(
      android: AndroidNotificationDetails(_news, words.channel),
    );
    if (at == null) {
      return _plugin.show(
        id: _newsId,
        title: words.title,
        body: words.body,
        notificationDetails: how,
        payload: _news,
      );
    }
    await _plugin.zonedSchedule(
      id: _newsId,
      title: words.title,
      body: words.body,
      scheduledDate: tz.TZDateTime.from(at, tz.UTC),
      notificationDetails: how,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: _news,
    );
  }

  @override
  Future<void> clearNews() => _plugin.cancel(id: _newsId);

  @override
  Future<void> listen(void Function() onNews) async {
    _onNews = onNews;
    await _open();
    final opened = await _plugin.getNotificationAppLaunchDetails();
    if ((opened?.didNotificationLaunchApp ?? false) &&
        opened?.notificationResponse?.payload == _news) {
      onNews();
    }
  }
}
