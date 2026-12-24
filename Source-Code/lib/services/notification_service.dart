import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

abstract class DailyWordScheduler {
  Future<bool> enable();
  Future<void> disable();
}

class LocalDailyWordScheduler implements DailyWordScheduler {
  LocalDailyWordScheduler({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _notificationId = 1001;
  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<bool> _initialize() async {
    if (_initialized) return true;
    if (kIsWeb || Platform.isAndroid || Platform.isIOS || Platform.isMacOS) {
      final android = Platform.isAndroid
          ? const AndroidInitializationSettings('@mipmap/ic_launcher')
          : null;
      final darwin = Platform.isIOS || Platform.isMacOS
          ? const DarwinInitializationSettings()
          : null;
      final ok = await _plugin.initialize(
        settings: InitializationSettings(
          android: android,
          iOS: darwin,
          macOS: darwin,
        ),
      );
      if (ok != true) return false;
      if (Platform.isAndroid) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      } else if (Platform.isIOS) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true);
      }
      _setDeviceTimeZone();
    }
    _initialized = true;
    return true;
  }

  void _setDeviceTimeZone() {
    final offset = DateTime.now().timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final abbreviation =
        'UTC$sign${offset.inHours.abs().toString().padLeft(2, '0')}';
    tz.setLocalLocation(
      tz.Location(
        abbreviation,
        [tz.minTime],
        [0],
        [
          tz.TimeZone(
            offset,
            isDst: false,
            abbreviation: abbreviation,
          ),
        ],
      ),
    );
  }

  @override
  Future<bool> enable() async {
    try {
      if (!await _initialize()) return false;
      await _plugin.cancel(id: _notificationId);
      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        9,
      );
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'wordiva_daily_word',
          'Word of the Day',
          channelDescription: 'Daily English vocabulary reminder from Wordiva',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
      );
      await _plugin.zonedSchedule(
        id: _notificationId,
        title: 'Your Word of the Day is ready',
        body: 'Open Wordiva to discover a new English word and grow your vocabulary.',
        scheduledDate: scheduled,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      return true;
    } catch (e) {
      debugPrint('Wordiva notification scheduling failed: $e');
      return false;
    }
  }

  @override
  Future<void> disable() async {
    try {
      await _plugin.cancel(id: _notificationId);
    } catch (e) {
      debugPrint('Wordiva notification cancel failed: $e');
    }
  }
}
