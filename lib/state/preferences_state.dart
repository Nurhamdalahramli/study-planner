import 'package:flutter/material.dart';

import '../storage/prefs_storage.dart';

class PreferencesState extends ChangeNotifier {
  PreferencesState({required this.storage});

  final PreferencesStorage storage;

  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;

  String _lastCourse = 'Semua';
  String get lastCourse => _lastCourse;

  bool _reminderEnabled = true;
  bool get reminderEnabled => _reminderEnabled;

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  Future<void> loadPreferences() async {
    _themeMode = await storage.getThemeMode();
    _lastCourse = await storage.getLastCourse();
    _reminderEnabled = await storage.getReminderEnabled();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await storage.setThemeMode(mode);
  }

  Future<void> setLastCourse(String course) async {
    if (_lastCourse == course) return;
    _lastCourse = course;
    notifyListeners();
    await storage.setLastCourse(course);
  }

  Future<void> setReminderEnabled(bool enabled) async {
    if (_reminderEnabled == enabled) return;
    _reminderEnabled = enabled;
    notifyListeners();
    await storage.setReminderEnabled(enabled);
  }
}
