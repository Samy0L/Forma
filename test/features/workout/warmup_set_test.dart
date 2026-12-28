import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/locale_provider.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/exercise_catalog.dart';
import 'package:forma/features/plan/domain/plan_generator.dart';
import 'package:forma/features/plan/domain/weekly_plan.dart';
import 'package:forma/features/workout/domain/guided_workout.dart';
import 'package:forma/features/workout/domain/personal_records.dart';
import 'package:forma/features/workout/domain/warmup_set.dart';
import 'package:forma/features/workout/domain/workout_log.dart';
import 'package:forma/features/workout/domain/workout_summary.dart';
import 'package:forma/features/workout/presentation/workout_history_controller.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

void main() {
  setUpAll(loadAppFonts);
  final t0 = DateTime(2026, 12, 18, 18);
  // Fără „Nu știu încă”: niciun set de test.
  final strength = {...designStrength}..remove(ExerciseId.dumbbellShoulderPress);
  final input = designInput(strength: strength);
  final monday = PlanGenerator.generate(input).sessions.first;

  GuidedWorkout start(PlannedSession session, {int startAt = 0}) => GuidedWorkout.start(
    id: 'w',
    session: session,
    history: WorkoutHistory.empty,
    now: t0,
    startAt: startAt,
  ).skipWarmup();

  double? kg(ExerciseId id, double? work) => WarmupSet.weightKg(ExerciseCatalog.byId(id), work);

  test('jumătate din greutatea de lucru, rotunjită la pasul aparatului', () {
    expect(kg(ExerciseId.machineChestPress, 20), 10);
    expect(kg(ExerciseId.machineChestPress, 22.5), 12.5, reason: '11,25 → 12,5');
    expect(kg(ExerciseId.machineChestPress, 25), 12.5);
    expect(kg(ExerciseId.legPress, 65), 35, reason: 'pas de 5: 32,5 → 35');
    expect(kg(ExerciseId.dumbbellBenchPress, 10), 6, reason: 'pas de 2: 5 → 6 pe mână');
    expect(kg(ExerciseId.barbellBenchPress, 60), 30);
  });

  test('cel puțin minimul aparatului; fără serie când nu există ceva mai ușor', () {
    expect(kg(ExerciseId.barbellBenchPress, 30), 20, reason: 'bara goală');
    expect(kg(ExerciseId.barbellBenchPress, 20), isNull, reason: 'se lucrează deja cu bara goală');
    expect(kg(ExerciseId.ezBarSkullCrusher, 15), 10, reason: 'bara EZ goală');
    expect(kg(ExerciseId.dumbbellLateralRaise, 2), isNull);
    expect(kg(ExerciseId.machineChestPress, 2.5), isNull);
  });

  test('greutatea corpului: fără serie de încălzire', () {
    expect(kg(ExerciseId.pushUp, null), isNull);
    final bodyweight = PlanGenerator.generate(designInput(equipment: const {}, strength: const {})).sessions.first;
    var g = start(bodyweight);
    for (var i = 0; i < bodyweight.exercises.length; i++) {
      g = g.goTo(i);
      expect(g.isWarmupSetNext, isFalse);
    }
  });

  test('o serie de 8 la primul exercițiu, apoi pauza și seria 1 la greutatea de lucru', () {
    final g = start(monday);
    expect((g.isWarmupSetNext, g.weightKg, g.amount), (true, 10.0, 8));
    final after = g.adjustWeight(1).completeSet(t0);
    expect(after.isWarmupSetNext, isFalse);
    expect((after.weightKg, after.amount, after.setNumber), (20.0, 10, 1));
    expect(after.isResting(t0), isTrue);
    expect(after.log.allLogs.every((e) => e.sets.isEmpty), isTrue, reason: 'nu intră în istoric');
    expect(after.warmupSetDone, (exercise: ExerciseId.machineChestPress, amount: 8, weightKg: 12.5));
    expect(after.goTo(1).isWarmupSetNext, isFalse, reason: 'doar una pe antrenament');
  });

  test('„Sari peste”: direct la seria 1, fără pauză; nu revine la alt exercițiu', () {
    final g = start(monday).skipWarmupSet();
    expect((g.isWarmupSetNext, g.weightKg, g.amount, g.isResting(t0)), (false, 20.0, 10, false));
    expect(g.goTo(2).isWarmupSetNext, isFalse);
  });

  test('după exerciții cu greutatea corpului, vine la primul cu greutate', () {
    final plank = start(monday, startAt: 5);
    expect((plank.isWarmupSetNext, plank.isWeighted), (false, false));
    final next = plank.completeSet(t0).goTo(2);
    expect((next.exercise.id, next.isWarmupSetNext), (ExerciseId.legPress, true));
  });

  test('după o serie de lucru cu greutate nu mai apare, nici la reluare', () {
    final g = start(monday).skipWarmupSet().completeSet(t0);
    expect(GuidedWorkout.resume(g.leave(t0), now: t0).isWarmupSetNext, isFalse);
  });

  test('antrenamentul cu set de test: nicio serie de încălzire, la niciun exercițiu', () {
    final withTest = PlanGenerator.generate(designInput()).sessions.first;
    var g = start(withTest);
    expect(g.log.exercises.any((e) => e.testSet), isTrue);
    for (var i = 0; i < withTest.exercises.length; i++) {
      expect(g.goTo(i).isWarmupSetNext, isFalse);
    }
    g = g.goTo(4).completeSet(t0);
    expect(g.isWarmupSetNext, isFalse, reason: 'nici după setul de test');
  });

  test('nu intră la serii, volum sau recorduri', () {
    WorkoutLog run(GuidedWorkout first) {
      var g = first;
      while (!g.isExerciseDone) {
        g = g.completeSet(t0).skipRest();
      }
      return g.finish(t0.add(const Duration(minutes: 40))).log;
    }

    // Seria de încălzire urcată intenționat peste greutatea de lucru: tot nu contează.
    final warm = run(start(monday).adjustWeight(20).completeSet(t0).skipRest());
    final plain = run(start(monday).skipWarmupSet());
    expect(warm.exercises.first.sets, hasLength(3));
    final before = workoutOn(DateTime(2026, 12, 11), [exerciseLog(ExerciseId.machineChestPress, weightKg: 17.5)]);
    int sets(WorkoutLog log) => log.allLogs.fold(0, (n, e) => n + e.workSetCount);
    List<double?> records(WorkoutLog log) => [
      for (final r in PersonalRecords.of(WorkoutHistory([before, log]))) r.weightKg,
    ];
    expect(sets(warm), sets(plain));
    expect(WorkoutSummary.volumeOf(warm), WorkoutSummary.volumeOf(plain));
    expect(records(warm), [20.0]);
    expect(records(plain), [20.0]);
    expect(warm.exercises.first.workingWeightKg, 20);
    expect(warm.exercises.first.sets.map((s) => s.weightKg).toSet(), {20.0});
  });

  for (final (locale, title, skip, done) in [
    (AppLocales.ro, 'SERIE DE ÎNCĂLZIRE', 'Sari peste', 'Am terminat seria'),
    (AppLocales.en, 'WARM-UP SET', 'Skip', 'Set done'),
  ]) {
    testWidgets('Ghidat: seria, rândul din listă, „$skip” · ${locale.languageCode}', (tester) async {
      Future<void> tap(String text) async {
        await tester.tap(find.text(text));
        await tester.pumpAndSettle();
      }

      for (final size in const [Size(390, 844), Size(320, 568)]) {
        final c = await pumpForma(
          tester,
          savedPlan: designSavedPlan(input: input),
          route: '/workout?day=friday',
          locale: locale,
          size: size,
          textScale: 1.3,
        );
        await tap(skip);
        expect(find.text(title), findsOneWidget);
        await tap(done);
        expect(tester.takeException(), isNull);
        expect(find.text(title), findsNothing);
        expect(c.read(workoutHistoryProvider).open!.hasWork, isFalse);
        await tester.pumpWidget(const SizedBox.shrink());

        await pumpForma(tester, savedPlan: designSavedPlan(input: input), route: '/workout?day=friday', locale: locale, size: size);
        await tap(skip);
        await tap(skip);
        expect(find.text(title), findsNothing);
        expect(find.text(skip), findsNothing, reason: 'fără pauză');
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }
}
