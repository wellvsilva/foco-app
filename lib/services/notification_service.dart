import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  static const _channelId = 'foco_timer_channel';

  Future<void> init() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings: settings);

    const channel = AndroidNotificationChannel(
      _channelId,
      'Foco - Timer',
      description: 'Avisos de fim de ciclo de foco/pausa',
      importance: Importance.high,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> showPhaseComplete(
      {required String title, required String body}) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      'Foco - Timer',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(id: 0, title: title, body: body, notificationDetails: details);
  }
}
