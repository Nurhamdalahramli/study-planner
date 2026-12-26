import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class PreferencesStorage {
  Future<ThemeMode> getThemeMode();
  Future<void> setThemeMode(ThemeMode mode);

  Future<String> getLastCourse();
  Future<void> setLastCourse(String course);

  Future<bool> getReminderEnabled();
  Future<void> setReminderEnabled(bool enabled);
}

class SharedPrefsStorage implements PreferencesStorage {
  static const _keyThemeMode = 'study_planner_theme_mode';
  static const _keyLastCourse = 'study_planner_last_course';
  static const _keyReminderEnabled = 'study_planner_reminder_enabled';

  @override
  Future<ThemeMode> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_keyThemeMode);
    switch (value) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }

  @override
  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    final value = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_keyThemeMode, value);
  }

  @override
  Future<String> getLastCourse() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLastCourse) ?? 'Semua';
  }

  @override
  Future<void> setLastCourse(String course) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastCourse, course);
  }

  @override
  Future<bool> getReminderEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyReminderEnabled) ?? true;
  }

  @override
  Future<void> setReminderEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyReminderEnabled, enabled);
  }
}
