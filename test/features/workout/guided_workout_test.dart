import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/exercise_catalog.dart';
import 'package:forma/features/plan/domain/plan_generator.dart';
import 'package:forma/features/workout/domain/guided_workout.dart';
import 'package:forma/features/workout/domain/progression.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

void main() {
  final plan = PlanGenerator.generate(designInput());
  final monday = plan.sessions.first;
  final t0 = DateTime(2026, 12, 18, 18);

  GuidedWorkout start({WorkoutHistory? history, int startAt = 0}) => GuidedWorkout.start(
    id: 'w-1',
    session: monday,
    history: history ?? WorkoutHistory.empty,
    now: t0,
    startAt: startAt,
  );

  /// Toate seriile exercițiului curent, cu pauza sărită.
  GuidedWorkout finishExercise(GuidedWorkout g, DateTime at) {
    var state = g;
    while (!state.isExerciseDone) {
      state = state.completeSet(at).skipRest();
    }
    return state;
  }

  group('pornire și încălzire', () {
    test('începe cu încălzirea; exercițiile au ținta din progresie', () {
      final g = start();
      expect(g.phase, WorkoutPhase.warmup);
      expect(g.log.exercises.map((e) => e.exercise), monday.exercises.map((e) => e.exercise.id));
      expect((g.exercise.id, g.weightKg, g.amount, g.setNumber), (ExerciseId.machineChestPress, 20.0, 10, 1));
      expect(g.log.session, fullBodyA);
    });

    test('cronometrul încălzirii: 6 min, apoi 0', () {
      final g = start();
      expect(g.warmupRemaining(t0), const Duration(minutes: 6));
      expect(g.warmupRemaining(t0.add(const Duration(minutes: 2, seconds: 15))), const Duration(minutes: 3, seconds: 45));
      expect(g.warmupRemaining(t0.add(const Duration(minutes: 9))), Duration.zero);
    });

    test('„Am terminat încălzirea” și „Sari peste” trec la exerciții', () {
      expect(start().finishWarmup().phase, WorkoutPhase.exercise);
      expect(start().finishWarmup().log.warmup, WarmupStatus.done);
      expect(start().skipWarmup().log.warmup, WarmupStatus.skipped);
    });

    test('progresia din istoric: 2 antrenamente complete la 17,5 → azi 20', () {
      final history = WorkoutHistory([
        workoutOn(DateTime(2026, 12, 7), [exerciseLog(ExerciseId.machineChestPress, weightKg: 17.5)]),
        workoutOn(DateTime(2026, 12, 11), [exerciseLog(ExerciseId.machineChestPress, weightKg: 17.5)]),
      ]);
      expect(start(history: history).weightKg, 20);
    });
  });

  group('serii și pauză', () {
    final g = start().skipWarmup();

    test('„Am terminat seria” salvează valorile din steppere și pornește pauza de 90 s', () {
      final after = g.adjustWeight(1).adjustAmount(-2).completeSet(t0);
      final set = after.exerciseLog.sets.single;
      expect((set.amount, set.weightKg, set.kind), (8, 22.5, SetKind.work));
      expect(after.setNumber, 2);
      expect(after.restRemaining(t0), const Duration(seconds: 90));
      expect(after.restRemaining(t0.add(const Duration(seconds: 30))), const Duration(seconds: 60));
      expect(after.isResting(t0.add(const Duration(seconds: 90))), isFalse);
      expect(after.restRemaining(t0.add(const Duration(seconds: 91))), isNull);
      // Seria următoare pornește de la valorile de acum: greutatea rămâne, repetările revin la țintă.
      expect((after.weightKg, after.amount), (22.5, 10));
    });

    test('„Sari peste” oprește pauza', () {
      final resting = g.completeSet(t0);
      expect(resting.skipRest().restRemaining(t0), isNull);
    });

    test('o serie terminată în pauză oprește pauza; după ultima serie nu e pauză', () {
      var s = g.completeSet(t0);
      s = s.completeSet(t0.add(const Duration(seconds: 20)));
      expect(s.exerciseLog.workSetCount, 2);
      expect(s.restRemaining(t0.add(const Duration(seconds: 20))), const Duration(seconds: 90));
      s = s.completeSet(t0.add(const Duration(seconds: 40)));
      expect(s.isExerciseDone, isTrue);
      expect(s.restEndsAt, isNull);
      expect(s.setNumber, 3, reason: '„Seria 3 din 3” rămâne pe ecran');
      expect(s.completeSet(t0.add(const Duration(minutes: 1))).exerciseLog.sets.length, 3, reason: 'fără serii în plus');
    });

    test('steppere: pasul aparatului, nu sub 0; repetări 1–50; secunde din 5 în 5', () {
      expect(g.adjustWeight(-1).weightKg, 17.5);
      expect(g.adjustWeight(-20).weightKg, 0);
      expect(g.adjustAmount(-30).amount, 1);
      expect(g.adjustAmount(60).amount, 50);
      final plank = g.goTo(5);
      expect((plank.isHold, plank.isWeighted, plank.amount), (true, false, 30));
      expect(plank.adjustAmount(1).amount, 35);
      expect(plank.adjustAmount(-10).amount, 5);
      expect(plank.adjustWeight(1).weightKg, isNull);
      final set = plank.completeSet(t0).exerciseLog.sets.single;
      expect((set.amount, set.weightKg), (30, null));
    });

    test('setul de test: nu e numărat, apoi greutatea de lucru e calculată din el', () {
      final press = g.goTo(4);
      expect((press.exercise.id, press.isTestSetNext, press.weightKg), (ExerciseId.dumbbellShoulderPress, true, 6.0));
      final afterTest = press.adjustWeight(1).adjustAmount(10).completeSet(t0);
      final test = afterTest.exerciseLog.sets.single;
      expect((test.kind, test.amount, test.weightKg), (SetKind.test, 20, 8.0));
      expect(afterTest.isTestSetNext, isFalse);
      expect(afterTest.setNumber, 1);
      expect(afterTest.weightKg, 10, reason: '8 kg × 20 rep. → 10 kg pe mână');
      expect(afterTest.amount, 10);
      expect(afterTest.isResting(t0), isTrue);
    });
  });

  group('exerciții', () {
    final g = start().skipWarmup();

    test('„Următorul exercițiu” sare peste cele terminate și revine la cele rămase', () {
      var s = g.goTo(4);
      s = finishExercise(s, t0);
      s = s.nextExercise(t0);
      expect(s.current, 5);
      s = finishExercise(s, t0).nextExercise(t0);
      expect(s.current, 0, reason: 'după ultimul, primul neterminat');
      expect((s.weightKg, s.amount), (20.0, 10));
    });

    test('după ultimul exercițiu terminat, antrenamentul se termină', () {
      var s = g;
      for (var i = 0; i < monday.exercises.length; i++) {
        s = finishExercise(s, t0).nextExercise(t0.add(const Duration(minutes: 40)));
      }
      expect(s.phase, WorkoutPhase.finished);
      expect(s.log.finishedAt, t0.add(const Duration(minutes: 40)));
      expect(s.log.isComplete, isTrue);
      expect(s.log.activeTime, const Duration(minutes: 40));
    });

    test('înlocuire doar azi: seriile făcute rămân la exercițiul vechi', () {
      final s = g.completeSet(t0).skipRest();
      final target = Progression.target(
        planned: PlanGenerator.planExercise(ExerciseCatalog.byId(ExerciseId.dumbbellBenchPress), designInput()),
        history: const [],
      );
      final replaced = s.replaceCurrent(ExerciseId.dumbbellBenchPress, target);
      expect(replaced.exercise.id, ExerciseId.dumbbellBenchPress);
      expect(replaced.exerciseLog.replacedFrom, ExerciseId.machineChestPress);
      expect(replaced.exerciseLog.sets, isEmpty);
      expect(replaced.setNumber, 1);
      expect(replaced.log.abandoned.single.exercise, ExerciseId.machineChestPress);
      expect(replaced.weightKg, target.weightKg);
      // Fără serii, exercițiul vechi nu rămâne în istoric.
      expect(g.replaceCurrent(ExerciseId.dumbbellBenchPress, target).log.abandoned, isEmpty);
    });
  });

  group('X, continuare, timp', () {
    test('X: seriile rămân, antrenamentul rămâne deschis, timpul activ se adună', () {
      final s = start().skipWarmup().completeSet(t0.add(const Duration(minutes: 8)));
      final left = s.leave(t0.add(const Duration(minutes: 10)));
      expect(left.isOpen, isTrue);
      expect(left.activeTime, const Duration(minutes: 10));
      expect(left.exercises.first.sets.length, 1);

      final later = t0.add(const Duration(hours: 2));
      final resumed = GuidedWorkout.resume(left, now: later);
      expect(resumed.phase, WorkoutPhase.exercise, reason: 'încălzirea nu se repetă');
      expect(resumed.current, 0);
      expect(resumed.setNumber, 2);
      expect(resumed.elapsed(later.add(const Duration(minutes: 2, seconds: 48))), const Duration(minutes: 12, seconds: 48));
      expect(resumed.restEndsAt, isNull);
    });

    test('continuă de la primul exercițiu neterminat', () {
      var s = start().skipWarmup();
      s = finishExercise(s, t0).nextExercise(t0);
      s = finishExercise(s, t0);
      final resumed = GuidedWorkout.resume(s.leave(t0), now: t0);
      expect(resumed.current, 2);
    });

    test('pornire de la un exercițiu anume („Începe seria” din Exercițiu)', () {
      expect(start(startAt: 3).current, 3);
      expect(start(startAt: 99).current, monday.exercises.length - 1);
    });

    test('„Încheie” termină antrenamentul cu ce s-a făcut', () {
      final s = start().skipWarmup().completeSet(t0).finish(t0.add(const Duration(minutes: 5)));
      expect(s.phase, WorkoutPhase.finished);
      expect(s.log.isComplete, isFalse);
      expect(s.log.counts, isTrue);
      expect(s.restEndsAt, isNull);
    });
  });
}
