import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Inițializarea comună a `flutter_local_notifications` (reminderul pozelor, pauza dintre serii).
abstract final class LocalNotificationsSetup {
  /// Iconița din bara de stare (`res/drawable/ic_stat_reminder.xml`, clopoțelul din Comparator).
  static const String androidIcon = 'ic_stat_reminder';

  static final Expando<Future<bool?>> _ready = Expando();

  /// O singură dată pentru fiecare [plugin]; după o eroare se reîncearcă la următorul apel.
  static Future<void> ensure(FlutterLocalNotificationsPlugin plugin) async {
    final ready = _ready[plugin] ??= plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(androidIcon),
        // Permisiunea se cere separat, după explicația din aplicație (DESIGN.md §6).
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    try {
      await ready;
    } on Object {
      _ready[plugin] = null;
      rethrow;
    }
  }
}
