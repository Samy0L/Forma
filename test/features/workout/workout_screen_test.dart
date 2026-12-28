import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/plan_replacements.dart';
import 'package:forma/features/plan/domain/saved_plan.dart';
import 'package:forma/features/plan/domain/session_key.dart';
import 'package:forma/features/plan/domain/split_planner.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';
import 'package:forma/features/workout/domain/workout_log.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

/// Ruta curentă, inclusiv cele deschise cu `push`.
String _path(ProviderContainer c) => c.read(routerProvider).state.uri.toString();

WorkoutHistory _history(ProviderContainer c) => c.read(workoutHistoryProvider);

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// Două antrenamente complete la 17,5 kg: azi urcăm la 20 kg (ca în Ghidat.dc.html).
WorkoutHistory _twoAt17() => WorkoutHistory([
  workoutOn(DateTime(2026, 12, 11), [exerciseLog(ExerciseId.machineChestPress, weightKg: 17.5)]),
  workoutOn(DateTime(2026, 12, 14), [exerciseLog(ExerciseId.machineChestPress, weightKg: 17.5)]),
]);

void main() {
  setUpAll(loadAppFonts);
  const friday = '/workout?day=friday';

  testWidgets('„Începe antrenamentul” de pe Azi: încălzirea, ecranul aprins, antrenamentul în istoric', (tester) async {
    final services = TestServices();
    final c = await pumpForma(tester, savedPlan: designSavedPlan(), services: services);
    await _tap(tester, 'Începe antrenamentul');

    expect(_path(c), friday);
    expect(find.text('ÎNCĂLZIRE'), findsOneWidget);
    expect(find.text('Corp întreg A · încălzire'), findsOneWidget);
    expect(find.text('06:00'), findsOneWidget);
    expect(find.text('3 minute de mers pe loc cu genunchii sus, într-un ritm ușor.'), findsOneWidget);
    expect(find.textContaining('bicicletă'), findsNothing, reason: 'sala din design n-are bicicletă');
    expect(find.text('Am terminat încălzirea'), findsOneWidget);
    expect(services.screen.enabled, isTrue);
    expect(_history(c).open, isNotNull);
  });

  testWidgets('antrenamentul în plus reluat la încălzire: tot fără bicicletă, dacă nu e în profil', (tester) async {
    final open = WorkoutLog(
      id: 'extra',
      session: const SessionKey(SessionKind.extra),
      startedAt: designNow,
      exercises: [exerciseLog(ExerciseId.plank, amounts: const [])],
    );
    await pumpForma(tester, savedPlan: designSavedPlan(), history: WorkoutHistory([open]), route: '/workout');
    expect(find.text('ÎNCĂLZIRE'), findsOneWidget);
    expect(find.textContaining('bicicletă'), findsNothing);
    expect(find.text('3 minute de mers pe loc cu genunchii sus, într-un ritm ușor.'), findsOneWidget);
  });

  testWidgets('seriile: stepperele, pauza de 90 s, „Sari peste”, salvarea după fiecare serie', (tester) async {
    var now = designNow;
    final c = await pumpForma(tester, savedPlan: designSavedPlan(), history: _twoAt17(), route: friday, clock: () => now);
    await _tap(tester, 'Sari peste');

    expect(find.text('PRESĂ PIEPT LA APARAT'), findsOneWidget);
    expect(find.text('Corp întreg A · exercițiul 1 din 6'), findsOneWidget);
    expect(find.text('SERIA 1 DIN 3'), findsOneWidget);
    expect(find.text('Data trecută: 10 × 17,5 kg. Azi urcăm la 20 kg.'), findsOneWidget);
    expect(find.bySemanticsLabel('Seria 1, acum: 10 × 20 kg'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Crește greutatea la Presă piept la aparat'));
    await tester.tap(find.bySemanticsLabel('Mai multe repetări la Presă piept la aparat'));
    await tester.pumpAndSettle();
    expect(find.text('22,5 kg', findRichText: true), findsOneWidget);
    expect(find.text('11', findRichText: true), findsOneWidget);

    await _tap(tester, 'Am terminat seria');
    expect(find.text('SERIA 2 DIN 3'), findsOneWidget);
    expect(find.bySemanticsLabel('Seria 1, făcută: 11 × 22,5 kg'), findsOneWidget);
    expect(find.text('Pauză'), findsOneWidget);
    expect(find.text('01:30'), findsOneWidget);
    final saved = _history(c).open!.exercises.first.sets.single;
    expect((saved.amount, saved.weightKg), (11, 22.5));

    now = now.add(const Duration(seconds: 30));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('01:00'), findsOneWidget);

    await _tap(tester, 'Sari peste');
    expect(find.text('Pauză'), findsNothing);
  });

  group('finalul pauzei', () {
    /// Aplicația iese din prim-plan / revine (prin `inactive`, ca pe telefon).
    Future<void> toBackground(WidgetTester tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();
    }

    Future<void> toForeground(WidgetTester tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
    }

    /// Vibrațiile cerute telefonului (`HapticFeedback.vibrate`).
    List<String> recordVibrations(WidgetTester tester) {
      final calls = <String>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        // Atingerile butoanelor folosesc același canal, cu tipul în argument (`lightImpact`).
        if (call.method == 'HapticFeedback.vibrate' && call.arguments == null) calls.add(call.method);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
      return calls;
    }

    testWidgets('cu aplicația deschisă: o vibrație scurtă la final, fără notificare', (tester) async {
      final services = TestServices();
      await pumpForma(tester, services: services, savedPlan: designSavedPlan(), history: _twoAt17(), route: friday);
      final vibrations = recordVibrations(tester);
      await _tap(tester, 'Sari peste');
      await _tap(tester, 'Am terminat seria');
      expect(find.text('Pauză'), findsOneWidget);

      await tester.pump(const Duration(seconds: 89));
      expect(vibrations, isEmpty);
      await tester.pump(const Duration(seconds: 1));
      expect(vibrations, hasLength(1));
      expect(services.rest.schedules, 0);
    });

    testWidgets('„Sari peste”: fără vibrație', (tester) async {
      await pumpForma(tester, savedPlan: designSavedPlan(), history: _twoAt17(), route: friday);
      final vibrations = recordVibrations(tester);
      await _tap(tester, 'Sari peste');
      await _tap(tester, 'Am terminat seria');
      await _tap(tester, 'Sari peste');
      await tester.pump(const Duration(seconds: 100));
      expect(vibrations, isEmpty);
    });

    testWidgets('în fundal: notificarea la finalul pauzei, anulată la revenire', (tester) async {
      var now = designNow;
      final services = TestServices();
      await pumpForma(
        tester,
        services: services,
        savedPlan: designSavedPlan(),
        history: _twoAt17(),
        route: friday,
        clock: () => now,
      );
      final vibrations = recordVibrations(tester);
      await _tap(tester, 'Sari peste');
      await _tap(tester, 'Am terminat seria');

      now = now.add(const Duration(seconds: 20));
      await toBackground(tester);
      expect(services.rest.scheduledAt, designNow.add(const Duration(seconds: 90)));
      expect(services.rest.texts!.title, 'Pauza s-a terminat');
      expect(services.rest.texts!.body, 'Urmează seria 2 din 3: Presă piept la aparat.');
      expect(services.rest.texts!.channelName, 'Pauza dintre serii');

      // Fără vibrație cât aplicația e în fundal (vine notificarea).
      await tester.pump(const Duration(seconds: 80));
      expect(vibrations, isEmpty);

      now = now.add(const Duration(seconds: 80));
      await toForeground(tester);
      expect(services.rest.scheduledAt, isNull);
      expect(services.rest.cancels, 1);
      expect(vibrations, isEmpty);
    });

    testWidgets('în fundal fără pauză: nicio notificare', (tester) async {
      final services = TestServices();
      await pumpForma(tester, services: services, savedPlan: designSavedPlan(), history: _twoAt17(), route: friday);
      await _tap(tester, 'Sari peste');
      await toBackground(tester);
      await toForeground(tester);
      expect((services.rest.schedules, services.rest.cancels), (0, 0));
    });
  });

  testWidgets('după ultima serie: „Exercițiu terminat”, apoi „Următorul exercițiu”', (tester) async {
    await pumpForma(tester, savedPlan: designSavedPlan(), route: friday);
    await _tap(tester, 'Sari peste');
    expect(find.text('Prima dată: învață mișcarea, fără grabă.'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await _tap(tester, 'Am terminat seria');
    }
    expect(find.text('EXERCIȚIU TERMINAT'), findsOneWidget);
    expect(find.text('Pauză'), findsNothing);

    await _tap(tester, 'Următorul exercițiu');
    expect(find.text('Corp întreg A · exercițiul 2 din 6'), findsOneWidget);
    expect(find.text('RAMAT LA SCRIPETE, ȘEZÂND'), findsOneWidget);
  });

  testWidgets('X: seriile rămân, antrenamentul rămâne deschis, Azi îl continuă', (tester) async {
    final services = TestServices();
    final c = await pumpForma(tester, savedPlan: designSavedPlan(), services: services);
    await _tap(tester, 'Începe antrenamentul');
    await _tap(tester, 'Sari peste');
    await _tap(tester, 'Am terminat seria');

    await tester.tap(find.bySemanticsLabel('Închide antrenamentul'));
    await tester.pumpAndSettle();
    expect(_path(c), AppRoutes.today);
    expect(services.screen.enabled, isFalse);
    final open = _history(c).open!;
    expect(open.warmup, WarmupStatus.skipped);
    expect(open.exercises.first.sets, hasLength(1));
    expect(find.text('Continuă antrenamentul'), findsOneWidget);

    await _tap(tester, 'Continuă antrenamentul');
    expect(_path(c), AppRoutes.workout);
    expect(find.text('SERIA 2 DIN 3'), findsOneWidget);
    expect(find.bySemanticsLabel('Seria 1, făcută: 10 × 20 kg'), findsOneWidget);
  });

  testWidgets('tot antrenamentul: „Încheie antrenamentul” îl termină, arată rezumatul, apoi Azi bifează ziua', (
    tester,
  ) async {
    final c = await pumpForma(tester, savedPlan: designSavedPlan(), route: friday);
    await _tap(tester, 'Am terminat încălzirea');
    for (var guard = 0; guard < 40 && find.text('Încheie antrenamentul').evaluate().isEmpty; guard++) {
      final next = find.text('Următorul exercițiu');
      await _tap(tester, next.evaluate().isEmpty ? 'Am terminat seria' : 'Următorul exercițiu');
    }
    expect(find.text('Corp întreg A · exercițiul 6 din 6'), findsOneWidget);
    await _tap(tester, 'Încheie antrenamentul');

    final done = _history(c).workouts.single;
    expect(done.isOpen, isFalse);
    expect(done.warmup, WarmupStatus.done);
    expect(done.exercises.every((e) => e.isDone), isTrue);
    expect(_path(c), AppRoutes.workoutSummaryOf(done.id));
    expect(find.text('ANTRENAMENT TERMINAT'), findsOneWidget);
    // 3 + 3 + 3 + 2 + 3 + 3 serii de lucru; setul de test de la împins umeri nu se numără.
    expect(find.text('17', findRichText: true), findsOneWidget);

    await _tap(tester, 'Gata');
    expect(_path(c), AppRoutes.today);
    expect(find.bySemanticsLabel('Vineri, azi, făcut'), findsOneWidget);
  });

  testWidgets('„Începe seria” la împins umeri: setul de test, apoi greutatea de lucru din el', (tester) async {
    await pumpForma(tester, savedPlan: designSavedPlan(), route: '/workout?day=friday&start=4');
    await _tap(tester, 'Sari peste');
    expect(find.text('Corp întreg A · exercițiul 5 din 6'), findsOneWidget);
    expect(find.text('SET DE TEST'), findsOneWidget);
    expect(find.text('Greutate pe mână'), findsOneWidget);
    expect(
      find.text('Fă câte repetări poți cu formă corectă și oprește-te cu 1–2 repetări înainte să nu mai poți.'),
      findsOneWidget,
    );

    await _tap(tester, 'Am terminat seria');
    expect(find.text('SERIA 1 DIN 3'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Set de test, făcută: 10 × 6 kg')), findsOneWidget);
    expect(find.textContaining('Din setul de test: azi lucrezi cu'), findsOneWidget);
  });

  testWidgets('plank: doar secunde, fără greutate', (tester) async {
    await pumpForma(tester, savedPlan: designSavedPlan(), route: '/workout?day=friday&start=5');
    await _tap(tester, 'Sari peste');
    expect(find.text('Secunde'), findsOneWidget);
    expect(find.text('Greutate'), findsNothing);
    expect(find.text('Înlocuiește'), findsOneWidget);
    expect(find.bySemanticsLabel('Seria 1, acum: 30 s'), findsOneWidget);
  });

  testWidgets('„Cum se face” deschide exercițiul curent', (tester) async {
    final c = await pumpForma(tester, savedPlan: designSavedPlan(), route: friday);
    await _tap(tester, 'Sari peste');
    await _tap(tester, 'Cum se face');
    expect(_path(c), '/exercise/machineChestPress');
  });

  testWidgets('„Doar data viitoare” se aplică la pornire și apoi se consumă', (tester) async {
    final base = designSavedPlan();
    final saved = SavedPlan(
      input: base.input,
      variant: base.variant,
      startedOn: base.startedOn,
      replacements: PlanReplacements.none.withNextTime(
        fullBodyA,
        ExerciseId.machineChestPress,
        ExerciseId.dumbbellBenchPress,
      ),
    );
    final c = await pumpForma(tester, savedPlan: saved, route: friday);
    await _tap(tester, 'Sari peste');
    expect(find.text('ÎMPINS CU GANTERE PE BANCĂ'), findsOneWidget);
    expect(c.read(savedPlanProvider)!.replacements.nextTime, isEmpty);
  });

  testWidgets('fără antrenament deschis, /workout duce la Azi', (tester) async {
    final c = await pumpForma(tester, savedPlan: designSavedPlan(), route: AppRoutes.workout);
    expect(_path(c), AppRoutes.today);
  });

  testWidgets('în engleză', (tester) async {
    await pumpForma(tester, savedPlan: designSavedPlan(), history: _twoAt17(), route: friday, locale: AppLocales.en);
    expect(find.text('WARM-UP'), findsOneWidget);
    await _tap(tester, 'Skip');
    expect(find.text('Full body A · exercise 1 of 6'), findsOneWidget);
    expect(find.text('SET 1 OF 3'), findsOneWidget);
    expect(find.text('Last time: 10 × 17.5 kg. Today we go up to 20 kg.'), findsOneWidget);
    await _tap(tester, 'Set done');
    expect(find.text('Rest'), findsOneWidget);
  });
}
