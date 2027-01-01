import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/nutrition/data/nutrition_repository.dart';
import 'package:forma/features/nutrition/presentation/nutrition_controller.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart' show PhotoAngle;
import 'package:forma/features/photos/data/photo_repository.dart';
import 'package:forma/features/photos/presentation/photo_providers.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/plan/presentation/schedule_controller.dart';
import 'package:forma/features/sync/data/health_sync_owner_repository.dart';
import 'package:forma/features/sync/data/health_sync_repository.dart';
import 'package:forma/features/sync/domain/health_sync.dart';
import 'package:forma/features/sync/presentation/account_binding.dart';
import 'package:forma/features/sync/presentation/account_switch_screen.dart';
import 'package:forma/features/sync/presentation/health_sync_controller.dart';
import 'package:forma/features/workout/domain/workout_log.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';

import '../../support/app_harness.dart';
import '../../support/fake_account_repository.dart';
import '../../support/fake_health_sync_repository.dart';
import '../../support/nutrition_fixtures.dart';
import '../../support/plan_fixtures.dart';
import '../../support/touch_targets.dart';
import '../../support/workout_fixtures.dart';

String currentPath(ProviderContainer container) =>
    container.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation;

Finder field(String label) =>
    find.descendant(of: find.widgetWithText(AppTextField, label), matching: find.byType(EditableText));

ConsentState consentsWith({required bool health}) => ConsentState({
  ConsentKind.terms: true,
  ConsentKind.privacy: true,
  ConsentKind.healthData: health,
  ConsentKind.analytics: false,
});

const oldAccount = 'u0';
const newUser = AccountUser(id: 'u1', email: 'maria@exemplu.ro', emailConfirmed: true);

const photosNote = 'Pozele de progres nu sunt în cont: după ștergere nu mai pot fi recuperate.';

