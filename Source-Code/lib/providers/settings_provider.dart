import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva/services/notification_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider({this.scheduler});

  static const _themeKey = 'wordiva_theme_mode_v2';
  static const _dailyNotifKey = 'wordiva_daily_word_notification_v1';

  final DailyWordScheduler? scheduler;
  ThemeMode _themeMode = ThemeMode.system;
  bool _dailyWordNotification = false;
  String? _notificationMessage;
  bool _loaded = false;

  ThemeMode get themeMode => _themeMode;
  bool get dailyWordNotification => _dailyWordNotification;
  String? get notificationMessage => _notificationMessage;
  bool get loaded => _loaded;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_themeKey);
    _themeMode = switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    _dailyWordNotification = prefs.getBool(_dailyNotifKey) ?? false;
    _loaded = true;
    notifyListeners();
    final scheduler = this.scheduler;
    if (_dailyWordNotification && scheduler != null) {
      await scheduler.enable();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_themeKey, value);
  }

  Future<void> setDailyWordNotification(bool value) async {
    _dailyWordNotification = value;
    _notificationMessage = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dailyNotifKey, value);
    final scheduler = this.scheduler;
    if (scheduler != null) {
      if (value) {
        final ok = await scheduler.enable();
        _notificationMessage = ok
            ? 'Daily Word reminder scheduled for 9:00 AM.'
            : 'Reminder preference saved, but this platform cannot schedule local notifications.';
      } else {
        await scheduler.disable();
        _notificationMessage = 'Daily Word reminders turned off.';
      }
      if (hasListeners) notifyListeners();
    }
  }
}
