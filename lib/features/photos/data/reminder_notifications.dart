import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/device/local_notifications.dart';

/// Textele notificării, în limba aplicației.
@immutable
class ReminderTexts {
  const ReminderTexts({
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
      other is ReminderTexts &&
      other.title == title &&
      other.body == body &&
      other.channelName == channelName &&
      other.channelDescription == channelDescription;

  @override
  int get hashCode => Object.hash(title, body, channelName, channelDescription);
}

/// Notificările reminderului pentru poze.
abstract interface class ReminderNotifications {
  /// Înlocuiește reminderele programate cu cele de la [moments] (cel mult `PhotoSchedule.count`).
  Future<void> replace(List<DateTime> moments, ReminderTexts texts);

  /// Anulează toate reminderele programate.
  Future<void> cancel();

  /// Arată notificarea pozelor chiar acum (butonul din build-urile de test, ca notificarea să
  /// poată fi verificată pe telefon fără să aștepți ziua pozelor). Nu atinge reminderele programate.
  Future<void> showNow(ReminderTexts texts);
}

/// Notificări locale prin `flutter_local_notifications`.
///
/// Momentele vin ca ora locală a telefonului (`DateTime`, cu ora de vară inclusă) și se programează
/// după momentul lor exact (în UTC), așa că nu e nevoie de numele fusului orar. Dacă utilizatorul
/// schimbă fusul orar, reminderele se refac la următoarea pornire a aplicației.
class LocalReminderNotifications implements ReminderNotifications {
  LocalReminderNotifications([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  /// Id-urile reminderelor: [firstId] … [firstId] + [slots] − 1 (celelalte notificări au alte id-uri).
  static const int firstId = 1000;
  static const int slots = 12;

  /// Id-ul notificării arătate pe loc ([showNow]), în afara reminderelor programate.
  static const int nowId = 1099;

  static const String channelId = 'photo_reminder';

  static const String androidIcon = LocalNotificationsSetup.androidIcon;

  Future<void> _initialize() => LocalNotificationsSetup.ensure(_plugin);

  @override
  Future<void> replace(List<DateTime> moments, ReminderTexts texts) async {
    await _initialize();
    await _cancelSlots();
    final details = _details(texts);
    final now = DateTime.now();
    var id = firstId;
    for (final moment in moments.take(slots)) {
      if (!moment.isAfter(now)) continue;
      await _plugin.zonedSchedule(
        id: id++,
        scheduledDate: tz.TZDateTime.from(moment, tz.UTC),
        notificationDetails: details,
        // Fără alarme exacte (permisiune specială pe Android 12+): poate întârzia câteva minute.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: texts.title,
        body: texts.body,
        payload: NotificationTargets.comparator,
      );
    }
  }

  @override
  Future<void> showNow(ReminderTexts texts) async {
    await _initialize();
    await _plugin.show(
      id: nowId,
      title: texts.title,
      body: texts.body,
      notificationDetails: _details(texts),
      payload: NotificationTargets.comparator,
    );
  }

  static NotificationDetails _details(ReminderTexts texts) => NotificationDetails(
    android: AndroidNotificationDetails(
      channelId,
      texts.channelName,
      channelDescription: texts.channelDescription,
      icon: androidIcon,
    ),
    iOS: const DarwinNotificationDetails(),
  );

  @override
  Future<void> cancel() async {
    await _initialize();
    await _cancelSlots();
  }

  Future<void> _cancelSlots() async {
    for (var id = firstId; id < firstId + slots; id++) {
      await _plugin.cancel(id: id);
    }
  }
}
