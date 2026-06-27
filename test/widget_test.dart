import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:foco_app/main.dart';
import 'package:foco_app/services/ad_service.dart';
import 'package:foco_app/services/app_settings.dart';
import 'package:foco_app/services/notification_service.dart';
import 'package:foco_app/services/stats_service.dart';

void main() {
  testWidgets('App mostra a tela inicial do timer', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final settings = AppSettings();
    await settings.load();
    final stats = StatsService();
    await stats.load();
    final notifications = NotificationService();
    final ads = AdService();

    await tester.pumpWidget(FocoApp(
      settings: settings,
      stats: stats,
      notifications: notifications,
      ads: ads,
    ));

    expect(find.text('Foco'), findsWidgets);
    expect(find.text('25:00'), findsOneWidget);
  });
}
