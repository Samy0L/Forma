import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

/// Starea permisiunii de notificări.
enum NotificationAccess {
  granted,

  /// Încă nu a fost cerută (se poate cere).
  askable,

  /// Refuzată sau oprită din setări: se poate porni doar din Setări.
  blocked,
}

/// Permisiunea de notificări. Aplicația explică întâi la ce folosesc, apoi cere dialogul
/// sistemului (DESIGN.md §6).
abstract interface class NotificationPermission {
  Future<NotificationAccess> check();
  Future<NotificationAccess> request();

  /// Deschide setările aplicației. `false` dacă nu s-a putut.
  Future<bool> openSettings();
}

/// Prin `permission_handler`: pe Android 13+ `POST_NOTIFICATIONS`, pe versiunile mai vechi
/// starea notificărilor aplicației; pe iOS autorizarea `UNUserNotificationCenter`.
class DeviceNotificationPermission implements NotificationPermission {
  const DeviceNotificationPermission();

  static NotificationAccess _map(PermissionStatus status) {
    if (status.isGranted || status.isLimited || status.isProvisional) return NotificationAccess.granted;
    if (status.isPermanentlyDenied || status.isRestricted) return NotificationAccess.blocked;
    return NotificationAccess.askable;
  }

  @override
  Future<NotificationAccess> check() async => _map(await Permission.notification.status);

  @override
  Future<NotificationAccess> request() async => _map(await Permission.notification.request());

  @override
  Future<bool> openSettings() => openAppSettings();
}

final notificationPermissionProvider = Provider<NotificationPermission>((ref) => const DeviceNotificationPermission());

/// Permisiunea de notificări, verificată din nou la fiecare revenire în aplicație (de ex. din Setări).
class NotificationAccessController extends AsyncNotifier<NotificationAccess> {
  /// Dialogul sistemului a fost cerut deja: dacă tot nu e permisă, nu mai apare (pe iOS niciodată,
  /// pe Android după al doilea refuz), deci butonul duce în Setări.
  bool _asked = false;

  @override
  Future<NotificationAccess> build() async {
    final lifecycle = AppLifecycleListener(onResume: () => unawaited(refresh()));
    ref.onDispose(lifecycle.dispose);
    return _check();
  }

  NotificationPermission get _permission => ref.read(notificationPermissionProvider);

  NotificationAccess _afterAsking(NotificationAccess access) =>
      _asked && access == NotificationAccess.askable ? NotificationAccess.blocked : access;

  Future<NotificationAccess> _check() async => _afterAsking(await _permission.check());

  Future<void> refresh() async {
    final next = await AsyncValue.guard(_check);
    if (ref.mounted) state = next;
  }

  /// Dialogul sistemului (după explicația din aplicație).
  Future<NotificationAccess> request() async {
    _asked = true;
    final access = _afterAsking(await _permission.request());
    if (ref.mounted) state = AsyncData(access);
    return access;
  }

  /// Cere dialogul doar dacă încă se poate cere (după un gest explicit, ex. pornirea reminderului).
  Future<void> requestIfAskable() async {
    final NotificationAccess current;
    try {
      current = await future;
    } on Object {
      return;
    }
    if (current == NotificationAccess.askable) await request();
  }

  Future<bool> openSettings() => _permission.openSettings();
}

final notificationAccessProvider = AsyncNotifierProvider<NotificationAccessController, NotificationAccess>(
  NotificationAccessController.new,
);
