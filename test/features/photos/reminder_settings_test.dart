import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/device/notification_permission.dart';
import 'package:forma/core/theme/theme.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/onboarding/data/simulated_scan_camera.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/onboarding/presentation/onboarding_controller.dart';
import 'package:forma/features/photos/data/photo_authenticator.dart';
import 'package:forma/features/photos/data/photo_processing.dart';
import 'package:forma/features/photos/data/photo_repository.dart';
import 'package:forma/features/photos/domain/photo_schedule.dart';
import 'package:forma/features/photos/presentation/photo_providers.dart';
import 'package:forma/features/plan/data/plan_repository.dart';
import 'package:forma/features/plan/domain/saved_plan.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';

final Uint8List _jpeg = preparePhotoSync(SimulatedScanCamera.photoBytes);

/// Sesiunile din duminica de 11 octombrie și din duminica de 6 decembrie (față).
Future<InMemoryPhotoRepository> _twoSessions() async {
  final repo = InMemoryPhotoRepository();
  await repo.save(angle: PhotoAngle.front, takenAt: DateTime(2026, 10, 11, 9), image: _jpeg);
  await repo.save(angle: PhotoAngle.front, takenAt: DateTime(2026, 12, 6, 9), image: _jpeg);
  return repo;
}

/// Ștergerea pozelor eșuează (fișiere blocate).
class _UndeletableRepository extends InMemoryPhotoRepository {
  @override
  Future<void> deleteAll() => Future.error(const FileSystemException('blocat'));
}

const _settings = 'Setări reminder';

/// 6 decembrie + 4 săptămâni; cu spațiu nedespărțitor între zi și lună.
const _nextJanuary = 'Următoarele poze: duminică, 3\u00A0ianuarie';
const _remind4Weeks = 'Îți amintim dimineața, la 4 săptămâni';

