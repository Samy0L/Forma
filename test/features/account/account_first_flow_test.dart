import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/data/pending_confirmation_repository.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/presentation/locality_search_sheet.dart';
import 'package:forma/features/account/presentation/pending_confirmation.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/sync/data/health_sync_owner_repository.dart';
import 'package:forma/features/sync/data/health_sync_repository.dart';
import 'package:forma/features/sync/domain/health_sync.dart';
import 'package:forma/features/sync/presentation/health_sync_controller.dart';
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

Future<void> enter(WidgetTester tester, String label, String text) async {
  final finder = field(label);
  await tester.ensureVisible(finder);
  await tester.enterText(finder, text);
  await tester.pump();
}

ConsentState consentsWith({required bool health}) => ConsentState({
  ConsentKind.terms: true,
  ConsentKind.privacy: true,
  ConsentKind.healthData: health,
  ConsentKind.analytics: false,
});

/// Chestionarul pe drumul cel mai scurt (fără poze), de la primul pas până la Azi.
Future<void> completeQuestionnaire(WidgetTester tester) async {
  expect(find.text('CE VREI SĂ OBȚII?'), findsOneWidget);
  expect(find.text('1/5'), findsOneWidget);
  await tapVisible(tester, find.text('Continuă'));
  expect(find.text('2/5'), findsOneWidget);
  await tapVisible(tester, find.text('Sari peste, poate mai târziu'));
  for (var i = 0; i < 6; i++) {
    await tester.tap(find.bySemanticsLabel('Fotografiază'));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text('Gata (6)'));
  await tester.pumpAndSettle();
  await tapVisible(tester, find.text('Continuă cu 6 aparate'));
  await tester.tap(find.text('Bară dreaptă'));
  await tester.pumpAndSettle();
  expect(find.text('4/5'), findsOneWidget);
  await tapVisible(tester, find.text('Continuă'));
  expect(find.text('5/5'), findsOneWidget);
  await tapVisible(tester, find.text('Construiește planul'));
  await tapVisible(tester, find.text('Salvează și începe'));
  expect(find.text('SALUT!'), findsOneWidget, reason: 'Azi');
}

