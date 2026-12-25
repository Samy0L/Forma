import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Destinațiile notificărilor (`payload`), urmate de aplicație la atingere.
abstract final class NotificationTargets {
  /// Reminderul pozelor: Comparatorul.
  static const String comparator = 'comparator';
}

/// Inițializarea comună a `flutter_local_notifications` (reminderul pozelor, pauza dintre serii).
abstract final class LocalNotificationsSetup {
  /// Iconița din bara de stare (`res/drawable-*/ic_stat_forma.png`): silueta Forma, albă pe transparent,
  /// din `design/iconita/android-monochrome.svg` (`npm run icons`).
  static const String androidIcon = 'ic_stat_forma';

  static final Expando<Future<bool?>> _ready = Expando();

  /// Destinațiile notificărilor atinse cât rulează aplicația (și în fundal).
  static final StreamController<String> _taps = StreamController.broadcast();
  static Stream<String> get taps => _taps.stream;

  static void _onResponse(NotificationResponse response) {
    if (response.payload case final target? when target.isNotEmpty) _taps.add(target);
  }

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
      onDidReceiveNotificationResponse: _onResponse,
    );
    try {
      await ready;
    } on Object {
      _ready[plugin] = null;
      rethrow;
    }
  }
}

/// Atingerile notificărilor: cu aplicația pornită ([taps]) și cea care a pornit aplicația
/// ([launchTarget]).
abstract interface class NotificationTaps {
  Stream<String> get taps;

  /// Destinația notificării care a pornit aplicația; `null` dacă a pornit altfel.
  Future<String?> launchTarget();
}

class PluginNotificationTaps implements NotificationTaps {
  PluginNotificationTaps([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  @override
  Stream<String> get taps => LocalNotificationsSetup.taps;

  @override
  Future<String?> launchTarget() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }
}

/// Fără notificări (desktop, web).
class NoNotificationTaps implements NotificationTaps {
  const NoNotificationTaps();

  @override
  Stream<String> get taps => const Stream.empty();

  @override
  Future<String?> launchTarget() async => null;
}
