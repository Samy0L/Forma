import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/domain/muscle.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/exercise_catalog.dart';
import 'package:forma/features/plan/domain/saved_plan.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/today/domain/today_summary.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

/// Istoricul din spatele Azi.dc.html: patru săptămâni la rând, recorduri în decembrie.
WorkoutHistory designHistory() => WorkoutHistory([
  workoutOn(DateTime(2026, 11, 23), [
    exerciseLog(ExerciseId.machineChestPress, weightKg: 15),
    exerciseLog(ExerciseId.plank, targetAmount: 30),
  ]),
  workoutOn(DateTime(2026, 11, 30), [exerciseLog(ExerciseId.machineChestPress, weightKg: 17.5)]),
  workoutOn(DateTime(2026, 12, 7), [
    exerciseLog(ExerciseId.machineChestPress, weightKg: 17.5),
    exerciseLog(ExerciseId.legPress, weightKg: 60),
  ]),
  workoutOn(DateTime(2026, 12, 9), [exerciseLog(ExerciseId.legPress, weightKg: 65)], session: fullBodyB),
  workoutOn(DateTime(2026, 12, 11), [exerciseLog(ExerciseId.plank, targetAmount: 35)]),
  workoutOn(DateTime(2026, 12, 14), [exerciseLog(ExerciseId.machineChestPress, weightKg: 20)]),
  workoutOn(DateTime(2026, 12, 16), [exerciseLog(ExerciseId.gobletSquat, weightKg: 10)], session: fullBodyB),
]);

