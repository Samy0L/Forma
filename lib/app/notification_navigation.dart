import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/device/local_notifications.dart';
import 'router.dart';

/// Atingerile notificărilor (doar pe telefon; pe desktop și web nu există notificări).
final notificationTapsProvider = Provider<NotificationTaps>(
  (ref) => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)
      ? PluginNotificationTaps()
      : const NoNotificationTaps(),
);

/// Urmărit de aplicație (`FormaApp`): atingerea reminderului pentru poze deschide Comparatorul, și cu
/// aplicația pornită, și când notificarea a pornit-o. Notificarea pauzei n-are destinație (aplicația
/// revine unde era, adică în antrenament).
final notificationNavigationProvider = Provider<void>((ref) {
  final taps = ref.watch(notificationTapsProvider);
  void open(String? target) {
    if (target != NotificationTargets.comparator) return;
    // După cadrul curent: la pornire, routerul își alege întâi ecranul (fără plan, Bun venit).
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final router = ref.read(routerProvider);
      final current = router.routerDelegate.currentConfiguration;
      if (current.isNotEmpty && current.last.matchedLocation == AppRoutes.comparator) return;
      unawaited(router.push(AppRoutes.comparator));
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  final subscription = taps.taps.listen(open);
  ref.onDispose(subscription.cancel);
  unawaited(taps.launchTarget().then(open, onError: (Object _) {}));
});
