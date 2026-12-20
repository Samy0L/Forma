import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/photos/data/reminder_notifications.dart';
import 'package:forma/features/photos/domain/monthly_reminder.dart';
import 'package:forma/features/photos/presentation/monthly_reminder_sync.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';

/// Notificări care eșuează o dată (pluginul nu răspunde), apoi merg.
class _FailOnceNotifications extends FakeReminderNotifications {
  bool failed = false;

  @override
  Future<void> replace(List<DateTime> moments, ReminderTexts texts) async {
    if (!failed) {
      failed = true;
      throw StateError('plugin indisponibil');
    }
    await super.replace(moments, texts);
  }
}

void main() {
  /// Reminderele din 18 decembrie 2026, 09:30 (ziua din design), la ora dată.
  List<DateTime> fromDesignDay([ReminderTime time = ReminderTime.standard]) => [
    for (var month = 1; month <= 12; month++) DateTime(2027, month, 1, time.hour, time.minute),
  ];

  testWidgets('la pornire, cu planul salvat: următoarele 12 reminderuri, de la 1 ianuarie, 09:00', (tester) async {
    final services = TestServices();
    await pumpForma(tester, services: services, savedPlan: designSavedPlan());
    expect(services.reminders.scheduled, fromDesignDay());
    expect(services.reminders.replaces, 1);
    expect(services.reminders.texts?.title, 'Pozele lunare');
    expect(services.reminders.texts?.body, 'Azi e ziua pozelor: față, profil și spate, în aceeași lumină.');
    expect(services.reminders.texts?.channelName, 'Reminderul pentru poze');
  });

  testWidgets('fără plan (Bun venit) sau cu reminderul oprit: niciun reminder', (tester) async {
    final none = TestServices();
    await pumpForma(tester, services: none);
    expect(none.reminders.scheduled, isEmpty);
    expect(none.reminders.cancels, 1, reason: 'cele rămase de la un plan pierdut se anulează');

    final off = TestServices();
    await pumpForma(tester, services: off, savedPlan: designSavedPlan().copyWith(monthlyReminder: false));
    expect(off.reminders.scheduled, isEmpty);
    expect(off.reminders.replaces, 0);
  });

  testWidgets('la orice schimbare: ora nouă, oprit, pornit, resetat', (tester) async {
    final services = TestServices();
    final container = await pumpForma(tester, services: services, savedPlan: designSavedPlan());
    final plans = container.read(savedPlanProvider.notifier);

    await plans.setPhotoSettings(reminderTime: const ReminderTime(20, 30));
    await tester.pumpAndSettle();
    expect(services.reminders.scheduled, fromDesignDay(const ReminderTime(20, 30)));

    await plans.setPhotoSettings(monthlyReminder: false);
    await tester.pumpAndSettle();
    expect(services.reminders.scheduled, isEmpty);

    await plans.setPhotoSettings(monthlyReminder: true);
    await tester.pumpAndSettle();
    expect(services.reminders.scheduled, fromDesignDay(const ReminderTime(20, 30)));

    // Altă opțiune decât reminderul: nu se reprogramează nimic.
    final replaces = services.reminders.replaces;
    await plans.setPhotoSettings(photosLocalOnly: true);
    await tester.pumpAndSettle();
    expect(services.reminders.replaces, replaces);

    await plans.clear();
    await tester.pumpAndSettle();
    expect(services.reminders.scheduled, isEmpty);
  });

  testWidgets('limba aplicației schimbă textele notificării', (tester) async {
    final services = TestServices();
    final container = await pumpForma(tester, services: services, savedPlan: designSavedPlan());
    container.read(localeProvider.notifier).set(AppLocales.en);
    await tester.pumpAndSettle();
    expect(services.reminders.texts?.title, 'Monthly photos');
    expect(services.reminders.texts?.channelName, 'Photo reminder');
    expect(services.reminders.scheduled, fromDesignDay());
  });

  testWidgets('pe 1 ale lunii după 09:00, primul reminder e luna viitoare', (tester) async {
    final services = TestServices();
    await pumpForma(
      tester,
      services: services,
      savedPlan: designSavedPlan(),
      route: AppRoutes.today,
      clock: () => DateTime(2027, 1, 1, 9, 15),
    );
    expect(services.reminders.scheduled.first, DateTime(2027, 2, 1, 9));
    expect(services.reminders.scheduled.last, DateTime(2028, 1, 1, 9));
  });

  group('MonthlyReminderScheduler', () {
    test('o eroare a pluginului e raportată, iar următoarea cerere merge', () async {
      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      addTearDown(() => FlutterError.onError = previous);

      final notifications = _FailOnceNotifications();
      final scheduler = MonthlyReminderScheduler(notifications, () => DateTime(2026, 12, 18, 9, 30));
      const texts = ReminderTexts(title: 't', body: 'b', channelName: 'c', channelDescription: 'd');
      await scheduler.apply(ReminderTime.standard, texts);
      expect(errors, hasLength(1));
      expect(notifications.scheduled, isEmpty);

      await scheduler.apply(ReminderTime.standard, texts);
      expect(notifications.scheduled.first, DateTime(2027, 1, 1, 9));
    });

    test('cererile rulează pe rând: ultima câștigă', () async {
      final notifications = FakeReminderNotifications();
      final scheduler = MonthlyReminderScheduler(notifications, () => DateTime(2026, 12, 18, 9, 30));
      const texts = ReminderTexts(title: 't', body: 'b', channelName: 'c', channelDescription: 'd');
      unawaited(scheduler.apply(ReminderTime.standard, texts));
      unawaited(scheduler.apply(null, texts));
      await scheduler.apply(const ReminderTime(7, 0), texts);
      expect(notifications.scheduled.first, DateTime(2027, 1, 1, 7));
      expect((notifications.replaces, notifications.cancels), (2, 1));
    });
  });
}
