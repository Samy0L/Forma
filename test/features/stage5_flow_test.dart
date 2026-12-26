import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/core/domain/app_version.dart';
import 'package:forma/core/widgets/widgets.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/presentation/locality_search_sheet.dart';
import 'package:forma/features/app_update/data/app_requirements_repository.dart';
import 'package:forma/features/catalog/domain/catalog_corrections.dart';
import 'package:forma/features/community/data/community_directory.dart';
import 'package:forma/features/community/data/community_test_data.dart';
import 'package:forma/features/community/data/group_request_repository.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/community/domain/group_request.dart';
import 'package:forma/features/community/presentation/community_providers.dart';
import 'package:forma/features/exercise/data/clip_cache.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/presentation/plan_l10n.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/plan/domain/week_schedule.dart';
import 'package:forma/features/plan/presentation/schedule_controller.dart';
import 'package:forma/features/sync/data/health_sync_repository.dart';
import 'package:forma/features/today/presentation/session_options_sheet.dart';
import 'package:forma/features/sync/domain/health_sync.dart';
import 'package:forma/features/sync/presentation/health_sync_controller.dart';
import 'package:forma/features/workout/domain/workout_log.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';
import 'package:forma/l10n/app_localizations.dart';

import '../support/app_harness.dart';
import '../support/fake_account_repository.dart';
import '../support/fake_file_saver.dart';
import '../support/fake_health_sync_repository.dart';
import '../support/plan_fixtures.dart';
import '../support/workout_fixtures.dart';
import 'account/account_first_flow_test.dart' show completeQuestionnaire, consentsWith, currentPath, enter;

