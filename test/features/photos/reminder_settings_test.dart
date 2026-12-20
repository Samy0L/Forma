import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/device/notification_permission.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/onboarding/data/simulated_scan_camera.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/onboarding/presentation/onboarding_controller.dart';
import 'package:forma/features/photos/data/photo_authenticator.dart';
import 'package:forma/features/photos/data/photo_processing.dart';
import 'package:forma/features/photos/data/photo_repository.dart';
import 'package:forma/features/photos/domain/monthly_reminder.dart';
import 'package:forma/features/photos/presentation/photo_providers.dart';
import 'package:forma/features/plan/data/plan_repository.dart';
import 'package:forma/features/plan/domain/saved_plan.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';

final Uint8List _jpeg = preparePhotoSync(SimulatedScanCamera.photoBytes);

/// Sesiunile din 1 octombrie și 1 decembrie (față).
Future<InMemoryPhotoRepository> _twoMonths() async {
  final repo = InMemoryPhotoRepository();
  await repo.save(angle: PhotoAngle.front, takenAt: DateTime(2026, 10, 1, 9), image: _jpeg);
  await repo.save(angle: PhotoAngle.front, takenAt: DateTime(2026, 12, 1, 9), image: _jpeg);
  return repo;
}

/// Ștergerea pozelor eșuează (fișiere blocate).
class _UndeletableRepository extends InMemoryPhotoRepository {
  @override
  Future<void> deleteAll() => Future.error(const FileSystemException('blocat'));
}

const _settings = 'Setări reminder';

/// Cu spațiu nedespărțitor între zi și lună.
const _nextJanuary = 'Următoarele poze: 1\u00A0ianuarie';
const _remindAt9 = 'Îți amintim la 09:00, aceeași lumină';

Finder get _reminderSwitch => find.bySemanticsLabel(RegExp(r'^Reminder lunar\. Pe 1 ale lunii'));
Finder get _localOnlySwitch => find.bySemanticsLabel('Păstrează doar pe acest telefon. Fără copie în cloud');

Future<ProviderContainer> _open(
  WidgetTester tester, {
  TestServices? services,
  PhotoRepository? photos,
  SavedPlan? plan,
  PlanRepository? planRepository,
  DateTime? now,
}) async {
  addTearDown(() => tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed));
  return pumpForma(
    tester,
    route: AppRoutes.comparator,
    services: services,
    savedPlan: plan ?? designSavedPlan(),
    planRepository: planRepository,
    photoRepository: photos ?? await _twoMonths(),
    clock: now == null ? null : () => now,
  );
}

Future<void> _openSettings(WidgetTester tester) async {
  await tapVisible(tester, find.bySemanticsLabel(_settings));
  expect(find.text('SETĂRI REMINDER'), findsOneWidget);
}

