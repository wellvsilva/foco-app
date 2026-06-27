import 'dart:async';

import 'package:flutter/material.dart';

import '../services/ad_service.dart';
import '../services/app_settings.dart';
import '../services/notification_service.dart';
import '../services/stats_service.dart';

enum TimerPhase { focus, breakTime }

class TimerController extends ChangeNotifier {
  TimerController({
    required this.settings,
    required this.stats,
    required this.notifications,
    required this.ads,
  }) {
    _resetRemaining();
  }

  final AppSettings settings;
  final StatsService stats;
  final NotificationService notifications;
  final AdService ads;

  TimerPhase phase = TimerPhase.focus;
  bool isRunning = false;
  Duration remaining = Duration.zero;

  Timer? _ticker;

  void _resetRemaining() {
    final minutes =
        phase == TimerPhase.focus ? settings.focusMinutes : settings.breakMinutes;
    remaining = Duration(minutes: minutes);
  }

  void start() {
    if (isRunning) return;
    isRunning = true;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    notifyListeners();
  }

  void pause() {
    isRunning = false;
    _ticker?.cancel();
    notifyListeners();
  }

  void reset() {
    pause();
    _resetRemaining();
    notifyListeners();
  }

  void skip() {
    _completePhase();
  }

  void _tick() {
    if (remaining.inSeconds <= 1) {
      _completePhase();
      return;
    }
    remaining -= const Duration(seconds: 1);
    notifyListeners();
  }

  void _completePhase() {
    pause();
    final wasFocus = phase == TimerPhase.focus;
    if (wasFocus) {
      stats.recordCompletedSession();
      notifications.showPhaseComplete(
        title: 'Sessão de foco concluída!',
        body: 'Hora de uma pausa de ${settings.breakMinutes} min.',
      );
      if (stats.sessionsToday % 2 == 0) {
        ads.showInterstitialIfReady();
      }
      phase = TimerPhase.breakTime;
    } else {
      notifications.showPhaseComplete(
        title: 'Pausa concluída',
        body: 'Pronto para mais uma sessão de foco?',
      );
      phase = TimerPhase.focus;
    }
    _resetRemaining();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
