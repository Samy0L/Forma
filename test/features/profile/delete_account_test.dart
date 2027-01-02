import 'dart:typed_data';
import 'dart:ui' show CheckedState;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/calendar/data/calendar_gateway.dart';
import 'package:forma/features/calendar/presentation/calendar_controller.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart' show PhotoAngle;
import 'package:forma/features/nutrition/presentation/nutrition_controller.dart';
import 'package:forma/features/photos/data/photo_repository.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/profile/presentation/delete_account_screen.dart';
import 'package:forma/features/sync/data/health_sync_owner_repository.dart';
import 'package:forma/features/workout/domain/workout_log.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/nutrition_fixtures.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';
import '../../support/workout_fixtures.dart';

String currentPath(ProviderContainer container) =>
    container.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation;

Finder field(String label) =>
    find.descendant(of: find.widgetWithText(AppTextField, label), matching: find.byType(EditableText));

const user = AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true);

const wordField = 'Scrie ȘTERGE ca să confirmi';
const deleteButton = 'Șterge contul definitiv';
const wipeLabel = 'Șterge și datele de pe acest telefon. Planul, programul, antrenamentele, datele de nutriție și pozele de progres.';
const photosNote = 'Pozele de progres nu sunt în cont: după ștergere nu mai pot fi recuperate.';
const calendarFailed = 'Evenimentele Forma nu s-au putut șterge din calendar. Șterge-le din aplicația Calendar.';

