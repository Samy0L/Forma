import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/photos/data/reminder_notifications.dart';
import 'package:forma/features/photos/domain/photo_schedule.dart';
import 'package:forma/features/photos/presentation/photo_reminder_sync.dart';
import 'package:forma/features/onboarding/data/simulated_scan_camera.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/photos/data/photo_processing.dart';
import 'package:forma/features/photos/data/photo_repository.dart';
import 'package:forma/features/photos/domain/body_photo.dart';
import 'package:forma/features/photos/presentation/photo_providers.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';

/// Depozit care răspunde la citire abia după [gate] (pozele se citesc încă).
class _SlowRepository extends InMemoryPhotoRepository {
  final Completer<void> gate = Completer<void>();

  @override
  Future<List<BodyPhoto>> list() async {
    await gate.future;
    return super.list();
  }
}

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
  final jpeg = preparePhotoSync(SimulatedScanCamera.photoBytes);

  /// Planul din design a început luni, 14 decembrie 2026; azi e 18 decembrie, 09:30.
  /// [first] și apoi din [days] în [days] zile, la 09:00.
  List<DateTime> every(DateTime first, {int days = 28}) => [
    for (var k = 0; k < PhotoSchedule.count; k++) DateTime(first.year, first.month, first.day + k * days, 9),
  ];

  Future<InMemoryPhotoRepository> sessionOn(DateTime day) async {
    final repo = InMemoryPhotoRepository();
    for (final angle in PhotoAngle.values) {
      await repo.save(angle: angle, takenAt: day, image: jpeg);
    }
    return repo;
  }

  testWidgets('fără poze: de la ziua de start (luni), la 4 săptămâni, la 09:00', (tester) async {
    final services = TestServices();
    await pumpForma(tester, services: services, savedPlan: designSavedPlan());
    expect(services.reminders.scheduled, every(DateTime(2027, 1, 11)));
    expect(services.reminders.replaces, 1);
    expect(services.reminders.texts?.title, 'Ziua pozelor');
    expect(services.reminders.texts?.body, 'Fă pozele de progres: față, profil și spate, în aceeași lumină.');
    expect(services.reminders.texts?.channelName, 'Reminderul pentru poze');
  });

  testWidgets('cu poze: de la ultima sesiune, în ziua ei (duminică 6 decembrie → 3 ianuarie)', (tester) async {
    final services = TestServices();
    await pumpForma(
      tester,
      services: services,
      savedPlan: designSavedPlan(),
      photoRepository: await sessionOn(DateTime(2026, 12, 6, 9)),
    );
    expect(services.reminders.scheduled, every(DateTime(2027, 1, 3)));
  });

  testWidgets('o sesiune nouă mută reminderele de la data ei', (tester) async {
    final services = TestServices();
    final container = await pumpForma(
      tester,
      services: services,
      savedPlan: designSavedPlan(),
      photoRepository: await sessionOn(DateTime(2026, 12, 6, 9)),
    );
    await container.read(photoLibraryProvider.notifier).save(PhotoAngle.front, SimulatedScanCamera.photoBytes, designNow);
    await tester.pumpAndSettle();
    // Vineri 18 decembrie; ziua nu e aleasă, deci devine vinerea.
    expect(services.reminders.scheduled, every(DateTime(2027, 1, 15)));
  });

  testWidgets('fără plan (Bun venit) sau cu reminderul oprit: niciun reminder', (tester) async {
    final none = TestServices();
    await pumpForma(tester, services: none);
    expect(none.reminders.scheduled, isEmpty);
    expect(none.reminders.cancels, 1, reason: 'cele rămase de la un plan pierdut se anulează');

    final off = TestServices();
    await pumpForma(tester, services: off, savedPlan: designSavedPlan().copyWith(photoReminder: false));
    expect(off.reminders.scheduled, isEmpty);
    expect(off.reminders.replaces, 0);
  });

  testWidgets('la orice schimbare: intervalul, ziua, oprit, pornit, resetat', (tester) async {
    final services = TestServices();
    final container = await pumpForma(tester, services: services, savedPlan: designSavedPlan());
    final plans = container.read(savedPlanProvider.notifier);

    await plans.setPhotoSettings(photoInterval: PhotoInterval.twoWeeks);
    await tester.pumpAndSettle();
    expect(services.reminders.scheduled, every(DateTime(2026, 12, 28), days: 14));

    // Luni 28 decembrie → cea mai apropiată duminică e 27 decembrie.
    await plans.setPhotoSettings(photoDay: Weekday.sunday);
    await tester.pumpAndSettle();
    expect(services.reminders.scheduled, every(DateTime(2026, 12, 27), days: 14));

    await plans.setPhotoSettings(photoReminder: false);
    await tester.pumpAndSettle();
    expect(services.reminders.scheduled, isEmpty);

    await plans.setPhotoSettings(photoReminder: true);
    await tester.pumpAndSettle();
    expect(services.reminders.scheduled, every(DateTime(2026, 12, 27), days: 14));

    // Altă opțiune decât reminderul: nu se reprogramează nimic.
    final replaces = services.reminders.replaces;
    await plans.setPhotoSettings(photosLocalOnly: true);
    await tester.pumpAndSettle();
    expect(services.reminders.replaces, replaces);

    await plans.clear();
    await tester.pumpAndSettle();
    expect(services.reminders.scheduled, isEmpty);
  });

  testWidgets('cât pozele încă se citesc, nu se schimbă nimic; apoi se programează', (tester) async {
    final services = TestServices();
    final repo = _SlowRepository();
    await pumpForma(tester, services: services, savedPlan: designSavedPlan(), photoRepository: repo);
    expect((services.reminders.replaces, services.reminders.cancels), (0, 0));

    repo.gate.complete();
    await tester.pumpAndSettle();
    expect(services.reminders.scheduled, every(DateTime(2027, 1, 11)));
  });

  testWidgets('limba aplicației schimbă textele notificării', (tester) async {
    final services = TestServices();
    final container = await pumpForma(tester, services: services, savedPlan: designSavedPlan());
    container.read(localeProvider.notifier).set(AppLocales.en);
    await tester.pumpAndSettle();
    expect(services.reminders.texts?.title, 'Photo day');
    expect(services.reminders.texts?.channelName, 'Photo reminder');
    expect(services.reminders.scheduled, every(DateTime(2027, 1, 11)));
  });

  testWidgets('în ziua pozelor după 09:00, primul reminder e peste un interval', (tester) async {
    final services = TestServices();
    await pumpForma(
      tester,
      services: services,
      savedPlan: designSavedPlan(),
      photoRepository: await sessionOn(DateTime(2026, 12, 6, 9)),
      route: AppRoutes.today,
      clock: () => DateTime(2027, 1, 3, 9, 15),
    );
    expect(services.reminders.scheduled, every(DateTime(2027, 1, 31)));
  });

  group('PhotoReminderScheduler', () {
    final PhotoScheduleInputs inputs = (
      lastSession: DateTime(2026, 12, 6),
      startedOn: DateTime(2026, 12, 1),
      interval: PhotoInterval.fourWeeks,
      day: Weekday.sunday,
    );
    const texts = ReminderTexts(title: 't', body: 'b', channelName: 'c', channelDescription: 'd');

    test('o eroare a pluginului e raportată, iar următoarea cerere merge', () async {
      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      addTearDown(() => FlutterError.onError = previous);

      final notifications = _FailOnceNotifications();
      final scheduler = PhotoReminderScheduler(notifications, () => DateTime(2026, 12, 18, 9, 30));
      await scheduler.apply(inputs, texts);
      expect(errors, hasLength(1));
      expect(notifications.scheduled, isEmpty);

      await scheduler.apply(inputs, texts);
      expect(notifications.scheduled.first, DateTime(2027, 1, 3, 9));
    });

    test('cererile rulează pe rând: ultima câștigă', () async {
      final notifications = FakeReminderNotifications();
      final scheduler = PhotoReminderScheduler(notifications, () => DateTime(2026, 12, 18, 9, 30));
      unawaited(scheduler.apply(inputs, texts));
      unawaited(scheduler.apply(null, texts));
      await scheduler.apply((
        lastSession: inputs.lastSession,
        startedOn: inputs.startedOn,
        interval: PhotoInterval.twoWeeks,
        day: inputs.day,
      ), texts);
      expect(notifications.scheduled.first, DateTime(2026, 12, 20, 9));
      expect((notifications.replaces, notifications.cancels), (2, 1));
    });
  });
}