/// Testele de flux ale Etapei 5 (pasul 16): fiecare drum mare, prin ecrane, cu atingeri reale și
/// depozitele din memorie, fără rețea.
void main() {
  setUpAll(loadAppFonts);

  final l10n = lookupAppLocalizations(const Locale('ro'));
  const confirmed = AccountUser(id: 'u1', email: 'andrei@exemplu.ro', emailConfirmed: true);

  late FakeAccountRepository account;
  late FakeHealthSyncRepository remote;
  setUp(() {
    account = FakeAccountRepository();
    remote = FakeHealthSyncRepository();
    addTearDown(account.dispose);
  });

  Future<void> tab(WidgetTester tester, String label) async {
    await tester.tap(find.descendant(of: find.byType(AppTabBar), matching: find.text(label)));
    await tester.pumpAndSettle();
  }

  /// Exercițiul arătat acum în Ghidat (titlul mare, cu majuscule).
  ExerciseId? shownExercise() {
    for (final id in ExerciseId.values) {
      if (find.text(id.name(l10n).toUpperCase()).evaluate().isNotEmpty) return id;
    }
    return null;
  }

  /// Ghidat până la capăt: încălzirea sărită, toate seriile, „Încheie antrenamentul”. [onExercise]
  /// se cheamă o dată la fiecare exercițiu nou.
  Future<void> finishWorkout(WidgetTester tester, {Future<void> Function(ExerciseId id)? onExercise}) async {
    await tester.tap(find.text('Sari peste'));
    await tester.pumpAndSettle();
    final seen = <ExerciseId>{};
    for (var guard = 0; guard < 60; guard++) {
      final id = shownExercise();
      if (onExercise != null && id != null && seen.add(id)) await onExercise(id);
      final set = find.text('Am terminat seria');
      final next = find.text('Următorul exercițiu');
      if (set.evaluate().isNotEmpty) {
        await tester.tap(set);
      } else if (next.evaluate().isNotEmpty) {
        await tester.tap(next);
      } else {
        break;
      }
      await tester.pumpAndSettle();
    }
    await tapVisible(tester, find.text('Încheie antrenamentul'));
    expect(find.text('ANTRENAMENT TERMINAT'), findsOneWidget);
  }

  testWidgets('1 · cont nou → acorduri → confirmare → chestionar → plan → primul antrenament → rezumat', (
    tester,
  ) async {
    final container = await pumpForma(tester, accountRepository: account, healthSyncRepository: remote);

    await tapVisible(tester, find.text('Creează cont'));
    await enter(tester, 'Prenume', 'Andrei');
    await enter(tester, 'Email', 'andrei@exemplu.ro');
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
    await tapVisible(tester, find.bySemanticsLabel('Accept Termenii și Politica de confidențialitate'));
    await tapVisible(tester, find.bySemanticsLabel('Sunt de acord ca datele de sănătate să fie salvate în cont'));
    await tapVisible(tester, find.text('Creează contul'));
    expect(account.calls, contains('signUp:andrei@exemplu.ro'));
    expect(currentPath(container), AppRoutes.accountConfirm);

    // Linkul din email, deschis pe telefon: contul e confirmat, urmează chestionarul.
    account
      ..consents = consentsWith(health: true)
      ..emitUser(confirmed);
    await tester.pumpAndSettle();
    expect(currentPath(container), AppRoutes.goal);
    await completeQuestionnaire(tester);
    expect(find.text('Confirmă-ți emailul'), findsNothing);
    await tester.pump(healthSyncDebounce);
    await tester.pumpAndSettle();
    expect(remote.documents.keys, contains(HealthDocumentKind.plan), reason: 'planul ajunge în cont');

    await tapVisible(tester, find.text('Începe antrenamentul'));
    await finishWorkout(tester);
    final log = container.read(workoutHistoryProvider).workouts.single;
    expect(log.isOpen, isFalse);
    expect(currentPath(container), startsWith('/workout-summary/'));
    await tapVisible(tester, find.text('Gata'));
    expect(currentPath(container), AppRoutes.today);

    await tester.pump(healthSyncDebounce);
    await tester.pumpAndSettle();
    expect(remote.workouts.keys, contains(log.id), reason: 'antrenamentul ajunge în cont');
  });

  testWidgets('2 · telefon nou: „Am deja cont” → planul și istoricul aduse din cont', (tester) async {
    account.consents = consentsWith(health: true);
    const codecs = AppHealthCodecs();
    final plan = designSavedPlan(startedOn: DateTime(2026, 12, 7));
    final workout = workoutOn(DateTime(2026, 12, 16, 18), [exerciseLog(ExerciseId.legPress)], id: 'w-miercuri');
    remote.documents[HealthDocumentKind.plan] = RemoteDocument(
      schemaVersion: codecs.planVersion,
      payload: codecs.encodePlan(plan),
    );
    await remote.putWorkouts(codecs.workoutVersion, [
      WorkoutUpload(
        log: workout,
        payload: codecs.encodeWorkout(workout),
        hash: HealthSyncPlanner.fingerprint(codecs.encodeWorkout(workout)),
      ),
    ]);

    final container = await pumpForma(tester, accountRepository: account, healthSyncRepository: remote);
    await tapVisible(tester, find.text('Am deja cont'));
    await enter(tester, 'Email', 'andrei@exemplu.ro');
    await enter(tester, 'Parolă', 'parola-buna');
    await tapVisible(tester, find.text('Intră'));

    expect(currentPath(container), AppRoutes.today);
    expect(find.text('CE VREI SĂ OBȚII?'), findsNothing, reason: 'fără chestionar: planul vine din cont');
    expect(container.read(savedPlanProvider)?.startedOn, DateTime(2026, 12, 7));
    expect(find.bySemanticsLabel('Miercuri, făcut'), findsOneWidget, reason: 'banda săptămânii de pe Azi');

    await tab(tester, 'Progres');
    expect(find.bySemanticsLabel('Miercuri, 16 decembrie, antrenament făcut'), findsOneWidget);
    await tab(tester, 'Profil');
    expect(find.text('ANDREI P.'), findsOneWidget);
  });

  testWidgets('3 · Comunitate: vârsta → cererea de grup → altă localitate → grup → mesaj → raportare', (tester) async {
    account.emitUser(confirmed);
    final p = account.profile;
    account.profile = AccountProfile(
      firstName: p.firstName,
      lastName: p.lastName,
      phone: p.phone,
      email: p.email,
      locality: account.localities.firstWhere((l) => l.name == 'Florești'),
      avatar: p.avatar,
      memberSince: DateTime(2026, 10, 1),
    );
    final directory = TestCommunityDirectory(const CommunityZone(id: 'f', city: 'Florești', members: null, groups: []));
    final requests = InMemoryGroupRequestRepository(
      state: const GroupRequestState(hasGroups: false, pendingByOther: false),
    );
    final container = await pumpForma(
      tester,
      savedPlan: designSavedPlan(),
      accountRepository: account,
      communityDirectory: directory,
      groupRequestRepository: requests,
    );

    await tab(tester, 'Comunitate');
    await tester.tap(find.text('Alege anul'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('1995'), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('1995'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuă'));
    await tester.pumpAndSettle();
    expect(account.profile.ageGroup, AgeGroup.atLeast18, reason: 'doar categoria ajunge în profil');

    // Zona nu are grupuri: cererea.
    expect(find.text('ÎNCĂ NU EXISTĂ UN GRUP ÎN FLOREȘTI'), findsOneWidget);
    await tapVisible(tester, find.text('Cere grupul Florești'));
    expect(requests.calls, ['request:false']);
    expect(find.text('Cerere trimisă'), findsOneWidget);

    // Altă localitate (din Profil), care are grupuri.
    directory.zone = CommunityTestData.zone;
    await tab(tester, 'Profil');
    await tapVisible(tester, find.bySemanticsLabel(RegExp(r'^Localitate, Florești')));
    await tester.enterText(
      find.descendant(of: find.byType(LocalitySearchSheet), matching: find.byType(EditableText)),
      'cluj',
    );
    await tester.pump(LocalitySearchSheet.debounce);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cluj-Napoca').last);
    await tester.pumpAndSettle();
    expect(account.profile.locality.name, 'Cluj-Napoca');
    await tab(tester, 'Comunitate');

    await tapVisible(tester, find.text('Intră în grup'));
    expect(find.textContaining('Cluj-Napoca  · 128 de membri', findRichText: true), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'Vin și eu sâmbătă!');
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Trimite'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accept regulile'));
    await tester.pumpAndSettle();
    expect(find.text('Vin și eu sâmbătă!'), findsOneWidget);

    await tester.longPress(find.textContaining('Fabricii'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spam sau reclamă'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Raportează'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Fabricii'), findsNothing);
    expect(container.read(communitySettingsProvider).reported, hasLength(1));
  });

  testWidgets(
    '4 · Profil: acordurile retrase (sincronizarea și statisticile se opresc), exportul, ștergerea contului',
    (tester) async {
      final telemetry = TestTelemetry();
      final saver = FakeFileSaver();
      account
        ..consents = ConsentState({
          ConsentKind.terms: true,
          ConsentKind.privacy: true,
          ConsentKind.healthData: true,
          ConsentKind.analytics: true,
        })
        ..emitUser(confirmed);
      final container = await pumpForma(
        tester,
        savedPlan: designSavedPlan(),
        history: WorkoutHistory([
          workoutOn(DateTime(2026, 12, 16, 18), [exerciseLog(ExerciseId.legPress)], id: 'w1'),
        ]),
        accountRepository: account,
        healthSyncRepository: remote,
        healthSyncOwner: confirmed.id,
        telemetry: telemetry,
        fileSaver: saver,
      );
      await tester.pump(healthSyncDebounce);
      await tester.pumpAndSettle();
      expect(telemetry.analytics.calls, ['start']);
      expect(remote.workouts.keys, contains('w1'), reason: 'cu acord, istoricul e în cont');

      await tab(tester, 'Profil');
      await tapVisible(tester, find.bySemanticsLabel(RegExp(r'^Acorduri, ')));
      await tapVisible(tester, find.bySemanticsLabel('Sunt de acord ca datele de sănătate să fie salvate în cont'));
      await tapVisible(tester, find.bySemanticsLabel('Statistici anonime'));
      await tapVisible(tester, find.text('Salvează acordurile'));
      expect(account.recorded.last, {ConsentKind.healthData: false, ConsentKind.analytics: false});
      await tester.pump(healthSyncDebounce);
      await tester.pumpAndSettle();
      expect(telemetry.analytics.calls, ['start', 'stop']);
      expect(telemetry.crashes.calls.last, 'stop');
      expect(telemetry.files.wipes, 1, reason: 'id-urile anonime se șterg');

      // Fără acord, nimic nu mai pleacă în cont.
      final before = remote.calls.length;
      final week = container.read(currentWeekScheduleProvider)!;
      await container.read(scheduleChangesProvider.notifier).skip(week.slots.firstWhere(week.canChange));
      await tester.pump(healthSyncDebounce);
      await tester.pumpAndSettle();
      expect(remote.calls.skip(before).where((c) => c.startsWith('put')), isEmpty);

      await tapVisible(tester, find.text('Exportă datele mele'));
      await tapVisible(tester, find.text('Descarcă fișierul'));
      expect(saver.saved.single.fileName, 'forma-export-2026-12-18.json');
      expect((saver.lastJson['phone']! as Map)['progress_photos_included'], isFalse);
      await tapVisible(tester, find.byType(AppBackButton));

      await tapVisible(tester, find.text('Șterge contul'));
      await enterVisible(
        tester,
        find.descendant(
          of: find.widgetWithText(AppTextField, 'Scrie ȘTERGE ca să confirmi'),
          matching: find.byType(EditableText),
        ),
        'ȘTERGE',
      );
      await tapVisible(tester, find.text('Șterge contul definitiv'));
      expect(account.calls, contains('deleteAccount'));
      expect(find.text('Creează-ți contul'), findsOneWidget);
      expect(container.read(savedPlanProvider), isNotNull, reason: 'fără bifă, datele rămân pe telefon');
    },
  );

  testWidgets('5 · actualizarea obligatorie: blochează și antrenamentul deschis, apoi îl lasă neatins', (tester) async {
    const installed = AppVersion(1, 2, 0, 7);
    final requirements = InMemoryAppRequirementsRepository();
    final container = await pumpForma(
      tester,
      savedPlan: designSavedPlan(),
      appRequirements: requirements,
      installedVersion: installed,
    );
    await tapVisible(tester, find.text('Începe antrenamentul'));
    final open = container.read(workoutHistoryProvider).open;
    expect(open, isNotNull);

    // Minimul a crescut din panou: la revenirea în aplicație, totul se blochează.
    requirements.android = '1.3.0';
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('ACTUALIZEAZĂ APLICAȚIA'), findsOneWidget);
    expect(find.text('Planul, antrenamentele și pozele rămân pe telefon.'), findsOneWidget);
    expect(find.text('Sari peste'), findsNothing, reason: 'Ghidat nu se mai vede');

    requirements.android = '1.2.0';
    await tester.tap(find.text('Verifică din nou'));
    await tester.pumpAndSettle();
    expect(find.text('ACTUALIZEAZĂ APLICAȚIA'), findsNothing);
    expect(find.text('Sari peste'), findsOneWidget, reason: 'înapoi în Ghidat, de unde a rămas');
    expect(container.read(workoutHistoryProvider).open?.id, open!.id);
  });

  testWidgets('6 · planul flexibil: antrenament în plus până la rezumat, mută, sari peste', (tester) async {
    final container = await pumpForma(tester, savedPlan: designSavedPlan());
    final friday = DateTime(2026, 12, 18);
    final saturday = DateTime(2026, 12, 19);

    // Din opțiunile sesiunii de azi: antrenamentul în plus, până la rezumat.
    await tapVisible(tester, find.text('Mută sau sari peste'));
    await tapVisible(tester, find.text('Antrenament în plus'));
    expect(currentPath(container), AppRoutes.extraWorkout);
    await tapVisible(tester, find.text('Începe'));
    await finishWorkout(tester);
    final extra = container.read(workoutHistoryProvider).workouts.last;
    expect((extra.isExtra, extra.isOpen), (true, false));
    await tapVisible(tester, find.text('Gata'));
    expect(currentPath(container), AppRoutes.today);
    expect(container.read(scheduleChangesProvider), ScheduleChanges.none, reason: 'programul planificat rămâne');

    // Sesiunea de vineri: „Mută pe altă zi” → sâmbătă.
    await tapVisible(tester, find.text('Mută sau sari peste'));
    await tapVisible(tester, find.text('Mută pe altă zi'));
    await tapVisible(tester, find.bySemanticsLabel(RegExp('^Sâmbătă 19')));
    await tapVisible(tester, find.text('Mută pe sâmbătă'));
    expect(container.read(scheduleChangesProvider).moves, {friday: saturday});
    expect(find.textContaining('MÂINE'), findsOneWidget);

    // Sâmbătă, din opțiunile sesiunii mutate: „Sari peste”. Cardul trece la luni, iar ziua e sărită.
    final slot = container.read(currentWeekScheduleProvider)!.slotOn(saturday)!;
    unawaited(showSessionOptions(tester.element(find.byType(Scrollable).first), session: slot.session!, on: saturday));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.descendant(of: find.byType(SessionOptionsSheet), matching: find.text('Sari peste')));
    expect(container.read(scheduleChangesProvider).skips, isNotEmpty);
    expect(find.textContaining('LUNI'), findsOneWidget, reason: 'cardul arată sesiunea de luni');
  });

  testWidgets('7 · Ghidat complet fără internet: clipul din cache și silueta fără clip', (tester) async {
    final catalog = CatalogCorrections.parse({
      'version': 3,
      'exercises': [
        for (final (id, revision) in [('dumbbell_shoulder_press', 2), ('leg_press', 1)])
          {
            'id': id,
            'clip': {
              'revision': revision,
              'loop_ms': 8000,
              'reps': 2,
              'up_ms': 1000,
              'down_ms': 2000,
              'first_phase': 'up',
              'cues': <Object>[],
            },
          },
      ],
    });
    // Doar clipul împinsului e în cache; al presei nu poate fi descărcat (fără internet): silueta.
    final clips = InMemoryClipRepository({ExerciseId.dumbbellShoulderPress: File('dumbbell_shoulder_press_r2.mp4')});
    final played = <String>[];
    final container = await pumpForma(
      tester,
      savedPlan: designSavedPlan(),
      catalog: catalog,
      clipRepository: clips,
      clipAnimation: (file, fallback) => _RecordingClip(file, played),
    );

    final checked = <ExerciseId, String>{};
    await tapVisible(tester, find.text('Începe antrenamentul'));
    await finishWorkout(
      tester,
      onExercise: (id) async {
        if (id != ExerciseId.dumbbellShoulderPress && id != ExerciseId.legPress) return;
        await tapVisible(tester, find.text('Cum se face'));
        checked[id] = find.bySemanticsLabel(RegExp(r'^Clip în buclă')).evaluate().isNotEmpty
            ? 'clip'
            : find.bySemanticsLabel(RegExp(r'^Silueta cu mușchii')).evaluate().isNotEmpty
            ? 'siluetă'
            : 'nimic';
        await tapVisible(tester, find.byType(AppBackButton));
      },
    );
    expect(checked, {ExerciseId.legPress: 'siluetă', ExerciseId.dumbbellShoulderPress: 'clip'});
    expect(played, everyElement('dumbbell_shoulder_press_r2.mp4'));
    expect(clips.requests.map((r) => r.$1), containsAll([ExerciseId.legPress, ExerciseId.dumbbellShoulderPress]));
    final log = container.read(workoutHistoryProvider).workouts.last;
    expect((log.isOpen, log.exercises.every((e) => e.isDone)), (false, true));
  });
}

/// În locul clipului adevărat (fără video în testele de widget): ține minte fișierul redat.
class _RecordingClip extends ExerciseAnimation {
  _RecordingClip(this.file, this.played);

  final File file;
  final List<String> played;

  @override
  Widget build(BuildContext context, ExerciseLoop loop) {
    played.add(file.path);
    return const SizedBox.expand();
  }
}
