import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/device/local_notifications.dart';

/// Textele notificării de la finalul pauzei, în limba aplicației.
@immutable
class RestNotificationTexts {
  const RestNotificationTexts({
    required this.title,
    required this.body,
    required this.channelName,
    required this.channelDescription,
  });

  final String title;
  final String body;

  /// Canalul de notificări din setările Android ale aplicației.
  final String channelName;
  final String channelDescription;

  @override
  bool operator ==(Object other) =>
      other is RestNotificationTexts &&
      other.title == title &&
      other.body == body &&
      other.channelName == channelName &&
      other.channelDescription == channelDescription;

  @override
  int get hashCode => Object.hash(title, body, channelName, channelDescription);
}

/// Notificarea „Pauza s-a terminat”, pentru când aplicația nu e în prim-plan.
abstract interface class RestNotifications {
  /// Programează notificarea la [at], în locul celei programate deja.
  Future<void> schedule(DateTime at, RestNotificationTexts texts);

  /// Anulează notificarea programată (sau arătată deja).
  Future<void> cancel();
}

/// Prin `flutter_local_notifications`, programată normal: fără permisiunea de alarme exacte
/// (Android 12+), deci poate întârzia puțin, mai ales cu telefonul în repaus.
class LocalRestNotifications implements RestNotifications {
  LocalRestNotifications([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  /// În afara id-urilor reminderului pentru poze (1000–1099).
  static const int id = 2000;
  static const String channelId = 'rest_timer';

  @override
  Future<void> schedule(DateTime at, RestNotificationTexts texts) async {
    await LocalNotificationsSetup.ensure(_plugin);
    await _plugin.zonedSchedule(
      id: id,
      scheduledDate: tz.TZDateTime.from(at, tz.UTC),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          texts.channelName,
          channelDescription: texts.channelDescription,
          icon: LocalNotificationsSetup.androidIcon,
          // Apare peste ecran, ca să o vezi și cu telefonul în mână, în altă aplicație.
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: texts.title,
      body: texts.body,
    );
  }

  @override
  Future<void> cancel() async {
    await LocalNotificationsSetup.ensure(_plugin);
    await _plugin.cancel(id: id);
  }
}
