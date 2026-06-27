import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  static const _keyFocusMinutes = 'focus_minutes';
  static const _keyBreakMinutes = 'break_minutes';
  static const _keyThemeMode = 'theme_mode';

  int focusMinutes = 25;
  int breakMinutes = 5;
  ThemeMode themeMode = ThemeMode.system;

  late SharedPreferences _prefs;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    focusMinutes = _prefs.getInt(_keyFocusMinutes) ?? 25;
    breakMinutes = _prefs.getInt(_keyBreakMinutes) ?? 5;
    final themeIndex = _prefs.getInt(_keyThemeMode);
    if (themeIndex != null) {
      themeMode = ThemeMode.values[themeIndex];
    }
    notifyListeners();
  }

  Future<void> setFocusMinutes(int minutes) async {
    focusMinutes = minutes;
    await _prefs.setInt(_keyFocusMinutes, minutes);
    notifyListeners();
  }

  Future<void> setBreakMinutes(int minutes) async {
    breakMinutes = minutes;
    await _prefs.setInt(_keyBreakMinutes, minutes);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await _prefs.setInt(_keyThemeMode, mode.index);
    notifyListeners();
  }
}
