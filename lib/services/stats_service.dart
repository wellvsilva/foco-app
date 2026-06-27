import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StatsService extends ChangeNotifier {
  static const _keyDailyCounts = 'daily_session_counts';
  static const _keyStreak = 'streak_days';
  static const _keyLastCompletedDate = 'last_completed_date';

  late SharedPreferences _prefs;

  Map<String, int> _dailyCounts = {};
  int streak = 0;
  String? _lastCompletedDate;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs.getString(_keyDailyCounts);
    if (raw != null) {
      _dailyCounts = Map<String, int>.from(jsonDecode(raw) as Map);
    }
    streak = _prefs.getInt(_keyStreak) ?? 0;
    _lastCompletedDate = _prefs.getString(_keyLastCompletedDate);
    notifyListeners();
  }

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  int get sessionsToday => _dailyCounts[_dateKey(DateTime.now())] ?? 0;

  int get sessionsLast7Days {
    final now = DateTime.now();
    var total = 0;
    for (var i = 0; i < 7; i++) {
      total += _dailyCounts[_dateKey(now.subtract(Duration(days: i)))] ?? 0;
    }
    return total;
  }

  Future<void> recordCompletedSession() async {
    final today = DateTime.now();
    final todayKey = _dateKey(today);
    final yesterdayKey = _dateKey(today.subtract(const Duration(days: 1)));

    _dailyCounts[todayKey] = (_dailyCounts[todayKey] ?? 0) + 1;

    if (_lastCompletedDate == todayKey) {
      // já contou o streak de hoje
    } else if (_lastCompletedDate == yesterdayKey) {
      streak += 1;
    } else {
      streak = 1;
    }
    _lastCompletedDate = todayKey;

    await _prefs.setString(_keyDailyCounts, jsonEncode(_dailyCounts));
    await _prefs.setInt(_keyStreak, streak);
    await _prefs.setString(_keyLastCompletedDate, _lastCompletedDate!);

    notifyListeners();
  }
}
