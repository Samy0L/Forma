import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/week_schedule.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/plan/presentation/schedule_controller.dart';
import 'package:forma/features/sync/data/health_sync_repository.dart';
import 'package:forma/features/sync/presentation/health_sync_controller.dart';
import 'package:forma/features/workout/domain/workout_log.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/fake_health_sync_repository.dart';
import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

String currentPath(ProviderContainer container) =>
    container.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation;

Finder field(String label) =>
    find.descendant(of: find.widgetWithText(AppTextField, label), matching: find.byType(EditableText));

const signedIn = AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true);

ConsentState consentsWith({required bool health, bool outdated = false}) => ConsentState(
  {ConsentKind.terms: true, ConsentKind.privacy: true, ConsentKind.healthData: health, ConsentKind.analytics: false},
  outdated: {if (outdated) ConsentKind.healthData},
);

void main() {
  setUpAll(loadAppFonts);

  late FakeAccountRepository account;
  late FakeHealthSyncRepository remote;
  setUp(() {
    account = FakeAccountRepository();
    remote = FakeHealthSyncRepository();
  });
  tearDown(() => account.dispose());

  final done = workoutOn(DateTime(2026, 12, 14), [exerciseLog(ExerciseId.legPress, weightKg: 40)], id: 'w1');
  final open = workoutOn(DateTime(2026, 12, 18), [exerciseLog(ExerciseId.legPress)], id: 'w2', open: true);

  Future<ProviderContainer> pumpSignedIn(
    WidgetTester tester, {
    required bool health,
    bool outdated = false,
    String? route,
  }) async {
    account
      ..consents = consentsWith(health: health, outdated: outdated)
      ..emitUser(signedIn);
    final container = await pumpForma(
      tester,
      savedPlan: designSavedPlan(),
      history: WorkoutHistory([done, open]),
      route: route,
      accountRepository: account,
      healthSyncRepository: remote,
    );
    await tester.pump(healthSyncDebounce);
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('fără acordul pentru sănătate: nimic nu pleacă de pe telefon', (tester) async {
    await pumpSignedIn(tester, health: false, route: AppRoutes.profile);
    expect(remote.calls, isEmpty);
    expect(find.text('Datele de antrenament'), findsOneWidget);
    expect(find.text('Doar pe telefon'), findsOneWidget);
  });

  testWidgets('„da” pentru un text vechi: sincronizarea se oprește, datele de pe telefon rămân', (tester) async {
    final container = await pumpSignedIn(tester, health: true, outdated: true, route: AppRoutes.profile);
    expect(remote.calls, isEmpty);
    expect(container.read(healthSyncProvider).state, HealthSyncState.localOnly);
    expect(find.text('Oprite: textul acordului s-a schimbat'), findsOneWidget);
    expect(container.read(savedPlanProvider), isNotNull);
    expect(container.read(workoutHistoryProvider).workouts, hasLength(2));
  });

  testWidgets('Azi: bannerul duce în Acordurile tale; „Accept” și salvarea repornesc sincronizarea', (tester) async {
    final container = await pumpSignedIn(tester, health: true, outdated: true);
    expect(currentPath(container), AppRoutes.today);
    expect(find.text('Până alegi, datele de sănătate nu se sincronizează.'), findsOneWidget);
    await tapVisible(tester, find.text('Am schimbat textul unui acord'));
    expect(currentPath(container), AppRoutes.profileConsents);
    expect(find.text('Până alegi, aceste date rămân doar pe telefon.'), findsOneWidget);
    await tapVisible(tester, find.text('Accept'));
    expect(find.text('Vei accepta textul nou.'), findsOneWidget);
    expect(account.recorded, isEmpty, reason: 'se scrie abia la salvare');
    await tapVisible(tester, find.text('Salvează acordurile'));
    expect(account.recorded.single, {ConsentKind.healthData: true});
    expect(currentPath(container), AppRoutes.today);
    expect(find.text('Am schimbat textul unui acord'), findsNothing);
    await tester.pump(healthSyncDebounce);
    await tester.pumpAndSettle();
    expect(remote.workouts.keys, ['w1']);
    expect(container.read(healthSyncProvider).state, HealthSyncState.synced);
  });

  testWidgets('Azi: „Nu accept” la textul nou scrie refuzul; pe telefon rămâne tot', (tester) async {
    final container = await pumpSignedIn(tester, health: true, outdated: true);
    await tapVisible(tester, find.text('Am schimbat textul unui acord'));
    await tapVisible(tester, find.text('Nu accept'));
    expect(find.text('Rămâne oprit.'), findsOneWidget);
    expect(
      find.text('La „Nu accept”, copia din cont a datelor de sănătate se șterge. Pe telefon rămân toate.'),
      findsOneWidget,
    );
    await tapVisible(tester, find.text('Salvează acordurile'));
    await tester.pump(healthSyncDebounce);
    await tester.pumpAndSettle();
    expect(account.recorded.single, {ConsentKind.healthData: false});
    expect(find.text('Am schimbat textul unui acord'), findsNothing);
    expect(remote.calls, isEmpty);
    expect(container.read(healthSyncProvider).state, HealthSyncState.localOnly);
    expect(container.read(workoutHistoryProvider).workouts, hasLength(2));
  });

  testWidgets('fără cont: nimic nu pleacă de pe telefon', (tester) async {
    await pumpForma(
      tester,
      savedPlan: designSavedPlan(),
      history: WorkoutHistory([done]),
      accountRepository: account,
      healthSyncRepository: remote,
    );
    await tester.pump(healthSyncDebounce);
    await tester.pumpAndSettle();
    expect(remote.calls, isEmpty);
  });

  testWidgets('cu acord: planul, programul și antrenamentele terminate ajung în cont, o singură dată', (tester) async {
    final container = await pumpSignedIn(tester, health: true, route: AppRoutes.profile);
    expect(remote.documents.keys, unorderedEquals([HealthDocumentKind.plan, HealthDocumentKind.schedule]));
    expect(remote.workouts.keys, ['w1'], reason: 'antrenamentul în curs rămâne pe telefon');
    expect(container.read(healthSyncProvider).state, HealthSyncState.synced);
    expect(find.text('Copie în cont'), findsOneWidget);

    // Fără schimbări, a doua sincronizare doar citește.
    remote.calls.clear();
    await container.read(healthSyncProvider.notifier).syncNow();
    expect(remote.calls, ['fetch']);

    // O schimbare a programului: pleacă doar programul.
    remote.calls.clear();
    await container.read(scheduleChangesProvider.notifier).restore(ScheduleChanges(skips: {DateTime(2026, 12, 21)}));
    await tester.pump(healthSyncDebounce);
    await tester.pumpAndSettle();
    expect(remote.calls, ['fetch', 'put:${HealthDocumentKind.schedule}']);
  });

  testWidgets('alt cont pe același telefon: datele primului cont nu ajung în al doilea', (tester) async {
    final container = await pumpSignedIn(tester, health: true, route: AppRoutes.profile);
    expect(remote.workouts.keys, ['w1']);

    remote
      ..calls.clear()
      ..documents.clear()
      ..workouts.clear()
      ..hashes.clear();
    account.emitUser(const AccountUser(id: 'u2', email: 'maria@exemplu.ro', emailConfirmed: true));
    await tester.pump(healthSyncDebounce);
    await tester.pumpAndSettle();
    expect(container.read(healthSyncProvider).state, HealthSyncState.otherAccount);
    expect(remote.calls, isEmpty);
    expect(currentPath(container), AppRoutes.accountSwitch);
  });

  testWidgets('serverul nu răspunde: datele rămân pe telefon, Profil arată „Nesincronizate încă”', (tester) async {
    remote.failNext = true;
    final container = await pumpSignedIn(tester, health: true, route: AppRoutes.profile);
    expect(container.read(healthSyncProvider).state, HealthSyncState.failed);
    expect(find.text('Nesincronizate încă'), findsOneWidget);
    expect(container.read(workoutHistoryProvider).workouts, hasLength(2));

    await container.read(healthSyncProvider.notifier).syncNow();
    expect(container.read(healthSyncProvider).state, HealthSyncState.synced);
  });

  testWidgets('telefon nou: după „Intră”, planul, programul și istoricul vin din cont', (tester) async {
    // Contul are datele de pe telefonul vechi.
    account.consents = consentsWith(health: true);
    final old = await pumpSignedIn(tester, health: true);
    await old.read(scheduleChangesProvider.notifier).restore(ScheduleChanges(skips: {DateTime(2026, 12, 21)}));
    await old.read(healthSyncProvider.notifier).syncNow();
    expect(remote.documents[HealthDocumentKind.schedule], isNotNull);
    account.emitUser(null);

    final container = await pumpForma(
      tester,
      route: AppRoutes.accountSignIn,
      accountRepository: account,
      healthSyncRepository: remote,
    );
    expect(container.read(savedPlanProvider), isNull);
    await tester.enterText(field('Email'), 'andrei@exemplu.ro');
    await tester.enterText(field('Parolă'), 'parola-buna');
    await tapVisible(tester, find.text('Intră'));

    expect(container.read(savedPlanProvider)?.startedOn, designSavedPlan().startedOn);
    expect(container.read(scheduleChangesProvider).skips, {DateTime(2026, 12, 21)});
    expect(container.read(workoutHistoryProvider).workouts.map((w) => w.id), ['w1']);
    expect(currentPath(container), AppRoutes.today);
  });

  testWidgets('telefon nou fără acord: „Intră” duce la chestionar, fără să ceară datele', (tester) async {
    account.consents = consentsWith(health: false);
    final container = await pumpForma(
      tester,
      route: AppRoutes.accountSignIn,
      accountRepository: account,
      healthSyncRepository: remote,
    );
    await tester.enterText(field('Email'), 'andrei@exemplu.ro');
    await tester.enterText(field('Parolă'), 'parola-buna');
    await tapVisible(tester, find.text('Intră'));
    expect(remote.calls, isEmpty);
    expect(container.read(savedPlanProvider), isNull);
    expect(currentPath(container), AppRoutes.goal);
  });

  testWidgets('Acordurile tale: la debifarea datelor de sănătate se spune că se șterge copia din cont', (tester) async {
    await pumpSignedIn(tester, health: true, route: AppRoutes.profile);
    await tapVisible(tester, find.bySemanticsLabel(RegExp('^Acorduri, ')));
    const note = 'Când salvezi, copia din cont a datelor de sănătate se șterge. Pe telefon rămân toate.';
    expect(find.text(note), findsNothing);
    await tapVisible(tester, find.bySemanticsLabel('Sunt de acord ca datele de sănătate să fie salvate în cont'));
    expect(find.text(note), findsOneWidget);
  });
}