Future<void> _closeSheet(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Închide'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  group('cardul reminderului', () {
    testWidgets('„Următoarele poze: 1 ianuarie / Îți amintim la 09:00, aceeași lumină”, cu „Setări reminder”', (
      tester,
    ) async {
      await _open(tester);
      expect(find.text(_nextJanuary), findsOneWidget);
      expect(find.text(_remindAt9), findsOneWidget);
      expect(find.bySemanticsLabel(_settings), findsOneWidget);
      expect(find.text('Pornește notificările'), findsNothing);
    });

    testWidgets('pe 1 ianuarie, următoarele poze sunt azi', (tester) async {
      await _open(tester, now: DateTime(2027, 1, 1, 8));
      expect(find.text(_nextJanuary), findsOneWidget);
    });

    testWidgets('reminderul oprit din plan: „Reminderul e oprit”', (tester) async {
      await _open(tester, plan: designSavedPlan().copyWith(monthlyReminder: false));
      expect(find.text('Reminderul e oprit'), findsOneWidget);
      expect(find.text(_remindAt9), findsNothing);
    });

    testWidgets('notificările încă necerute: „Notificări oprite” și „Pornește notificările” cere dialogul', (
      tester,
    ) async {
      final services = TestServices();
      services.notifications
        ..status = NotificationAccess.askable
        ..afterRequest = NotificationAccess.granted;
      await _open(tester, services: services);
      expect(find.text('Notificări oprite'), findsOneWidget);

      await tapVisible(tester, find.text('Pornește notificările'));
      expect(services.notifications.requests, 1);
      expect(find.text(_remindAt9), findsOneWidget);
      expect(find.text('Pornește notificările'), findsNothing);
    });

    testWidgets('refuzate: „Deschide Setările”; la revenirea din Setări cu notificările pornite, cardul se reface', (
      tester,
    ) async {
      final services = TestServices();
      services.notifications
        ..status = NotificationAccess.askable
        ..afterRequest = NotificationAccess.askable;
      await _open(tester, services: services);
      await tapVisible(tester, find.text('Pornește notificările'));
      expect(find.text('Notificări oprite'), findsOneWidget);
      expect(find.text('Pornește notificările'), findsNothing, reason: 'dialogul nu mai apare a doua oară');

      await tapVisible(tester, find.text('Deschide Setările'));
      expect(services.notifications.settingsOpened, 1);

      services.notifications.status = NotificationAccess.granted;
      for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(find.text(_remindAt9), findsOneWidget);
      expect(find.text('Deschide Setările'), findsNothing);
    });

    testWidgets('cu pozele blocate cardul nu apare', (tester) async {
      final services = TestServices();
      services.authenticator.outcome = UnlockOutcome.canceled;
      await _open(tester, services: services);
      expect(find.text('Pozele sunt blocate'), findsOneWidget);
      expect(find.textContaining('Următoarele poze'), findsNothing);
    });

    testWidgets('apare și fără poze, și cu o singură sesiune', (tester) async {
      await _open(tester, photos: InMemoryPhotoRepository());
      expect(find.text(_nextJanuary), findsOneWidget);

      final one = InMemoryPhotoRepository();
      await one.save(angle: PhotoAngle.front, takenAt: DateTime(2026, 12, 1, 9), image: _jpeg);
      await _open(tester, photos: one);
      expect(find.text(_nextJanuary), findsOneWidget);
      expect(find.text('Comparația apare după următoarele poze.'), findsOneWidget);
    });
  });

  group('Setări reminder', () {
    testWidgets('oprește reminderul: se salvează în plan și notificările se anulează', (tester) async {
      final services = TestServices();
      final plans = InMemoryPlanRepository(designSavedPlan());
      final container = await _open(tester, services: services, planRepository: plans);
      expect(services.reminders.scheduled, hasLength(12));

      await _openSettings(tester);
      await tester.tap(_reminderSwitch);
      await tester.pumpAndSettle();
      expect(container.read(savedPlanProvider)!.monthlyReminder, isFalse);
      expect((await plans.load())!.monthlyReminder, isFalse);
      expect(services.reminders.scheduled, isEmpty);
      // Ora nu se poate schimba cât reminderul e oprit.
      await tester.tap(find.bySemanticsLabel('Mai târziu cu 30 de minute'));
      await tester.pumpAndSettle();
      expect(container.read(savedPlanProvider)!.reminderTime, ReminderTime.standard);

      await _closeSheet(tester);
      expect(find.text('Reminderul e oprit'), findsOneWidget);
    });

    testWidgets('ora: din jumătate în jumătate de oră; se salvează și reminderele se refac', (tester) async {
      final services = TestServices();
      final container = await _open(tester, services: services);
      await _openSettings(tester);
      expect(find.text('09:00'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Mai târziu cu 30 de minute'));
      await tester.pumpAndSettle();
      expect(find.text('09:30'), findsOneWidget);
      expect(find.bySemanticsLabel('Reminder lunar. Pe 1 ale lunii, la 09:30'), findsOneWidget);
      expect(container.read(savedPlanProvider)!.reminderTime, const ReminderTime(9, 30));
      expect(services.reminders.scheduled.first, DateTime(2027, 1, 1, 9, 30));

      await tester.tap(find.bySemanticsLabel('Mai devreme cu 30 de minute'));
      await tester.tap(find.bySemanticsLabel('Mai devreme cu 30 de minute'));
      await tester.pumpAndSettle();
      expect(container.read(savedPlanProvider)!.reminderTime, const ReminderTime(8, 30));

      await _closeSheet(tester);
      expect(find.text('Îți amintim la 08:30, aceeași lumină'), findsOneWidget);
    });

    testWidgets('la 06:00 nu se poate mai devreme, la 22:00 nu se poate mai târziu', (tester) async {
      final container = await _open(tester, plan: designSavedPlan().copyWith(reminderTime: ReminderTime.earliest));
      await _openSettings(tester);
      await tester.tap(find.bySemanticsLabel('Mai devreme cu 30 de minute'));
      await tester.pumpAndSettle();
      expect(container.read(savedPlanProvider)!.reminderTime, ReminderTime.earliest);

      await container.read(savedPlanProvider.notifier).setPhotoSettings(reminderTime: ReminderTime.latest);
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Mai târziu cu 30 de minute'));
      await tester.pumpAndSettle();
      expect(container.read(savedPlanProvider)!.reminderTime, ReminderTime.latest);
    });

    testWidgets('pornirea reminderului cere permisiunea dacă încă nu a fost cerută', (tester) async {
      final services = TestServices();
      services.notifications.status = NotificationAccess.askable;
      final container = await _open(tester, services: services, plan: designSavedPlan().copyWith(monthlyReminder: false));
      await _openSettings(tester);
      await tester.tap(_reminderSwitch);
      await tester.pumpAndSettle();
      expect(container.read(savedPlanProvider)!.monthlyReminder, isTrue);
      expect(services.notifications.requests, 1);
      expect(services.reminders.scheduled, hasLength(12));

      // Cu permisiunea dată, oprit și pornit din nou: fără alt dialog.
      await tester.tap(_reminderSwitch);
      await tester.pumpAndSettle();
      await tester.tap(_reminderSwitch);
      await tester.pumpAndSettle();
      expect(services.notifications.requests, 1);
    });

    testWidgets('„Păstrează doar pe acest telefon” se salvează în plan', (tester) async {
      final plans = InMemoryPlanRepository(designSavedPlan());
      final container = await _open(tester, planRepository: plans);
      await _openSettings(tester);
      await tester.tap(_localOnlySwitch);
      await tester.pumpAndSettle();
      expect(container.read(savedPlanProvider)!.photosLocalOnly, isTrue);
      expect((await plans.load())!.photosLocalOnly, isTrue);
    });

    testWidgets('„Șterge toate pozele”: „Renunță” le păstrează; confirmarea le șterge, planul rămâne', (tester) async {
      final services = TestServices();
      final container = await _open(tester, services: services);
      await _openSettings(tester);
      await tapVisible(tester, find.text('Șterge toate pozele'));
      expect(find.text('ȘTERGI TOATE POZELE?'), findsOneWidget);
      expect(find.textContaining('nu mai pot fi recuperate'), findsOneWidget);

      await tester.tap(find.text('Renunță'));
      await tester.pumpAndSettle();
      expect(await container.read(photoLibraryProvider.future), hasLength(2));
      expect(find.byType(BeforeAfterSlider), findsOneWidget);

      await _openSettings(tester);
      await tapVisible(tester, find.text('Șterge toate pozele'));
      await tester.tap(find.text('Șterge pozele'));
      await tester.pumpAndSettle();
      expect(await container.read(photoLibraryProvider.future), isEmpty);
      expect(find.textContaining('Încă nicio poză'), findsOneWidget);
      expect(container.read(savedPlanProvider), isNotNull);
      expect(services.reminders.scheduled, hasLength(12), reason: 'reminderul rămâne');

      // Fără poze, rândul nu mai apare.
      await _openSettings(tester);
      expect(find.text('Șterge toate pozele'), findsNothing);
    });

    testWidgets('dacă ștergerea eșuează, Comparatorul spune și pozele rămân', (tester) async {
      final errors = <FlutterErrorDetails>[];
      final repo = _UndeletableRepository();
      await repo.save(angle: PhotoAngle.front, takenAt: DateTime(2026, 12, 1, 9), image: _jpeg);
      await _open(tester, photos: repo);

      await _openSettings(tester);
      await tapVisible(tester, find.text('Șterge toate pozele'));
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      await tester.tap(find.text('Șterge pozele'));
      await tester.pumpAndSettle();
      FlutterError.onError = previous;
      expect(errors, hasLength(1));
      expect(find.text('Pozele nu au putut fi șterse. Încearcă din nou.'), findsOneWidget);
      expect(find.text('Comparația apare după următoarele poze.'), findsOneWidget);
    });

    testWidgets('în foaie, zonele de atingere au minim 44×44, fără suprapuneri', (tester) async {
      await _open(tester);
      await _openSettings(tester);
      final sheet = find.descendant(of: find.byType(AppBottomSheet), matching: find.byType(Scrollable));
      final seen = <RenderMinTouchTarget>{};
      checkTouchTargets(tester, sheet.first, seen, within: find.byType(AppBottomSheet));
      // Închide, cele două comutatoare, stepperul (−, +) și „Șterge toate pozele”.
      expect(seen, hasLength(6));
      expect(tester.takeException(), isNull);
    });
  });

  group('explicația dinaintea dialogului de notificări', () {
    /// Răspunsurile din design (aparatele confirmate); [reminder] = „Reminder lunar” din Poze.
    void Function(ProviderContainer) answers({bool reminder = true}) => (container) {
      final notifier = container.read(onboardingProvider.notifier);
      for (final t in [
        EquipmentType.chestPressMachine,
        EquipmentType.cableStation,
        EquipmentType.adjustableBench,
        EquipmentType.dumbbells,
        EquipmentType.legPressMachine,
      ]) {
        notifier.addEquipment(t);
      }
      notifier.setMonthlyReminder(reminder);
    };

    Future<ProviderContainer> save(WidgetTester tester, TestServices services, {bool reminder = true}) async {
      final container = await pumpForma(
        tester,
        route: AppRoutes.onboardingPlan,
        services: services,
        setup: answers(reminder: reminder),
      );
      await tapVisible(tester, find.text('Salvează și începe'));
      return container;
    }

    testWidgets('după „Salvează și începe”: explicația, apoi dialogul sistemului, apoi Azi', (tester) async {
      final services = TestServices();
      services.notifications.status = NotificationAccess.askable;
      final container = await save(tester, services);
      expect(find.text('REMINDERUL LUNAR'), findsOneWidget);
      expect(find.textContaining('Pe 1 ale lunii, la 09:00'), findsOneWidget);
      expect(services.notifications.requests, 0, reason: 'întâi explicația');
      expect(container.read(savedPlanProvider), isNotNull, reason: 'planul e deja salvat');

      await tester.tap(find.text('Permite notificările'));
      await tester.pumpAndSettle();
      expect(services.notifications.requests, 1);
      expect(find.text('SALUT!'), findsOneWidget);
      expect(services.reminders.scheduled.first, DateTime(2027, 1, 1, 9));
    });

    testWidgets('„Nu acum”: fără dialog; Comparatorul arată „Notificări oprite”', (tester) async {
      final services = TestServices();
      services.notifications.status = NotificationAccess.askable;
      final container = await save(tester, services);
      await tester.tap(find.text('Nu acum'));
      await tester.pumpAndSettle();
      expect(services.notifications.requests, 0);
      expect(find.text('SALUT!'), findsOneWidget);
      expect(container.read(savedPlanProvider)!.monthlyReminder, isTrue);

      container.read(routerProvider).push(AppRoutes.comparator);
      await tester.pumpAndSettle();
      expect(find.text('Notificări oprite'), findsOneWidget);
      expect(find.text('Pornește notificările'), findsOneWidget);
    });

    for (final (name, status, reminder) in [
      ('permisiunea e deja dată', NotificationAccess.granted, true),
      ('permisiunea a fost refuzată', NotificationAccess.blocked, true),
      ('reminderul e oprit din Poze', NotificationAccess.askable, false),
    ]) {
      testWidgets('nu apare dacă $name', (tester) async {
        final services = TestServices();
        services.notifications.status = status;
        await save(tester, services, reminder: reminder);
        expect(find.text('REMINDERUL LUNAR'), findsNothing);
        expect(find.text('SALUT!'), findsOneWidget);
        expect(services.notifications.requests, 0);
      });
    }

    testWidgets('în engleză', (tester) async {
      final services = TestServices();
      services.notifications.status = NotificationAccess.askable;
      final container = await pumpForma(
        tester,
        route: AppRoutes.onboardingPlan,
        services: services,
        setup: answers(),
        locale: const Locale('en'),
      );
      await tapVisible(tester, find.text('Save and start'));
      expect(find.text('MONTHLY REMINDER'), findsOneWidget);
      expect(find.textContaining('On the 1st of each month, at 09:00'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(container.read(savedPlanProvider), isNotNull);
    });
  });
}
