import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static const _id = 1;
  static const _alarmChannel = MethodChannel('id.ac.kampus.pencatat_tidur/alarm');

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  Future<void> _init() async {
    if (_ready) return;
    tz_data.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: darwin,
        macOS: darwin,
      ),
    );
    _ready = true;
  }

  Future<bool> _requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final mac = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    final granted =
        await android?.requestNotificationsPermission() ??
        await ios?.requestPermissions(alert: true, sound: true) ??
        await mac?.requestPermissions(alert: true, sound: true);
    return granted ?? false;
  }

  /// Menjadwalkan alarm harian. [time] berformat "HH:mm".
  /// Pada Android memakai AlarmManager + layanan suara alarm native.
  /// Mengembalikan false kalau izin notifikasi ditolak.
  Future<bool> schedule(String time) async {
    if (!supported) return true;
    await _init();
    if (!await _requestPermission()) return false;

    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    if (isAndroid) {
      // Hapus jadwal notifikasi lama jika ada agar tidak bentrok.
      await _plugin.cancel(id: _id);
      await _alarmChannel.invokeMethod<bool>('schedule', {
        'hour': hour,
        'minute': minute,
      });
      return true;
    }

    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));

    await _plugin.zonedSchedule(
      id: _id,
      title: 'Pencatat Tidur',
      body: 'Waktunya tidur! 💤',
      scheduledDate: next,
      notificationDetails: const NotificationDetails(
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
        ),
        macOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
    return true;
  }

  Future<void> cancel() async {
    if (!supported) return;
    await _init();
    await _plugin.cancel(id: _id);
    if (isAndroid) {
      await _alarmChannel.invokeMethod<bool>('cancel');
    }
  }

  static Future<bool> isRinging() async {
    if (!isAndroid) return false;
    try {
      return await _alarmChannel.invokeMethod<bool>('isRinging') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<void> stopAlarm() async {
    if (!isAndroid) return;
    try {
      await _alarmChannel.invokeMethod<bool>('stopAlarm');
    } on MissingPluginException {
      // Abaikan di lingkungan test.
    }
  }

  static Future<void> testAlarm() async {
    if (!isAndroid) return;
    try {
      await _alarmChannel.invokeMethod<bool>('testAlarm');
    } on MissingPluginException {
      // Abaikan di lingkungan test.
    }
  }
}