void main() {
  setUpAll(loadAppFonts);

  late FakeAccountRepository account;
  late FakeHealthSyncRepository remote;
  setUp(() {
    account = FakeAccountRepository();
    remote = FakeHealthSyncRepository();
  });
  tearDown(() => account.dispose());

  Future<ProviderContainer> pumpFirstLaunch(WidgetTester tester) =>
      pumpForma(tester, services: TestServices(), accountRepository: account, healthSyncRepository: remote);

  Future<void> signIn(WidgetTester tester) async {
    await tapVisible(tester, find.text('Am deja cont'));
    await enter(tester, 'Email', 'andrei@exemplu.ro');
    await enter(tester, 'Parolă', 'parola-buna');
    await tapVisible(tester, find.text('Intră'));
  }

  testWidgets('Bun venit: întâi contul, apoi „Am deja cont” și, discret, „Continuă fără cont”', (tester) async {
    await pumpFirstLaunch(tester);
    expect(find.text('Începe · durează 2 minute'), findsNothing);
    final create = tester.getTopLeft(find.text('Creează cont')).dy;
    final existing = tester.getTopLeft(find.text('Am deja cont')).dy;
    final without = tester.getTopLeft(find.text('Continuă fără cont')).dy;
    expect(create, lessThan(existing));
    expect(existing, lessThan(without));
  });

  testWidgets('fără server: doar „Începe”, ca până acum', (tester) async {
    await pumpForma(tester);
    expect(find.text('Începe · durează 2 minute'), findsOneWidget);
    expect(find.text('Creează cont'), findsNothing);
    expect(find.text('Continuă fără cont'), findsNothing);
  });

  testWidgets('cont nou: ContNou → Acorduri → ConfirmaEmail → planul fără să aștepte; sincronizarea după confirmare', (
    tester,
  ) async {
    final container = await pumpFirstLaunch(tester);

    await tapVisible(tester, find.text('Creează cont'));
    expect(currentPath(container), AppRoutes.accountSignUp);
    expect(find.text('1/3'), findsOneWidget);
    await enter(tester, 'Prenume', 'Andrei');
    await enter(tester, 'Email', 'Andrei@Exemplu.ro');
    await enter(tester, 'Parolă', 'parola-buna');
    await tapVisible(tester, find.text('Caută, ex. Cluj-Napoca'));
    await tester.enterText(
      find.descendant(of: find.byType(LocalitySearchSheet), matching: find.byType(EditableText)),
      'cluj',
    );
    await tester.pump(LocalitySearchSheet.debounce);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cluj-Napoca'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Continuă'));
    expect(find.text('2/3'), findsOneWidget);
    await tapVisible(tester, find.bySemanticsLabel('Accept Termenii și Politica de confidențialitate'));
    await tapVisible(tester, find.bySemanticsLabel('Sunt de acord ca datele de sănătate să fie salvate în cont'));
    await tapVisible(tester, find.text('Creează contul'));

    // ConfirmaEmail: „Continuă cu planul” e butonul principal; emailul rămâne salvat.
    expect(currentPath(container), AppRoutes.accountConfirm);
    expect(find.text('3/3'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Continuă cu planul')).dy,
      lessThan(tester.getTopLeft(find.text('Deschide aplicația de email')).dy),
    );
    expect(
      (await container.read(pendingConfirmationRepositoryProvider).load(now: designNow))?.email,
      'andrei@exemplu.ro',
    );

    await tapVisible(tester, find.text('Continuă cu planul'));
    expect(currentPath(container), AppRoutes.goal);
    await completeQuestionnaire(tester);

    // Până la confirmare: bannerul discret, nimic nu pleacă de pe telefon.
    await tester.pump(healthSyncDebounce);
    await tester.pumpAndSettle();
    expect(find.text('Confirmă-ți emailul'), findsOneWidget);
    expect(find.text('Sincronizarea pornește după confirmare.'), findsOneWidget);
    expect(remote.calls, isEmpty);

    // Bannerul duce la ConfirmaEmail (cu „Deschide aplicația de email” principal: planul există).
    await tapVisible(tester, find.text('Confirmă-ți emailul'));
    expect(currentPath(container), AppRoutes.accountConfirm);
    expect(find.textContaining('andrei@exemplu.ro'), findsWidgets);
    expect(find.text('Continuă cu planul'), findsNothing);
    await tapVisible(tester, find.byType(AppBackButton));
    expect(currentPath(container), AppRoutes.today);

    // Linkul din email deschide contul: datele se leagă de el și pornește sincronizarea.
    account
      ..consents = consentsWith(health: true)
      ..emitUser(const AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true));
    await tester.pump(healthSyncDebounce);
    await tester.pumpAndSettle();
    expect(find.text('Confirmă-ți emailul'), findsNothing);
    expect(container.read(pendingConfirmationProvider), isNull);
    expect(await container.read(pendingConfirmationRepositoryProvider).load(now: designNow), isNull);
    expect(await container.read(healthSyncOwnerRepositoryProvider).load(), 'u1');
    expect(remote.documents.keys, contains(HealthDocumentKind.plan));
  });

  testWidgets('cont existent cu plan: după „Intră”, planul și istoricul vin din cont, direct pe Azi', (tester) async {
    account.consents = consentsWith(health: true);
    const codecs = AppHealthCodecs();
    final accountPlan = designSavedPlan(startedOn: DateTime(2026, 12, 7));
    final workout = workoutOn(DateTime(2026, 12, 9), [exerciseLog(ExerciseId.legPress)], id: 'n1');
    remote.documents[HealthDocumentKind.plan] = RemoteDocument(
      schemaVersion: codecs.planVersion,
      payload: codecs.encodePlan(accountPlan),
    );
    await remote.putWorkouts(codecs.workoutVersion, [
      WorkoutUpload(
        log: workout,
        payload: codecs.encodeWorkout(workout),
        hash: HealthSyncPlanner.fingerprint(codecs.encodeWorkout(workout)),
      ),
    ]);

    final container = await pumpFirstLaunch(tester);
    await signIn(tester);

    expect(currentPath(container), AppRoutes.today);
    expect(find.text('CE VREI SĂ OBȚII?'), findsNothing);
    expect(container.read(savedPlanProvider)?.startedOn, DateTime(2026, 12, 7));
    expect(container.read(workoutHistoryProvider).workouts.map((w) => w.id), ['n1']);
    expect(find.text('Confirmă-ți emailul'), findsNothing);
  });

  testWidgets('cont existent fără plan: după „Intră” urmează chestionarul; „Înapoi” duce la Bun venit', (tester) async {
    account.consents = consentsWith(health: true);
    final container = await pumpFirstLaunch(tester);
    await signIn(tester);
    expect(currentPath(container), AppRoutes.goal);
    expect(find.text('1/5'), findsOneWidget);

    await tapVisible(tester, find.byType(AppBackButton));
    expect(currentPath(container), AppRoutes.welcome);
    // Cu contul deschis, Bun venit duce direct la chestionar.
    expect(find.text('Creează cont'), findsNothing);
    await tapVisible(tester, find.text('Începe · durează 2 minute'));
    await completeQuestionnaire(tester);
    await tester.pump(healthSyncDebounce);
    await tester.pumpAndSettle();
    expect(remote.documents.keys, contains(HealthDocumentKind.plan), reason: 'planul nou ajunge în cont');
  });

  testWidgets('fără cont: planul pe telefon, comunitatea cere cont, Profil oferă „Creează-ți contul”', (tester) async {
    final container = await pumpFirstLaunch(tester);
    await tapVisible(tester, find.text('Continuă fără cont'));
    await completeQuestionnaire(tester);
    await tester.pump(healthSyncDebounce);
    await tester.pumpAndSettle();
    expect(find.text('Confirmă-ți emailul'), findsNothing);
    expect(remote.calls, isEmpty);
    expect(container.read(savedPlanProvider), isNotNull);

    container.read(routerProvider).go(AppRoutes.community);
    await tester.pumpAndSettle();
    expect(find.textContaining('Grupurile sunt doar pentru membrii cu cont'), findsOneWidget);
    await tapVisible(tester, find.text('Creează cont'));
    expect(currentPath(container), AppRoutes.accountSignUp);

    container.read(routerProvider).go(AppRoutes.profile);
    await tester.pumpAndSettle();
    expect(find.text('Creează-ți contul'), findsOneWidget);
  });

  testWidgets('cont creat, neconfirmat, după repornire: Bun venit duce la chestionar, Comunitatea cere confirmarea', (
    tester,
  ) async {
    final container = await pumpForma(
      tester,
      accountRepository: account,
      healthSyncRepository: remote,
      setup: (c) => c.read(pendingConfirmationProvider.notifier).set('andrei@exemplu.ro'),
    );
    expect(find.text('Creează cont'), findsNothing);
    expect(find.text('Începe · durează 2 minute'), findsOneWidget);

    await container.read(savedPlanProvider.notifier).save(designSavedPlan());
    container.read(routerProvider).go(AppRoutes.community);
    await tester.pumpAndSettle();
    expect(find.textContaining('Linkul e în emailul trimis la andrei@exemplu.ro.'), findsOneWidget);
    await tapVisible(tester, find.text('Confirmă-ți emailul'));
    expect(currentPath(container), AppRoutes.accountConfirm);
    expect(find.textContaining('andrei@exemplu.ro'), findsWidgets);
  });

  for (final locale in [const Locale('ro'), const Locale('en')]) {
    testWidgets('încape pe 320×568 cu text mare · ${locale.languageCode}', (tester) async {
      final ro = locale.languageCode == 'ro';
      final container = await pumpForma(
        tester,
        accountRepository: account,
        healthSyncRepository: remote,
        size: const Size(320, 568),
        textScale: 1.3,
        locale: locale,
      );
      expect(find.text(ro ? 'Continuă fără cont' : 'Continue without an account', skipOffstage: false), findsOneWidget);
      expect(tester.takeException(), isNull);

      await container.read(pendingConfirmationProvider.notifier).set('andrei@exemplu.ro');
      container.read(routerProvider).go(AppRoutes.accountConfirm);
      await tester.pumpAndSettle();
      expect(find.text(ro ? 'Continuă cu planul' : 'Continue with your plan', skipOffstage: false), findsOneWidget);
      expect(tester.takeException(), isNull);

      await container.read(savedPlanProvider.notifier).save(designSavedPlan());
      container.read(routerProvider).go(AppRoutes.today);
      await tester.pumpAndSettle();
      expect(find.text(ro ? 'Confirmă-ți emailul' : 'Confirm your email', skipOffstage: false), findsOneWidget);
      container.read(routerProvider).go(AppRoutes.community);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
