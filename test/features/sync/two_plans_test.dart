import 'dart:ui' show CheckedState;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/saved_plan.dart';
import 'package:forma/features/plan/domain/week_schedule.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/plan/presentation/schedule_controller.dart';
import 'package:forma/features/profile/presentation/profile_screen.dart';
import 'package:forma/features/sync/data/health_sync_repository.dart';
import 'package:forma/features/sync/domain/health_sync.dart';
import 'package:forma/features/sync/presentation/health_sync_controller.dart';
import 'package:forma/features/sync/presentation/two_plans_screen.dart';
import 'package:forma/features/today/presentation/today_screen.dart';
import 'package:forma/features/workout/domain/workout_log.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/fake_health_sync_repository.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';
import '../../support/workout_fixtures.dart';

const signedIn = AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true);

/// „Ai două planuri” (Etapa 12F, AduPlanul.dc.html, DESIGN-ajustari.md §3). Azi e vineri, 18 decembrie
/// 2026. Contul are planul de pe alt telefon (acasă, marți și joi, din 1 decembrie, 3 antrenamente),
/// salvat marți; pe acest telefon e planul din design, creat azi.
void main() {
  setUpAll(loadAppFonts);
  const codecs = AppHealthCodecs();

  late FakeAccountRepository account;
  late FakeHealthSyncRepository remote;
  final accountPlan = SavedPlan(
    input: designInput(profile: EquipmentProfileKind.home, days: {Weekday.tuesday, Weekday.thursday}),
    variant: 0,
    startedOn: DateTime(2026, 12, 1),
  );
  final accountSchedule = ScheduleChanges(skips: {DateTime(2026, 12, 10)});
  final phonePlan = designSavedPlan(startedOn: DateTime(2026, 12, 18));
  final otherPhone = [
    workoutOn(DateTime(2026, 12, 3), [exerciseLog(ExerciseId.legPress, weightKg: 40)], id: 'a1'),
    workoutOn(DateTime(2026, 12, 8), [exerciseLog(ExerciseId.legPress, weightKg: 45)], id: 'a2'),
    workoutOn(DateTime(2026, 12, 15), [exerciseLog(ExerciseId.legPress, weightKg: 50)], id: 'a3'),
  ];

  setUp(() async {
    account = FakeAccountRepository();
    remote = FakeHealthSyncRepository();
    remote.documents[HealthDocumentKind.plan] = RemoteDocument(
      schemaVersion: codecs.planVersion,
      payload: codecs.encodePlan(accountPlan),
      updatedAt: DateTime(2026, 12, 15, 20),
    );
    remote.documents[HealthDocumentKind.schedule] = RemoteDocument(
      schemaVersion: codecs.scheduleVersion,
      payload: codecs.encodeSchedule(accountSchedule),
    );
    await remote.putWorkouts(codecs.workoutVersion, [
      for (final w in otherPhone)
        WorkoutUpload(
          log: w,
          payload: codecs.encodeWorkout(w),
          hash: HealthSyncPlanner.fingerprint(codecs.encodeWorkout(w)),
        ),
    ]);
    remote.calls.clear();
  });
  tearDown(() => account.dispose());

  Future<ProviderContainer> pumpConflict(
    WidgetTester tester, {
    String route = AppRoutes.profile,
    Size size = designScreen,
    double textScale = 1,
    Locale locale = AppLocales.ro,
    Set<ConsentKind> outdated = const {},
  }) async {
    account
      ..consents = ConsentState({
        ConsentKind.terms: true,
        ConsentKind.privacy: true,
        ConsentKind.healthData: true,
        ConsentKind.analytics: outdated.contains(ConsentKind.analytics),
      }, outdated: outdated)
      ..emitUser(signedIn);
    final container = await pumpForma(
      tester,
      savedPlan: phonePlan,
      history: WorkoutHistory(const []),
      route: route,
      size: size,
      textScale: textScale,
      locale: locale,
      accountRepository: account,
      healthSyncRepository: remote,
      healthSyncOwner: 'u1',
    );
    await tester.pump(healthSyncDebounce);
    await tester.pumpAndSettle();
    return container;
  }

  bool same(SavedPlan plan) =>
      HealthSyncPlanner.canonicalJson(codecs.encodePlan(plan)) ==
      HealthSyncPlanner.canonicalJson(codecs.encodePlan(phonePlan));

  Future<void> openScreen(WidgetTester tester) => tapVisible(tester, find.byKey(const Key('profile-health-data')));

  testWidgets('Profil › Antrenament: „Datele de antrenament · Două planuri”; planul de pe telefon rămâne', (tester) async {
    final container = await pumpConflict(tester);
    expect(container.read(healthSyncProvider).state, HealthSyncState.twoPlans);
    expect(find.text('Două planuri'), findsOneWidget);
    expect(same(container.read(savedPlanProvider)!), isTrue);
    expect(remote.calls, isNot(contains('put:${HealthDocumentKind.plan}')));
    expect(remote.calls, isNot(contains('put:${HealthDocumentKind.schedule}')));
    // Antrenamentele de pe celălalt telefon se unesc oricum.
    expect(container.read(workoutHistoryProvider).workouts.map((w) => w.id), ['a1', 'a2', 'a3']);
    // Rândul stă acum sub „Refă planul”, în grupul Antrenament.
    final redo = tester.getTopLeft(find.byKey(const Key('profile-redo-plan')));
    final data = tester.getTopLeft(find.byKey(const Key('profile-health-data')));
    expect(data.dy, greaterThan(redo.dy));
    expect(data.dy - redo.dy, lessThan(60));
  });

  testWidgets('ecranul: cele două carduri, implicit planul cu mai multe antrenamente', (tester) async {
    await pumpConflict(tester);
    await openScreen(tester);
    expect(find.byType(TwoPlansScreen), findsOneWidget);
    expect(find.text('Datele de antrenament'), findsOneWidget);
    expect(find.text('AI DOUĂ PLANURI'), findsOneWidget);
    expect(find.text('Contul are un plan salvat de pe alt telefon. Alege pe care îl folosești de acum.'), findsOneWidget);
    expect(find.text('DIN CONT'), findsOneWidget);
    expect(find.text('salvat marți, alt telefon'), findsOneWidget);
    expect(find.text('2 zile pe săptămână · Acasă'), findsOneWidget);
    expect(find.text('PE ACEST TELEFON'), findsOneWidget);
    expect(find.text('creat azi'), findsOneWidget);
    expect(find.text('3 zile pe săptămână · Sală'), findsOneWidget);
    expect(find.text('15 dec.'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('Folosește planul din cont'), findsOneWidget);
    expect(
      find.text('Istoricul și recordurile de pe ambele se păstrează. Se schimbă doar planul activ: '
          'planul creat azi pe acest telefon se înlocuiește.'),
      findsOneWidget,
    );
    final semantics = tester.getSemantics(find.bySemanticsLabel(RegExp('^Din cont')));
    expect(semantics.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
    expect(semantics.flagsCollection.isChecked, CheckedState.isTrue);
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Pe acest telefon'))).flagsCollection.isChecked,
      CheckedState.isFalse,
    );
    expect(semantics.label, contains('Din cont, salvat marți, alt telefon.'));
    expect(semantics.label, contains('3 antrenamente, 2 recorduri, de la 1 dec., ultimul: 15 dec.'));
    expect(tester.getSemantics(find.bySemanticsLabel(RegExp('^Pe acest telefon'))).label, contains('0 antrenamente'));
  });

  testWidgets('sub cifre: de la ce dată se numără (data de start a fiecărui plan)', (tester) async {
    await pumpConflict(tester);
    await openScreen(tester);
    final account = find.byKey(const Key('two-plans-account'));
    final phone = find.byKey(const Key('two-plans-phone'));
    // Sub „antrenamente” și sub „recorduri”, nu și sub „ultimul”.
    expect(find.descendant(of: account, matching: find.text('de la 1 dec.')), findsNWidgets(2));
    expect(find.descendant(of: phone, matching: find.text('de la 18 dec.')), findsNWidgets(2));
    for (final card in [account, phone]) {
      final since = find.descendant(of: card, matching: find.textContaining('de la ')).first;
      final workouts = find.descendant(of: card, matching: find.text('antrenamente'));
      expect(tester.getTopLeft(since).dy, greaterThan(tester.getTopLeft(workouts).dy));
      expect(tester.getTopLeft(since).dx, tester.getTopLeft(workouts).dx);
    }
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Pe acest telefon'))).label,
      contains('0 antrenamente, 0 recorduri, de la 18 dec., ultimul: —'),
    );
  });

  testWidgets('în engleză: „since 1 Dec”', (tester) async {
    await pumpConflict(tester, locale: AppLocales.en);
    await openScreen(tester);
    expect(find.text('since 1 Dec'), findsNWidgets(2));
    expect(find.text('since 18 Dec'), findsNWidgets(2));
  });

  testWidgets('alegerea schimbă nota și butonul', (tester) async {
    await pumpConflict(tester);
    await openScreen(tester);
    await tester.tap(find.byKey(const Key('two-plans-phone')));
    await tester.pumpAndSettle();
    expect(find.text('Păstrează planul de pe telefon'), findsOneWidget);
    expect(
      find.text('Istoricul și recordurile de pe ambele se păstrează. Se schimbă doar planul activ: '
          'planul salvat în cont se înlocuiește cu acesta, și pe celălalt telefon.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('two-plans-account')));
    await tester.pumpAndSettle();
    expect(find.text('Folosește planul din cont'), findsOneWidget);
  });

  testWidgets('„Folosește planul din cont”: planul și programul vin din cont; istoricul rămâne tot', (tester) async {
    final container = await pumpConflict(tester);
    await openScreen(tester);
    await tester.tap(find.text('Folosește planul din cont'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(container.read(savedPlanProvider)!.input.days, {Weekday.tuesday, Weekday.thursday});
    expect(container.read(savedPlanProvider)!.startedOn, DateTime(2026, 12, 1));
    expect(container.read(scheduleChangesProvider), accountSchedule);
    expect(container.read(workoutHistoryProvider).workouts, hasLength(3));
    expect(container.read(healthSyncProvider).state, HealthSyncState.synced);
    expect(container.read(healthSyncProvider).conflict, isNull);
    expect(find.text('Două planuri'), findsNothing);
    expect(find.text('Copie în cont'), findsOneWidget);
    // Următoarea sincronizare doar citește: telefonul și contul au același plan.
    remote.calls.clear();
    await container.read(healthSyncProvider.notifier).syncNow();
    expect(remote.calls, ['fetch']);
  });

  testWidgets('„Păstrează planul de pe telefon”: planul din cont se înlocuiește cu acesta', (tester) async {
    final container = await pumpConflict(tester);
    await openScreen(tester);
    await tester.tap(find.byKey(const Key('two-plans-phone')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Păstrează planul de pe telefon'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(same(container.read(savedPlanProvider)!), isTrue);
    expect(remote.documents[HealthDocumentKind.plan]!.payload, codecs.encodePlan(phonePlan));
    expect(container.read(healthSyncProvider).state, HealthSyncState.synced);
    expect(container.read(workoutHistoryProvider).workouts, hasLength(3));
    remote.calls.clear();
    await container.read(healthSyncProvider.notifier).syncNow();
    expect(remote.calls, ['fetch']);
  });

  testWidgets('serverul nu răspunde: mesajul, nimic schimbat, alegerea rămâne de făcut', (tester) async {
    final container = await pumpConflict(tester);
    await openScreen(tester);
    remote.failNext = true;
    await tester.tap(find.text('Folosește planul din cont'));
    await tester.pumpAndSettle();
    expect(find.byType(TwoPlansScreen), findsOneWidget);
    expect(find.text('Alegerea nu s-a salvat. Verifică internetul și încearcă din nou.'), findsOneWidget);
    expect(same(container.read(savedPlanProvider)!), isTrue);
    expect(container.read(healthSyncProvider).conflict, isNotNull);
  });

  testWidgets('fără conflict, rândul duce ca înainte la acorduri, iar ecranul se închide singur', (tester) async {
    remote.documents.clear();
    final container = await pumpConflict(tester, route: AppRoutes.profileTwoPlans);
    expect(container.read(healthSyncProvider).conflict, isNull);
    expect(find.byType(TwoPlansScreen), findsNothing);
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  group('bannerul de pe Azi', () {
    const banner = Key('today-two-plans');

    testWidgets('„Ai două planuri · Din cont și de pe telefon · Alege”, citit ca un buton', (tester) async {
      await pumpConflict(tester, route: AppRoutes.today);
      expect(find.byKey(banner), findsOneWidget);
      expect(find.text('Ai două planuri'), findsOneWidget);
      expect(find.text('Din cont și de pe telefon'), findsOneWidget);
      expect(find.text('Alege'), findsOneWidget);
      final semantics = tester.getSemantics(find.bySemanticsLabel(RegExp('^Ai două planuri')));
      expect(semantics.flagsCollection.isButton, isTrue);
      expect(semantics.label, allOf(contains('Ai două planuri'), contains('Din cont și de pe telefon'), contains('Alege')));
    });

    testWidgets('cu un acord cu text nou: bannerul acordurilor deasupra, „Ai două planuri” separat sub el', (tester) async {
      await pumpConflict(tester, route: AppRoutes.today, outdated: {ConsentKind.analytics});
      final renewals = tester.getRect(find.byKey(const Key('today-consent-renewals')));
      final plans = tester.getRect(find.byKey(banner));
      expect(plans.top, greaterThan(renewals.bottom), reason: 'două carduri separate, acordurile primele');
      expect(find.text('Am schimbat textul unui acord'), findsOneWidget);
    });

    testWidgets('„Alege” deschide ecranul; Înapoi duce pe Azi, cu bannerul la locul lui', (tester) async {
      await pumpConflict(tester, route: AppRoutes.today);
      await tapVisible(tester, find.byKey(banner));
      expect(find.byType(TwoPlansScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.byKey(banner), findsOneWidget);
    });

    testWidgets('după alegere: înapoi pe Azi, bannerul dispare', (tester) async {
      final container = await pumpConflict(tester, route: AppRoutes.today);
      await tapVisible(tester, find.byKey(banner));
      await tester.tap(find.byKey(const Key('two-plans-phone')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('two-plans-confirm')));
      await tester.pumpAndSettle();
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(container.read(healthSyncProvider).conflict, isNull);
      expect(find.byKey(banner), findsNothing);
      expect(find.text('Ai două planuri'), findsNothing);
    });

    testWidgets('alegerea făcută din Profil scoate și bannerul de pe Azi', (tester) async {
      final container = await pumpConflict(tester);
      await openScreen(tester);
      await tester.tap(find.byKey(const Key('two-plans-confirm')));
      await tester.pumpAndSettle();
      container.read(routerProvider).go(AppRoutes.today);
      await tester.pumpAndSettle();
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.byKey(banner), findsNothing);
    });

    testWidgets('fără conflict nu apare', (tester) async {
      remote.documents.clear();
      await pumpConflict(tester, route: AppRoutes.today);
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.byKey(banner), findsNothing);
    });

    testWidgets('serverul nu răspunde la alegere: bannerul rămâne', (tester) async {
      await pumpConflict(tester, route: AppRoutes.today);
      await tapVisible(tester, find.byKey(banner));
      remote.failNext = true;
      await tester.tap(find.byKey(const Key('two-plans-confirm')));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.byKey(banner), findsOneWidget);
    });

    for (final (size, scale, locale) in [
      (designScreen, 1.0, AppLocales.ro),
      (const Size(320, 640), 1.3, AppLocales.ro),
      (const Size(320, 640), 1.3, AppLocales.en),
    ]) {
      testWidgets('zone de 48 și text mărit: ${size.width.toInt()} px, ×$scale, ${locale.languageCode}', (tester) async {
        await pumpConflict(tester, route: AppRoutes.today, size: size, textScale: scale, locale: locale);
        expect(tester.takeException(), isNull);
        final screen = find.byType(TodayScreen);
        final list = find.descendant(of: screen, matching: find.byType(Scrollable)).first;
        if (find.byKey(banner).evaluate().isEmpty) {
          await tester.scrollUntilVisible(find.byKey(banner), 100, scrollable: list);
        }
        expect(tester.getSize(find.byKey(banner)).height, greaterThanOrEqualTo(48));
        checkTouchTargets(tester, list, {}, within: screen);
        if (locale == AppLocales.en) expect(find.text('You have two plans'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  for (final (size, scale, locale) in [
    (designScreen, 1.0, AppLocales.ro),
    (designScreen, 1.3, AppLocales.ro),
    (const Size(320, 640), 1.3, AppLocales.ro),
    (const Size(320, 640), 1.3, AppLocales.en),
  ]) {
    testWidgets('zone de 48 și text mărit: ${size.width.toInt()} px, ×$scale, ${locale.languageCode}', (tester) async {
      await pumpConflict(tester, size: size, textScale: scale, locale: locale);
      await openScreen(tester);
      expect(tester.takeException(), isNull);
      final screen = find.byType(TwoPlansScreen);
      checkTouchTargets(tester, find.descendant(of: screen, matching: find.byType(Scrollable)).first, {}, within: screen);
      final list = find.descendant(of: screen, matching: find.byType(Scrollable)).first;
      for (final key in ['two-plans-account', 'two-plans-phone', 'two-plans-confirm']) {
        if (find.byKey(Key(key)).evaluate().isEmpty) {
          await tester.scrollUntilVisible(find.byKey(Key(key)), 100, scrollable: list);
        }
        expect(tester.getSize(find.byKey(Key(key))).height, greaterThanOrEqualTo(48));
      }
      expect(tester.takeException(), isNull);
    });
  }
}
