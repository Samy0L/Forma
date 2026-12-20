import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/device/notification_permission.dart';

import '../support/app_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ProviderContainer containerWith(FakeNotificationPermission permission) {
    final container = ProviderContainer(overrides: [notificationPermissionProvider.overrideWithValue(permission)]);
    addTearDown(container.dispose);
    return container;
  }

  test('starea vine din sistem', () async {
    for (final access in NotificationAccess.values) {
      final c = containerWith(FakeNotificationPermission(status: access));
      expect(await c.read(notificationAccessProvider.future), access);
    }
  });

  test('refuzată după dialog: rămâne „blocată” (butonul duce în Setări), chiar dacă sistemul zice că se mai poate cere',
      () async {
    final permission = FakeNotificationPermission(
      status: NotificationAccess.askable,
      afterRequest: NotificationAccess.askable,
    );
    final c = containerWith(permission);
    expect(await c.read(notificationAccessProvider.future), NotificationAccess.askable);
    expect(await c.read(notificationAccessProvider.notifier).request(), NotificationAccess.blocked);
    expect(c.read(notificationAccessProvider).value, NotificationAccess.blocked);
    await c.read(notificationAccessProvider.notifier).refresh();
    expect(c.read(notificationAccessProvider).value, NotificationAccess.blocked);
    expect(permission.requests, 1);
  });

  test('la revenirea în aplicație (din Setări) se verifică din nou', () async {
    final permission = FakeNotificationPermission(status: NotificationAccess.blocked);
    final c = containerWith(permission);
    expect(await c.read(notificationAccessProvider.future), NotificationAccess.blocked);

    permission.status = NotificationAccess.granted;
    final binding = TestWidgetsFlutterBinding.instance;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await Future<void>.delayed(Duration.zero);
    expect(c.read(notificationAccessProvider).value, NotificationAccess.granted);
  });

  test('requestIfAskable cere doar dacă dialogul n-a fost cerut încă', () async {
    final granted = FakeNotificationPermission();
    await containerWith(granted).read(notificationAccessProvider.notifier).requestIfAskable();
    expect(granted.requests, 0);

    final blocked = FakeNotificationPermission(status: NotificationAccess.blocked);
    await containerWith(blocked).read(notificationAccessProvider.notifier).requestIfAskable();
    expect(blocked.requests, 0);

    final askable = FakeNotificationPermission(status: NotificationAccess.askable);
    final c = containerWith(askable);
    await c.read(notificationAccessProvider.notifier).requestIfAskable();
    expect(askable.requests, 1);
    expect(c.read(notificationAccessProvider).value, NotificationAccess.granted);
  });
}
