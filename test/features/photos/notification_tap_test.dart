import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/device/local_notifications.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';

String _path(ProviderContainer container) =>
    container.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation;

void main() {
  testWidgets('atingerea reminderului pentru poze, cu aplicația pornită: Comparatorul', (tester) async {
    final services = TestServices();
    final container = await pumpForma(tester, savedPlan: designSavedPlan(), services: services);
    expect(_path(container), AppRoutes.today);

    services.notificationTaps.tap(NotificationTargets.comparator);
    await tester.pumpAndSettle();
    expect(_path(container), AppRoutes.comparator);

    // A doua atingere nu deschide încă un Comparator peste el.
    services.notificationTaps.tap(NotificationTargets.comparator);
    await tester.pumpAndSettle();
    expect(_path(container), AppRoutes.comparator);
    container.read(routerProvider).pop();
    await tester.pumpAndSettle();
    expect(_path(container), AppRoutes.today);
  });

  testWidgets('aplicația pornită din reminder: Comparatorul, peste Azi', (tester) async {
    final services = TestServices()..notificationTaps.launch = NotificationTargets.comparator;
    final container = await pumpForma(tester, savedPlan: designSavedPlan(), services: services);
    await tester.pumpAndSettle();
    expect(_path(container), AppRoutes.comparator);
    container.read(routerProvider).pop();
    await tester.pumpAndSettle();
    expect(_path(container), AppRoutes.today);
  });

  testWidgets('altă destinație sau fără destinație: aplicația rămâne unde e', (tester) async {
    final services = TestServices()..notificationTaps.launch = 'altceva';
    final container = await pumpForma(tester, savedPlan: designSavedPlan(), services: services);
    services.notificationTaps.tap('');
    await tester.pumpAndSettle();
    expect(_path(container), AppRoutes.today);
  });

  testWidgets('fără plan: pornirea din reminder duce unde duce routerul (Bun venit)', (tester) async {
    final services = TestServices()..notificationTaps.launch = NotificationTargets.comparator;
    final container = await pumpForma(tester, services: services);
    await tester.pumpAndSettle();
    expect(_path(container), isNot(AppRoutes.comparator));
  });
}