void main() {
  setUpAll(loadAppFonts);

  late FakeAccountRepository account;
  late InMemoryPhotoRepository photos;
  late InMemoryCalendarGateway calendar;
  setUp(() {
    account = FakeAccountRepository();
    photos = InMemoryPhotoRepository();
    calendar = InMemoryCalendarGateway(accessState: CalendarAccess.granted);
  });
  tearDown(() => account.dispose());

  final history = WorkoutHistory([
    workoutOn(DateTime(2026, 12, 14), [exerciseLog(ExerciseId.legPress, weightKg: 40)], id: 'w1'),
    workoutOn(DateTime(2026, 12, 16), [exerciseLog(ExerciseId.legPress, weightKg: 42)], id: 'w2'),
  ]);

  /// Contul `u1` pe un telefon cu plan, 2 antrenamente, 2 poze și (opțional) calendarul
  /// sincronizat; deschide „Șterge contul”.
  Future<ProviderContainer> pumpDelete(
    WidgetTester tester, {
    bool calendarSync = false,
    Size size = designScreen,
    double textScale = 1,
    Locale locale = const Locale('ro'),
  }) async {
    for (final angle in [PhotoAngle.front, PhotoAngle.side]) {
      await photos.save(angle: angle, takenAt: DateTime(2026, 12, 14), image: Uint8List.fromList([1, 2, 3]));
    }
    account.emitUser(user);
    final container = await pumpForma(
      tester,
      savedPlan: designSavedPlan(),
      history: history,
      nutrition: designNutrition(),
      nutritionJournal: designJournal(),
      photoRepository: photos,
      calendarGateway: calendar,
      accountRepository: account,
      healthSyncOwner: user.id,
      route: AppRoutes.profile,
      size: size,
      textScale: textScale,
      locale: locale,
    );
    if (calendarSync) {
      await container.read(calendarProvider.notifier).enable('personal');
      expect(calendar.events, isNotEmpty, reason: 'evenimentele Forma sunt în calendar');
    }
    container.read(routerProvider).push(AppRoutes.profileDeleteAccount);
    await tester.pumpAndSettle();
    expect(find.byType(DeleteAccountScreen), findsOneWidget);
    return container;
  }

  Future<bool> buttonEnabled(WidgetTester tester) async {
    final button = find.widgetWithText(SecondaryButton, deleteButton);
    if (button.evaluate().isEmpty) {
      final screen = find.byType(DeleteAccountScreen);
      await tester.scrollUntilVisible(
        button,
        200,
        scrollable: find.descendant(of: screen, matching: find.byType(Scrollable)).first,
      );
    }
    return tester.widget<SecondaryButton>(button).onPressed != null;
  }

  testWidgets('ce se șterge, ce rămâne, ce e pe telefon și nota despre calendar', (tester) async {
    await pumpDelete(tester, calendarSync: true);
    for (final text in [
      'Contul: emailul, parola și acordurile date',
      'Profilul: numele, telefonul, localitatea și avatarul',
      'Planul, programul, istoricul antrenamentelor și datele de nutriție din cont',
      'Mesajele tale din Comunitate',
      'Mesajele raportate, aflate în moderare: le păstrăm cel mult 90 de zile, doar pentru moderare, apoi se șterg automat.',
      'Sincronizarea cu calendarul e pornită: ștergem și evenimentele Forma din calendar.',
      'Înainte să dezinstalezi aplicația, oprește sincronizarea din Profil › Calendar, ca să ștergem evenimentele Forma.',
    ]) {
      expect(find.text(text, skipOffstage: false), findsOneWidget, reason: text);
    }
    expect(find.bySemanticsLabel(RegExp(r'^Antrenamente\s+2$'), skipOffstage: false), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Poze de progres\s+2$'), skipOffstage: false), findsOneWidget);

    // Bifa e nebifată; avertismentul despre poze apare doar cu ea.
    final wipe = find.bySemanticsLabel(wipeLabel, skipOffstage: false);
    expect(tester.getSemantics(wipe).flagsCollection.isChecked, CheckedState.isFalse);
    expect(find.text(photosNote, skipOffstage: false), findsNothing);
    await tapVisible(tester, wipe);
    expect(find.text(photosNote, skipOffstage: false), findsOneWidget);
    expect(account.calls, isNot(contains('deleteAccount')));
  });

  testWidgets('ștergerea completă: contul, datele de pe telefon, pozele și evenimentele din calendar', (tester) async {
    final container = await pumpDelete(tester, calendarSync: true);
    await tapVisible(tester, find.bySemanticsLabel(wipeLabel, skipOffstage: false));
    await enterVisible(tester, field(wordField), 'ȘTERGE');
    await tapVisible(tester, find.text(deleteButton));

    expect(account.calls, contains('deleteAccount'));
    expect(account.current, isNull);
    expect(container.read(savedPlanProvider), isNull);
    expect(container.read(workoutHistoryProvider).workouts, isEmpty);
    expect(await photos.list(), isEmpty);
    expect(container.read(nutritionSettingsProvider), isNull);
    expect(container.read(nutritionJournalProvider).isEmpty, isTrue);
    expect(calendar.events, isEmpty);
    expect(container.read(calendarProvider).settings.enabled, isFalse);
    expect(await container.read(healthSyncOwnerRepositoryProvider).load(), isNull);
    expect(currentPath(container), AppRoutes.welcome);
  });

  testWidgets('ștergerea cu datele păstrate pe telefon: doar legătura cu contul și calendarul se șterg', (
    tester,
  ) async {
    final container = await pumpDelete(tester, calendarSync: true);
    await enterVisible(tester, field(wordField), 'sterge');
    await tapVisible(tester, find.text(deleteButton));

    expect(account.calls, contains('deleteAccount'));
    expect(container.read(savedPlanProvider), isNotNull);
    expect(container.read(workoutHistoryProvider).workouts, hasLength(2));
    expect(await photos.list(), hasLength(2));
    expect(
      await container.read(healthSyncOwnerRepositoryProvider).load(),
      isNull,
      reason: 'pot merge într-un cont nou',
    );
    expect(calendar.events, isEmpty, reason: 'sincronizarea era pornită');
    expect(container.read(calendarProvider).settings.enabled, isFalse);
    expect(currentPath(container), AppRoutes.profile);
    expect(find.text('Creează-ți contul'), findsOneWidget);
  });

  testWidgets('evenimentele din calendar nu se pot șterge: contul se șterge oricum, cu mesaj', (tester) async {
    final container = await pumpDelete(tester, calendarSync: true);
    calendar.accessState = CalendarAccess.denied;
    await enterVisible(tester, field(wordField), 'ȘTERGE');
    await tapVisible(tester, find.text(deleteButton));

    expect(account.calls, contains('deleteAccount'));
    expect(find.text('CONTUL A FOST ȘTERS'), findsOneWidget);
    expect(find.text(calendarFailed), findsOneWidget);
    expect(calendar.events, isNotEmpty);
    await tapVisible(tester, find.text('Am înțeles'));
    expect(currentPath(container), AppRoutes.profile);
  });

  group('refuzul', () {
    testWidgets('fără „ȘTERGE” sau cu alt cuvânt, butonul e dezactivat', (tester) async {
      await pumpDelete(tester);
      expect(await buttonEnabled(tester), isFalse);
      await enterVisible(tester, field(wordField), 'DA');
      expect(await buttonEnabled(tester), isFalse);
      await enterVisible(tester, field(wordField), 'ȘTERGE CONTUL');
      expect(await buttonEnabled(tester), isFalse);
      await tapVisible(tester, find.text(deleteButton));
      expect(account.calls, isNot(contains('deleteAccount')));
      await enterVisible(tester, field(wordField), 'ȘTERGE');
      expect(await buttonEnabled(tester), isTrue);
    });

    testWidgets('parola greșită nu șterge nimic; cea corectă șterge contul', (tester) async {
      final container = await pumpDelete(tester);
      await tapVisible(tester, find.text('Confirm cu parola'));
      expect(field(wordField), findsNothing);
      expect(await buttonEnabled(tester), isFalse);
      await tapVisible(tester, find.bySemanticsLabel(wipeLabel, skipOffstage: false));
      await enterVisible(tester, field('Parola contului'), 'parola-rea');
      await tapVisible(tester, find.text(deleteButton));

      expect(account.calls, contains('verifyPassword'));
      expect(account.calls, isNot(contains('deleteAccount')));
      expect(find.text('Parola nu e corectă. Contul nu s-a șters.', skipOffstage: false), findsOneWidget);
      expect(account.current, isNotNull);
      expect(container.read(savedPlanProvider), isNotNull);
      expect(await photos.list(), hasLength(2));
      expect(currentPath(container), AppRoutes.profileDeleteAccount);

      await enterVisible(tester, field('Parola contului'), 'parola-buna');
      await tapVisible(tester, find.text(deleteButton));
      expect(account.calls, contains('deleteAccount'));
      expect(currentPath(container), AppRoutes.welcome);
    });

    testWidgets('serverul refuză: datele de pe telefon rămân, chiar cu bifa', (tester) async {
      final container = await pumpDelete(tester, calendarSync: true);
      await tapVisible(tester, find.bySemanticsLabel(wipeLabel, skipOffstage: false));
      await enterVisible(tester, field(wordField), 'ȘTERGE');
      account.failNext = AccountFailure.network;
      await tapVisible(tester, find.text(deleteButton));

      expect(account.calls, contains('deleteAccount'));
      expect(account.current, isNotNull);
      expect(
        find.textContaining('Contul nu s-a șters, iar datele de pe telefon au rămas.', skipOffstage: false),
        findsOneWidget,
      );
      expect(container.read(savedPlanProvider), isNotNull);
      expect(container.read(workoutHistoryProvider).workouts, hasLength(2));
      expect(await photos.list(), hasLength(2));
      expect(calendar.events, isNotEmpty, reason: 'nici calendarul nu se atinge');
      expect(container.read(calendarProvider).settings.enabled, isTrue);
      expect(await container.read(healthSyncOwnerRepositoryProvider).load(), user.id);
      expect(currentPath(container), AppRoutes.profileDeleteAccount);
    });
  });

  for (final locale in [const Locale('ro'), const Locale('en')]) {
    testWidgets('320×568, text 1.3 (${locale.languageCode}): fără depășiri, zone de atingere de 44', (tester) async {
      await pumpDelete(tester, size: const Size(320, 568), textScale: 1.3, locale: locale, calendarSync: true);
      expect(tester.takeException(), isNull);
      final screen = find.byType(DeleteAccountScreen);
      final scrollable = find.descendant(of: screen, matching: find.byType(Scrollable)).first;
      checkTouchTargets(tester, scrollable, {}, within: screen);
      await tester.drag(scrollable, const Offset(0, -4000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      checkTouchTargets(tester, scrollable, {}, within: screen);
      expect(find.text(locale.languageCode == 'ro' ? deleteButton : 'Delete account permanently'), findsOneWidget);
    });
  }
}
