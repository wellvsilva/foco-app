import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/timer_controller.dart';
import 'screens/app_shell.dart';
import 'services/ad_service.dart';
import 'services/app_settings.dart';
import 'services/notification_service.dart';
import 'services/stats_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settings = AppSettings();
  await settings.load();

  final stats = StatsService();
  await stats.load();

  final notifications = NotificationService();
  await notifications.init();

  final ads = AdService();
  unawaited(ads.initialize());

  runApp(FocoApp(
    settings: settings,
    stats: stats,
    notifications: notifications,
    ads: ads,
  ));
}

class FocoApp extends StatelessWidget {
  const FocoApp({
    super.key,
    required this.settings,
    required this.stats,
    required this.notifications,
    required this.ads,
  });

  final AppSettings settings;
  final StatsService stats;
  final NotificationService notifications;
  final AdService ads;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppSettings>.value(value: settings),
        ChangeNotifierProvider<StatsService>.value(value: stats),
        ChangeNotifierProvider<AdService>.value(value: ads),
        ChangeNotifierProvider<TimerController>(
          create: (_) => TimerController(
            settings: settings,
            stats: stats,
            notifications: notifications,
            ads: ads,
          ),
        ),
      ],
      child: Consumer<AppSettings>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'Foco',
            themeMode: settings.themeMode,
            theme: ThemeData(
              colorSchemeSeed: Colors.teal,
              brightness: Brightness.light,
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorSchemeSeed: Colors.teal,
              brightness: Brightness.dark,
              useMaterial3: true,
            ),
            home: const AppShell(),
          );
        },
      ),
    );
  }
}
