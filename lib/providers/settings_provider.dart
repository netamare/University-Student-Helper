import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/hive_service.dart';

class SettingsProvider extends ChangeNotifier {
  static const _themeKey = 'themeMode';
  static const _languageKey = 'languageCode';

  ThemeMode _themeMode = ThemeMode.system;
  Locale _locale = const Locale('en');
  bool _classes = true;
  bool _assignments = true;
  bool _exams = true;
  bool _dailyStudy = false;

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  bool get classReminders => _classes;
  bool get assignmentReminders => _assignments;
  bool get examReminders => _exams;
  bool get dailyStudyReminders => _dailyStudy;
  bool get notificationsEnabled => _classes || _assignments || _exams || _dailyStudy;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _themeMode = _themeFromName(prefs.getString(_themeKey));
    _locale = Locale(prefs.getString(_languageKey) ?? 'en');

    final box = HiveService.box(HiveService.settingsBox);
    _classes = box.get('classReminders', defaultValue: true) as bool;
    _assignments = box.get('assignmentReminders', defaultValue: true) as bool;
    _exams = box.get('examReminders', defaultValue: true) as bool;
    _dailyStudy = box.get('dailyStudyReminders', defaultValue: false) as bool;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, locale.languageCode);
    notifyListeners();
  }

  Future<void> setClassReminders(bool value) => _setNotification('classReminders', value);
  Future<void> setAssignmentReminders(bool value) => _setNotification('assignmentReminders', value);
  Future<void> setExamReminders(bool value) => _setNotification('examReminders', value);
  Future<void> setDailyStudyReminders(bool value) => _setNotification('dailyStudyReminders', value);

  Future<void> _setNotification(String key, bool value) async {
    switch (key) {
      case 'classReminders':
        _classes = value;
      case 'assignmentReminders':
        _assignments = value;
      case 'examReminders':
        _exams = value;
      case 'dailyStudyReminders':
        _dailyStudy = value;
    }
    await HiveService.box(HiveService.settingsBox).put(key, value);
    notifyListeners();
  }

  ThemeMode _themeFromName(String? name) {
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => ThemeMode.system,
    );
  }
}
