import 'package:forma/features/plan/domain/week_schedule.dart';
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

  /// [nextPhotos]: ziua următoarelor poze (din `PhotoSchedule`); planul din design a început luni,
  /// 14 decembrie, fără poze, deci luni, 11 ianuarie.
  TodaySummary compute({WorkoutHistory? history, DateTime? at, SavedPlan? savedPlan, DateTime? nextPhotos}) {
    final s = savedPlan ?? saved;
    return TodaySummary.compute(
      saved: s,
      plan: s.generate(),
      history: history ?? designHistory(),
      now: at ?? now,
      nextPhotos: nextPhotos ?? DateTime(2027, 1, 11),
    );
  }

  group('ecranul din design (vineri, 18 decembrie)', () {
    final summary = compute();

    test('banda săptămânii: luni și miercuri bifate, vineri azi', () {
      expect(summary.week.map((d) => d.day), Weekday.values);
      expect(
        [
          for (final d in summary.week)
            if (d.done) d.day,
        ],
        [Weekday.monday, Weekday.wednesday],
      );
      expect(
        [
          for (final d in summary.week)
            if (d.isToday) d.day,
        ],
        [Weekday.friday],
      );
      expect([
        for (final d in summary.week)
          if (d.isTraining) d.day,
      ], designDays.toList());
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

    test('următoarele poze: luni, 11 ianuarie, peste 24 de zile', () {
      expect(summary.photoReminder, DateTime(2027, 1, 11));
      expect(summary.daysToPhotos, 24);
      expect(summary.open, isNull);
    });
  });

  group('sesiunea din card', () {
    test('azi făcut → următoarea zi de antrenament (luni)', () {
      final history = designHistory().upsert(
        workoutOn(DateTime(2026, 12, 18), [exerciseLog(ExerciseId.legPress, weightKg: 65)]),
      );
      final next = compute(history: history).next!;
      expect(next.on, DateTime(2026, 12, 21));
      expect(next.session.day, Weekday.monday);
    });

    test('zi de pauză → următoarea sesiune', () {
      // Marți, 15: istoricul se oprește la luni (miercuri încă nu s-a întâmplat).
      final untilMonday = WorkoutHistory(designHistory().workouts.where((w) => w.startedAt.day != 16).toList());
      final next = compute(history: untilMonday, at: DateTime(2026, 12, 15, 12)).next!;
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

  test('pozele: azi → 0 zile; reminder oprit → nimic', () {
    expect(compute(nextPhotos: DateTime(2026, 12, 18)).daysToPhotos, 0);
    final off = SavedPlan(input: saved.input, variant: 0, startedOn: saved.startedOn, photoReminder: false);
    final summary = compute(savedPlan: off);
    expect(summary.photoReminder, isNull);
    expect(summary.daysToPhotos, isNull);
  });

  group('programul schimbat (Mută, Sari peste)', () {
    // Marți, 15: luni făcut, miercuri încă nu.
    final tuesday = DateTime(2026, 12, 15, 9);
    WorkoutHistory untilMonday() =>
        WorkoutHistory(designHistory().workouts.where((w) => w.startedAt.day != 16).toList());

    TodaySummary withChanges(ScheduleChanges changes, {DateTime? at, WorkoutHistory? history}) => TodaySummary.compute(
      saved: saved,
      plan: saved.generate(),
      history: history ?? untilMonday(),
      now: at ?? tuesday,
      changes: changes,
    );

    test('miercuri sărită: în bandă e sărită, iar vineri vine sesiunea de miercuri', () {
      final summary = withChanges(ScheduleChanges(skips: {DateTime(2026, 12, 16)}));
      final wednesday = summary.week[Weekday.wednesday.index];
      expect((wednesday.skipped, wednesday.isTraining), (true, false));
      expect((summary.next!.on, summary.next!.session.day), (DateTime(2026, 12, 18), Weekday.wednesday));
    });

    test('miercuri mutată pe marți: azi e zi de antrenament', () {
      final summary = withChanges(ScheduleChanges(moves: {DateTime(2026, 12, 16): DateTime(2026, 12, 15)}));
      expect(
        [
          for (final d in summary.week)
            if (d.isTraining) d.day,
        ],
        [Weekday.monday, Weekday.tuesday, Weekday.friday],
      );
      expect((summary.next!.on, summary.next!.session.day), (DateTime(2026, 12, 15), Weekday.wednesday));
    });

    test('toată săptămâna sărită: următoarea sesiune e lunea viitoare, iar pauza e folosită', () {
      final history = WorkoutHistory(
        designHistory().workouts.where((w) => w.startedAt.isBefore(DateTime(2026, 12, 14))).toList(),
      );
      final summary = withChanges(
        ScheduleChanges(skips: {DateTime(2026, 12, 14), DateTime(2026, 12, 16), DateTime(2026, 12, 18)}),
        history: history,
      );
      expect(summary.next!.on, DateTime(2026, 12, 21));
      expect(summary.streakWeeks, 3);
      expect(summary.streak.lastPause, DateTime(2026, 12, 14));
      expect(summary.nextPauseFrom, DateTime(2027, 1, 11));
    });

    test('o singură zi sărită, cu sesiuni rămase: pauza nu e încă folosită', () {
      final history = WorkoutHistory(
        designHistory().workouts.where((w) => w.startedAt.isBefore(DateTime(2026, 12, 14))).toList(),
      );
      final summary = withChanges(ScheduleChanges(skips: {DateTime(2026, 12, 14)}), history: history);
      expect(summary.nextPauseFrom, isNull);
      expect(summary.streakWeeks, 3);
    });
  });
}