Finder get _reminderSwitch => find.bySemanticsLabel(RegExp(r'^Reminder pentru poze\. '));
Finder get _twoWeeksSwitch => find.bySemanticsLabel('La fiecare 2 săptămâni. Altfel, la 4 săptămâni');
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
    photoRepository: photos ?? await _twoSessions(),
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
    testWidgets('„Următoarele poze: duminică, 3 ianuarie / Îți amintim dimineața, la 4 săptămâni”, cu „Setări reminder”', (
      tester,
    ) async {
      await _open(tester);
      expect(find.text(_nextJanuary), findsOneWidget);
      expect(find.text(_remind4Weeks), findsOneWidget);
      expect(find.bySemanticsLabel(_settings), findsOneWidget);
      expect(find.text('Pornește notificările'), findsNothing);
    });

    testWidgets('în ziua pozelor, data e azi; dacă trece fără poze, e duminica următoare', (tester) async {
      await _open(tester, now: DateTime(2027, 1, 3, 20));
      expect(find.text(_nextJanuary), findsOneWidget);

      await _open(tester, now: DateTime(2027, 1, 5, 8));
      expect(find.text('Următoarele poze: duminică, 10\u00A0ianuarie'), findsOneWidget);
    });

    testWidgets('fără poze, de la ziua de start a planului (luni, 14 decembrie)', (tester) async {
      await _open(tester, photos: InMemoryPhotoRepository());
      expect(find.text('Următoarele poze: luni, 11\u00A0ianuarie'), findsOneWidget);
    });

    testWidgets('reminderul oprit din plan: „Reminderul e oprit”', (tester) async {
      await _open(tester, plan: designSavedPlan().copyWith(photoReminder: false));
      expect(find.text('Reminderul e oprit'), findsOneWidget);
      expect(find.text(_remind4Weeks), findsNothing);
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
      expect(find.text(_remind4Weeks), findsOneWidget);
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
      expect(find.text(_remind4Weeks), findsOneWidget);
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
      expect(find.textContaining('Următoarele poze'), findsOneWidget);

      final one = InMemoryPhotoRepository();
      await one.save(angle: PhotoAngle.front, takenAt: DateTime(2026, 12, 6, 9), image: _jpeg);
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
      expect(container.read(savedPlanProvider)!.photoReminder, isFalse);
      expect((await plans.load())!.photoReminder, isFalse);
      expect(services.reminders.scheduled, isEmpty);

      await _closeSheet(tester);
      expect(find.text('Reminderul e oprit'), findsOneWidget);
    });

    testWidgets('foaia: reminderul, „La fiecare 2 săptămâni”, ziua (cu sfatul), telefonul, ștergerea', (tester) async {
      await _open(tester);
      await _openSettings(tester);
      expect(find.bySemanticsLabel('Reminder pentru poze. Duminică, la 4 săptămâni'), findsOneWidget);
      expect(_twoWeeksSwitch, findsOneWidget);
      expect(find.text('Ziua pozelor'), findsOneWidget);
      expect(find.bySemanticsLabel('Ziua pozelor: Duminică. Schimbă ziua'), findsOneWidget);
      expect(
        find.text(
          'Fă pozele în aceeași zi și în condiții asemănătoare (dimineața, aceeași lumină), ca să le poți compara.',
        ),
        findsOneWidget,
      );
      expect(_localOnlySwitch, findsOneWidget);
      expect(find.text('Șterge toate pozele'), findsOneWidget);
      expect(find.textContaining('09:00'), findsNothing, reason: 'ora nu se afișează');
    });

    testWidgets('„La fiecare 2 săptămâni”: se salvează, reminderele și cardul se refac', (tester) async {
      final services = TestServices();
      final plans = InMemoryPlanRepository(designSavedPlan());
      final container = await _open(tester, services: services, planRepository: plans);
      expect(services.reminders.scheduled.first, DateTime(2027, 1, 3, 9));

      await _openSettings(tester);
      await tester.tap(_twoWeeksSwitch);
      await tester.pumpAndSettle();
      expect(container.read(savedPlanProvider)!.photoInterval, PhotoInterval.twoWeeks);
      expect((await plans.load())!.photoInterval, PhotoInterval.twoWeeks);
      expect(find.bySemanticsLabel('Reminder pentru poze. Duminică, la 2 săptămâni'), findsOneWidget);
      expect(services.reminders.scheduled.take(2), [DateTime(2026, 12, 20, 9), DateTime(2027, 1, 3, 9)]);

      await _closeSheet(tester);
      expect(find.text('Următoarele poze: duminică, 20\u00A0decembrie'), findsOneWidget);
      expect(find.text('Îți amintim dimineața, la 2 săptămâni'), findsOneWidget);
    });

    testWidgets('ziua: se alege din listă, de luni la duminică; data se mută în ziua aleasă', (tester) async {
      final services = TestServices();
      final plans = InMemoryPlanRepository(designSavedPlan());
      final container = await _open(tester, services: services, planRepository: plans);
      await _openSettings(tester);
      await tester.tap(find.bySemanticsLabel('Ziua pozelor: Duminică. Schimbă ziua'));
      await tester.pumpAndSettle();

      final picker = find.byType(AppBottomSheet).last;
      expect(find.descendant(of: picker, matching: find.text('ZIUA POZELOR')), findsOneWidget);
      final names = ['Luni', 'Marți', 'Miercuri', 'Joi', 'Vineri', 'Sâmbătă', 'Duminică'];
      final rows = [
        for (final name in names) tester.getTopLeft(find.descendant(of: picker, matching: find.text(name))).dy,
      ];
      expect(rows, orderedEquals([...rows]..sort()));
      checkTouchTargets(tester, find.descendant(of: picker, matching: find.byType(Scrollable)).first, {}, within: picker);

      await tester.tap(find.descendant(of: picker, matching: find.text('Luni')));
      await tester.pumpAndSettle();
      expect(find.byType(AppBottomSheet), findsOneWidget, reason: 'înapoi în „Setări reminder”');
      expect(container.read(savedPlanProvider)!.photoDay, Weekday.monday);
      expect((await plans.load())!.photoDay, Weekday.monday);
      expect(find.bySemanticsLabel('Ziua pozelor: Luni. Schimbă ziua'), findsOneWidget);
      expect(find.bySemanticsLabel('Reminder pentru poze. Luni, la 4 săptămâni'), findsOneWidget);
      // Duminică 3 ianuarie → cea mai apropiată zi de luni.
      expect(services.reminders.scheduled.first, DateTime(2027, 1, 4, 9));

      await _closeSheet(tester);
      expect(find.text('Următoarele poze: luni, 4\u00A0ianuarie'), findsOneWidget);
    });

    testWidgets('pornirea reminderului cere permisiunea dacă încă nu a fost cerută', (tester) async {
      final services = TestServices();
      services.notifications.status = NotificationAccess.askable;
      final container = await _open(tester, services: services, plan: designSavedPlan().copyWith(photoReminder: false));
      await _openSettings(tester);
      await tester.tap(_reminderSwitch);
      await tester.pumpAndSettle();
      expect(container.read(savedPlanProvider)!.photoReminder, isTrue);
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
      // Ireversibil: „Renunță” e butonul principal, „Șterge pozele” e textul roșu de sub el.
      expect(find.widgetWithText(PrimaryButton, 'Renunță'), findsOneWidget);
      expect(find.widgetWithText(PrimaryButton, 'Șterge pozele'), findsNothing);
      expect(tester.widget<GhostLink>(find.widgetWithText(GhostLink, 'Șterge pozele')).destructive, isTrue);
      expect(tester.widget<Text>(find.text('Șterge pozele')).style?.color, AppColors.danger);
      expect(
        tester.getTopLeft(find.text('Renunță')).dy,
        lessThan(tester.getTopLeft(find.text('Șterge pozele')).dy),
      );
      final confirm = find.byType(AppBottomSheet).last;
      checkTouchTargets(tester, confirm, {}, within: confirm);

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
      // Închide, reminderul, „La fiecare 2 săptămâni”, ziua, „Doar pe acest telefon” și „Șterge toate pozele”.
      expect(seen, hasLength(6));
      expect(tester.takeException(), isNull);
    });
  });

  group('explicația dinaintea dialogului de notificări', () {
    /// Răspunsurile din design (aparatele confirmate); [reminder] = „Reminder pentru poze” din Poze.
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
      notifier.setPhotoReminder(reminder);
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
      expect(find.text('REMINDERUL PENTRU POZE'), findsOneWidget);
      expect(find.textContaining('La fiecare 4 săptămâni, dimineața, îți amintim să faci pozele'), findsOneWidget);
      expect(services.notifications.requests, 0, reason: 'întâi explicația');
      expect(container.read(savedPlanProvider), isNotNull, reason: 'planul e deja salvat');

      await tester.tap(find.text('Permite notificările'));
      await tester.pumpAndSettle();
      expect(services.notifications.requests, 1);
      expect(find.text('SALUT!'), findsOneWidget);
      // Fără poze: de la startul planului, vineri 18 decembrie.
      expect(services.reminders.scheduled.first, DateTime(2027, 1, 15, 9));
    });

    testWidgets('„Nu acum”: fără dialog; Comparatorul arată „Notificări oprite”', (tester) async {
      final services = TestServices();
      services.notifications.status = NotificationAccess.askable;
      final container = await save(tester, services);
      await tester.tap(find.text('Nu acum'));
      await tester.pumpAndSettle();
      expect(services.notifications.requests, 0);
      expect(find.text('SALUT!'), findsOneWidget);
      expect(container.read(savedPlanProvider)!.photoReminder, isTrue);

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
        expect(find.text('REMINDERUL PENTRU POZE'), findsNothing);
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
      expect(find.text('PHOTO REMINDER'), findsOneWidget);
      expect(find.textContaining('Every 4 weeks, in the morning'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(container.read(savedPlanProvider), isNotNull);
    });
  });
}