void main() {
  setUpAll(loadAppFonts);

  late FakeAccountRepository account;
  late FakeHealthSyncRepository remote;
  late InMemoryPhotoRepository photos;
  setUp(() {
    account = FakeAccountRepository();
    remote = FakeHealthSyncRepository();
    photos = InMemoryPhotoRepository();
  });
  tearDown(() => account.dispose());

  final history = WorkoutHistory([
    workoutOn(DateTime(2026, 12, 14), [exerciseLog(ExerciseId.legPress, weightKg: 40)], id: 'w1'),
    workoutOn(DateTime(2026, 12, 16), [exerciseLog(ExerciseId.legPress, weightKg: 42)], id: 'w2'),
  ]);

  Future<void> addPhotos() async {
    for (final angle in [PhotoAngle.front, PhotoAngle.side]) {
      await photos.save(angle: angle, takenAt: DateTime(2026, 12, 14), image: Uint8List.fromList([1, 2, 3]));
    }
  }

  /// Telefonul cu datele contului vechi (plan, 2 antrenamente, 2 poze).
  Future<ProviderContainer> pumpPhone(
    WidgetTester tester, {
    String? route,
    String? owner = oldAccount,
    bool withData = true,
  }) async {
    if (withData) await addPhotos();
    return pumpForma(
      tester,
      savedPlan: withData ? designSavedPlan() : null,
      history: withData ? history : null,
      nutrition: withData ? designNutrition() : null,
      nutritionJournal: withData ? designJournal() : null,
      photoRepository: photos,
      route: route,
      accountRepository: account,
      healthSyncRepository: remote,
      healthSyncOwner: owner,
    );
  }

  Future<void> signIn(WidgetTester tester) async {
    await tester.enterText(field('Email'), 'maria@exemplu.ro');
    await tester.enterText(field('Parolă'), 'parola-buna');
    await tapVisible(tester, find.text('Intră'));
  }

  group('intrarea cu alt cont', () {
    testWidgets('„Intră” cu alt cont: ecranul de alegere, cu ce e pe telefon, fără nicio sincronizare', (tester) async {
      account.consents = consentsWith(health: true);
      final container = await pumpPhone(tester, route: AppRoutes.accountSignIn);
      await signIn(tester);

      expect(currentPath(container), AppRoutes.accountSwitch);
      expect(find.text('ALT CONT PE ACEST TELEFON'), findsOneWidget);
      expect(find.textContaining('Ai intrat ca maria@exemplu.ro.'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^Antrenamente\s+2$')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^Poze de progres\s+2$')), findsOneWidget);
      expect(find.text(photosNote), findsOneWidget);
      checkTouchTargets(
        tester,
        find.descendant(of: find.byType(AccountSwitchScreen), matching: find.byType(Scrollable)).first,
        {},
        within: find.byType(AccountSwitchScreen),
      );

      // Nicio altă rută până la o alegere.
      container.read(routerProvider).go(AppRoutes.today);
      await tester.pump(healthSyncDebounce);
      await tester.pumpAndSettle();
      expect(currentPath(container), AppRoutes.accountSwitch);
      expect(remote.calls, isEmpty, reason: 'datele contului vechi nu ajung în contul nou');
      expect(container.read(healthSyncProvider).state, HealthSyncState.otherAccount);
    });

    testWidgets('„Renunță”: iese din contul nou, datele de pe telefon rămân', (tester) async {
      final container = await pumpPhone(tester, route: AppRoutes.accountSignIn);
      await signIn(tester);
      await tapVisible(tester, find.text('Renunță'));

      expect(account.calls, contains('signOut'));
      expect(currentPath(container), AppRoutes.profile);
      expect(container.read(savedPlanProvider), isNotNull);
      expect(container.read(workoutHistoryProvider).workouts, hasLength(2));
      expect(await photos.list(), hasLength(2));
      expect(await container.read(healthSyncOwnerRepositoryProvider).load(), oldAccount);
    });

    testWidgets('„Folosește contul nou”: avertisment, apoi datele vechi se șterg și vin cele ale contului nou', (
      tester,
    ) async {
      account.consents = consentsWith(health: true);
      // Contul nou are deja un plan (început pe 7 decembrie) și un antrenament.
      const codecs = AppHealthCodecs();
      final accountPlan = designSavedPlan(startedOn: DateTime(2026, 12, 7));
      final accountWorkout = workoutOn(DateTime(2026, 12, 9), [exerciseLog(ExerciseId.legPress)], id: 'n1');
      remote.documents[HealthDocumentKind.plan] = RemoteDocument(
        schemaVersion: codecs.planVersion,
        payload: codecs.encodePlan(accountPlan),
      );
      await remote.putWorkouts(codecs.workoutVersion, [
        WorkoutUpload(
          log: accountWorkout,
          payload: codecs.encodeWorkout(accountWorkout),
          hash: HealthSyncPlanner.fingerprint(codecs.encodeWorkout(accountWorkout)),
        ),
      ]);
      remote.calls.clear();

      final container = await pumpPhone(tester, route: AppRoutes.accountSignIn);
      await signIn(tester);
      await tapVisible(tester, find.text('Folosește contul nou'));

      // Avertismentul: ce se șterge, pozele nu sunt în cont, ce rămâne în contul vechi.
      expect(find.text('ȘTERGI DATELE DE PE ACEST TELEFON?'), findsOneWidget);
      expect(find.text(photosNote), findsNWidgets(2));
      expect(find.text('Ce era sincronizat rămâne în contul vechi.'), findsOneWidget);
      await tapVisible(tester, find.text('Înapoi'));
      expect(container.read(savedPlanProvider), isNotNull, reason: '„Înapoi” nu șterge nimic');
      expect(currentPath(container), AppRoutes.accountSwitch);

      await tapVisible(tester, find.text('Folosește contul nou'));
      await tapVisible(tester, find.text('Șterge și folosește contul nou'));

      expect(await photos.list(), isEmpty);
      expect(container.read(photoLibraryProvider).value, isEmpty);
      expect(container.read(savedPlanProvider)?.startedOn, DateTime(2026, 12, 7), reason: 'planul contului nou');
      expect(container.read(workoutHistoryProvider).workouts.map((w) => w.id), ['n1'], reason: 'fără îmbinare');
      expect(container.read(scheduleChangesProvider).skips, isEmpty);
      expect(await container.read(healthSyncOwnerRepositoryProvider).load(), newUser.id);
      expect(container.read(accountBindingProvider), AccountBinding.ok);
      expect(remote.workouts.keys, ['n1'], reason: 'antrenamentele vechi nu ajung în contul nou');
      expect(container.read(nutritionSettingsProvider), isNull);
      expect(container.read(nutritionJournalProvider).isEmpty, isTrue);
      expect(remote.nutritionDays, isEmpty, reason: 'nici nutriția');
      expect(remote.documents.keys, isNot(contains(HealthDocumentKind.nutrition)));
      expect(currentPath(container), AppRoutes.today);
    });

    testWidgets('cont deja deschis la pornire (ex. după confirmarea emailului): tot ecranul de alegere', (
      tester,
    ) async {
      account.emitUser(newUser);
      final container = await pumpPhone(tester);
      expect(currentPath(container), AppRoutes.accountSwitch);
      expect(container.read(accountBindingProvider), AccountBinding.conflict);
    });

    testWidgets('telefon fără date: contul nou le ia fără întrebări', (tester) async {
      final container = await pumpPhone(tester, route: AppRoutes.accountSignIn, withData: false);
      await signIn(tester);
      expect(currentPath(container), AppRoutes.goal, reason: 'fără plan în cont: chestionarul');
      expect(await container.read(healthSyncOwnerRepositoryProvider).load(), newUser.id);
    });

    testWidgets('date fără niciun cont: le ia primul cont care intră', (tester) async {
      final container = await pumpPhone(tester, route: AppRoutes.accountSignIn, owner: null);
      await signIn(tester);
      expect(currentPath(container), AppRoutes.today);
      expect(await container.read(healthSyncOwnerRepositoryProvider).load(), newUser.id);
    });
  });

  group('deconectarea', () {
    Future<ProviderContainer> pumpSignedIn(WidgetTester tester, {required bool health}) {
      account
        ..consents = consentsWith(health: health)
        ..emitUser(newUser);
      return pumpPhone(tester, route: AppRoutes.profile, owner: newUser.id);
    }

    testWidgets('întrebarea, implicit „Păstrează”: datele rămân pe telefon, legate de cont', (tester) async {
      final container = await pumpSignedIn(tester, health: false);
      await tapVisible(tester, find.text('Deconectează-te'));
      expect(find.text('ȘTERGI DATELE DE ANTRENAMENT DE PE ACEST TELEFON?'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^Antrenamente\s+2$')), findsOneWidget);
      expect(find.text(photosNote), findsOneWidget);
      expect(
        find.text('Fără acordul pentru datele de sănătate, nimic nu e în cont: ștergerea e definitivă.'),
        findsOneWidget,
      );
      // „Păstrează” e butonul principal (primul).
      expect(
        tester.getTopLeft(find.text('Păstrează')).dy,
        lessThan(tester.getTopLeft(find.text('Șterge de pe telefon')).dy),
      );

      await tapVisible(tester, find.text('Păstrează'));
      expect(account.calls, contains('signOut'));
      expect(container.read(savedPlanProvider), isNotNull);
      expect(await photos.list(), hasLength(2));
      expect(await container.read(healthSyncOwnerRepositoryProvider).load(), newUser.id);
    });

    testWidgets('închisă fără alegere: nu se întâmplă nimic', (tester) async {
      final container = await pumpSignedIn(tester, health: false);
      await tapVisible(tester, find.text('Deconectează-te'));
      await tapVisible(tester, find.bySemanticsLabel('Închide'));
      expect(account.calls, isNot(contains('signOut')));
      expect(container.read(savedPlanProvider), isNotNull);
    });

    testWidgets('„Șterge de pe telefon”: ultimele date pleacă în cont, apoi totul se șterge de pe telefon', (
      tester,
    ) async {
      final container = await pumpSignedIn(tester, health: true);
      await tapVisible(tester, find.text('Deconectează-te'));
      expect(find.text('Ce e sincronizat rămâne în cont și revine când intri din nou.'), findsOneWidget);
      await tapVisible(tester, find.text('Șterge de pe telefon'));

      expect(remote.workouts.keys, unorderedEquals(['w1', 'w2']));
      expect(remote.nutritionDays, hasLength(1));
      expect(container.read(nutritionSettingsProvider), isNull);
      expect(container.read(nutritionJournalProvider).isEmpty, isTrue);
      expect(await container.read(nutritionRepositoryProvider).loadSettings(), isNull);
      expect(await container.read(nutritionRepositoryProvider).loadJournal(), isNull);
      expect(account.calls, contains('signOut'));
      expect(container.read(savedPlanProvider), isNull);
      expect(container.read(workoutHistoryProvider).workouts, isEmpty);
      expect(await photos.list(), isEmpty);
      expect(await container.read(healthSyncOwnerRepositoryProvider).load(), isNull);
      expect(currentPath(container), AppRoutes.welcome);
    });
  });

  for (final locale in [const Locale('ro'), const Locale('en')]) {
    testWidgets('încape pe 320×568 cu text mare · ${locale.languageCode}', (tester) async {
      await addPhotos();
      account.emitUser(newUser);
      final container = await pumpForma(
        tester,
        savedPlan: designSavedPlan(),
        history: history,
        photoRepository: photos,
        accountRepository: account,
        healthSyncRepository: remote,
        healthSyncOwner: oldAccount,
        size: const Size(320, 568),
        textScale: 1.3,
        locale: locale,
      );
      expect(currentPath(container), AppRoutes.accountSwitch);
      final ro = locale.languageCode == 'ro';
      await tapVisible(tester, find.text(ro ? 'Folosește contul nou' : 'Use the new account'));
      expect(tester.takeException(), isNull);
      await tapVisible(tester, find.text(ro ? 'Înapoi' : 'Back'));

      // Foaia de la deconectare, cu contul legat.
      await container.read(healthSyncOwnerRepositoryProvider).save(newUser.id);
      await container.read(accountBindingProvider.notifier).check();
      container.read(routerProvider).go(AppRoutes.profile);
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text(ro ? 'Deconectează-te' : 'Sign out'));
      expect(find.text(ro ? 'Păstrează' : 'Keep'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('telefonul e „fără date” doar fără plan, antrenamente și poze (pozele nenumărate contează)', () {
    expect(const LocalDataSummary(hasPlan: false, workouts: 0, photos: 0).isEmpty, isTrue);
    expect(const LocalDataSummary(hasPlan: true, workouts: 0, photos: 0).isEmpty, isFalse);
    expect(const LocalDataSummary(hasPlan: false, workouts: 1, photos: 0).isEmpty, isFalse);
    expect(const LocalDataSummary(hasPlan: false, workouts: 0, photos: 3).isEmpty, isFalse);
    expect(const LocalDataSummary(hasPlan: false, workouts: 0, photos: null).isEmpty, isFalse);
    expect(const LocalDataSummary(hasPlan: false, workouts: 0, photos: 0, hasNutrition: true).isEmpty, isFalse);
  });
}