void main() {
  final saved = designSavedPlan();
  final now = DateTime(2026, 12, 18, 9, 30);

  TodaySummary compute({WorkoutHistory? history, DateTime? at, SavedPlan? savedPlan}) {
    final s = savedPlan ?? saved;
    return TodaySummary.compute(saved: s, plan: s.generate(), history: history ?? designHistory(), now: at ?? now);
  }

  group('ecranul din design (vineri, 18 decembrie)', () {
    final summary = compute();

    test('banda săptămânii: luni și miercuri bifate, vineri azi', () {
      expect(summary.week.map((d) => d.day), Weekday.values);
      expect([for (final d in summary.week) if (d.done) d.day], [Weekday.monday, Weekday.wednesday]);
      expect([for (final d in summary.week) if (d.isToday) d.day], [Weekday.friday]);
      expect([for (final d in summary.week) if (d.isTraining) d.day], designDays.toList());
    });

    test('„4 săpt. la rând”', () => expect(summary.streakWeeks, 4));

    test('recordurile din decembrie; ultimul: presa de piept 20 kg', () {
      expect(summary.recordsThisMonth, 3);
      expect(summary.lastRecord!.exercise, ExerciseId.machineChestPress);
      expect(summary.lastRecord!.weightKg, 20);
    });

    test('antrenamente în ultimele 4 săptămâni, din 3 zile × 4', () {
      expect(summary.workoutsLast4Weeks, 7);
      expect(summary.plannedLast4Weeks, 12);
    });

    test('cardul: azi, sesiunea A, 6 exerciții; „Picioare, spate”', () {
      final next = summary.next!;
      expect(next.on, DateTime(2026, 12, 18));
      expect(next.session.key, fullBodyA);
      expect(next.exerciseCount, 6);
      final muscles = next.muscles;
      expect(muscles.primaryGroups, [MuscleGroup.legs, MuscleGroup.back]);
      expect(muscles.secondaryGroups, hasLength(2));
      expect(muscles.secondaryGroups.first, MuscleGroup.shoulders);
      expect(muscles.secondaryGroups.any(muscles.primaryGroups.contains), isFalse);
      expect(muscles.primaryMuscles, containsAll([Muscle.chest, Muscle.quads, Muscle.abs]));
      expect(muscles.secondaryMuscles.any(muscles.primaryMuscles.contains), isFalse);
    });

    test('pozele lunare: 1 ianuarie, peste 14 zile', () {
      expect(summary.photoReminder, DateTime(2027));
      expect(summary.daysToPhotos, 14);
      expect(summary.open, isNull);
    });
  });

  group('sesiunea din card', () {
    test('azi făcut → următoarea zi de antrenament (luni)', () {
      final history = designHistory().upsert(workoutOn(DateTime(2026, 12, 18), [exerciseLog(ExerciseId.legPress, weightKg: 65)]));
      final next = compute(history: history).next!;
      expect(next.on, DateTime(2026, 12, 21));
      expect(next.session.day, Weekday.monday);
    });

    test('zi de pauză → următoarea sesiune', () {
      final next = compute(at: DateTime(2026, 12, 15, 12)).next!;
      expect((next.on, next.session.key), (DateTime(2026, 12, 16), fullBodyB));
    });

    test('fără zile de antrenament → fără card', () {
      final none = designSavedPlan(input: designInput(days: const {}));
      expect(compute(savedPlan: none).next, isNull);
    });

    test('antrenamentul rămas deschis nu bifează ziua, dar apare pentru „Continuă”', () {
      final open = workoutOn(DateTime(2026, 12, 18), [exerciseLog(ExerciseId.legPress, weightKg: 65)], open: true);
      final summary = compute(history: designHistory().upsert(open));
      expect(summary.open!.id, open.id);
      expect(summary.week[Weekday.friday.index].done, isFalse);
      expect(summary.next!.on, DateTime(2026, 12, 18));
    });
  });

  test('grupele: doar cele lucrate; o sesiune cu o singură grupă nu are a doua linie', () {
    final abs = SessionMuscles([ExerciseCatalog.byId(ExerciseId.deadBug)]);
    expect(abs.primaryGroups, [MuscleGroup.abs]);
    expect(abs.secondaryGroups, isNot(contains(MuscleGroup.abs)));
    expect(SessionMuscles(const []).primaryGroups, isEmpty);
  });

  group('seria de săptămâni', () {
    final today = DateTime(2026, 12, 18);
    Set<DateTime> days(List<DateTime> list) => list.toSet();

    test('săptămâna curentă fără antrenament nu rupe seria', () {
      expect(TodaySummary.streak(days([DateTime(2026, 12, 9), DateTime(2026, 12, 2)]), today), 2);
    });

    test('o săptămână lipsă rupe seria', () {
      expect(TodaySummary.streak(days([DateTime(2026, 12, 9), DateTime(2026, 11, 25)]), today), 1);
      expect(TodaySummary.streak(days([DateTime(2026, 12, 2)]), today), 0);
      expect(TodaySummary.streak(const {}, today), 0);
    });

    test('duminica e în aceeași săptămână cu lunea dinainte; ora de vară nu contează', () {
      expect(TodaySummary.streak(days([DateTime(2026, 12, 20)]), DateTime(2026, 12, 14)), 1);
      expect(TodaySummary.streak(days([DateTime(2027, 3, 22), DateTime(2027, 3, 28)]), DateTime(2027, 3, 29)), 1);
      expect(TodaySummary.streak(days([DateTime(2027, 3, 23), DateTime(2027, 3, 30)]), DateTime(2027, 4, 4)), 2);
    });
  });

  group('recorduri', () {
    test('prima dată nu e record; la greutatea corpului contează repetările/secundele', () {
      final records = TodaySummary.recordsIn(designHistory());
      expect(records.map((r) => (r.exercise, r.on.day)), [
        (ExerciseId.machineChestPress, 30),
        (ExerciseId.legPress, 9),
        (ExerciseId.plank, 11),
        (ExerciseId.machineChestPress, 14),
      ]);
      expect((records[2].weightKg, records[2].amount), (null, 35));
    });

    test('aceeași greutate ca recordul nu e record nou; antrenamentele deschise contează', () {
      final history = WorkoutHistory([
        workoutOn(DateTime(2026, 12, 1), [exerciseLog(ExerciseId.legPress, weightKg: 60)]),
        workoutOn(DateTime(2026, 12, 3), [exerciseLog(ExerciseId.legPress, weightKg: 60, amounts: [12, 12, 12])]),
        workoutOn(DateTime(2026, 12, 5), [exerciseLog(ExerciseId.legPress, weightKg: 65)], open: true),
      ]);
      expect(TodaySummary.recordsIn(history).map((r) => r.on.day), [5]);
    });
  });

  test('pozele: azi dacă e 1 ale lunii; reminder oprit → nimic', () {
    expect(TodaySummary.nextPhotoDay(DateTime(2027, 2)), DateTime(2027, 2));
    expect(TodaySummary.nextPhotoDay(DateTime(2027, 2, 2)), DateTime(2027, 3));
    final off = SavedPlan(input: saved.input, variant: 0, startedOn: saved.startedOn, monthlyReminder: false);
    final summary = compute(savedPlan: off);
    expect(summary.photoReminder, isNull);
    expect(summary.daysToPhotos, isNull);
  });
}
