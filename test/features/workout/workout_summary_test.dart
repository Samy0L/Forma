import 'package:forma/features/plan/domain/split_planner.dart';
import 'package:forma/features/plan/domain/session_key.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/workout/domain/personal_records.dart';
import 'package:forma/features/workout/domain/workout_log.dart';
import 'package:forma/features/workout/domain/workout_summary.dart';

import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';
import '../today/today_summary_test.dart' show designHistory;

final DateTime friday = DateTime(2026, 12, 18);

/// Sesiunea de vineri din design, terminată: presa de piept și plank-ul sunt recorduri.
WorkoutLog fridayWorkout() => workoutOn(friday, [
  exerciseLog(ExerciseId.machineChestPress, weightKg: 22.5), // înainte: 20
  exerciseLog(ExerciseId.seatedCableRow, targetAmount: 12, weightKg: 25), // prima dată
  exerciseLog(ExerciseId.legPress, weightKg: 65), // la fel ca înainte
  exerciseLog(ExerciseId.dumbbellLunge, targetSets: 2, targetAmount: 8, weightKg: 6), // 2 × 6 kg, pe picior
  ExerciseLog(
    exercise: ExerciseId.dumbbellShoulderPress,
    targetSets: 3,
    targetAmount: 10,
    targetWeightKg: 6,
    testSet: true,
    sets: [
      SetLog(amount: 12, weightKg: 6, kind: SetKind.test, completedAt: friday),
      for (var i = 0; i < 3; i++) SetLog(amount: 10, weightKg: 6, completedAt: friday),
    ],
  ),
  exerciseLog(ExerciseId.plank, targetAmount: 40), // înainte: 35 s
], id: 'friday');

WorkoutSummary summaryOf(WorkoutLog log, {WorkoutHistory? before}) => WorkoutSummary.of(
  log: log,
  history: (before ?? designHistory()).upsert(log),
  plan: designSavedPlan().generate(),
  today: friday,
);

void main() {
  group('sesiunea de vineri din design', () {
    final summary = summaryOf(fridayWorkout());

    test('seriile de lucru, fără setul de test', () => expect(summary.sets, 3 + 3 + 3 + 2 + 3 + 3));

    test('volumul: ambele mâini la gantere, ambele picioare la fandări, fără plank', () {
      const chest = 22.5 * 10 * 3;
      const row = 25.0 * 12 * 3;
      const legs = 65.0 * 10 * 3;
      const lunges = 6.0 * 2 * 2 * 8 * 2;
      const shoulders = 6.0 * 2 * 10 * 3;
      expect(summary.volumeKg, chest + row + legs + lunges + shoulders);
      expect(summary.volumeKg, 4269);
    });

    test('recordurile: presa de piept +2,5 kg și plank-ul +5 s', () {
      expect(summary.records.map((r) => r.exercise), [ExerciseId.machineChestPress, ExerciseId.plank]);
      final chest = summary.records.first;
      expect((chest.weightKg, chest.previousWeightKg, chest.weightDeltaKg), (22.5, 20, 2.5));
      final plank = summary.records.last;
      expect((plank.weightKg, plank.amount, plank.previousAmount, plank.amountDelta), (null, 40, 35, 5));
    });

    test('aceleași recorduri ca pe Azi', () {
      final history = designHistory().upsert(fridayWorkout());
      final onAzi = PersonalRecords.of(history).where((r) => r.on == fridayWorkout().startedAt);
      expect(summary.records.map((r) => r.exercise), onAzi.map((r) => r.exercise));
    });

    test('următorul antrenament: luni, 21 decembrie (vinerea e făcută)', () {
      expect(summary.next!.session.day, Weekday.monday);
      expect(summary.next!.on, DateTime(2026, 12, 21));
    });

    test('durata: 45 min', () => expect(summary.minutes, 45));
  });

  test('durata se rotunjește la minut', () {
    expect(WorkoutSummary.minutesOf(const Duration(minutes: 41, seconds: 29)), 41);
    expect(WorkoutSummary.minutesOf(const Duration(minutes: 41, seconds: 30)), 42);
    expect(WorkoutSummary.minutesOf(Duration.zero), 0);
  });

  test('exercițiul înlocuit pe parcurs: seriile lui intră la serii și la volum', () {
    final abandoned = exerciseLog(ExerciseId.legPress, weightKg: 60, amounts: [10]);
    final log = workoutOn(friday, [
      exerciseLog(ExerciseId.gobletSquat, weightKg: 10, replacedFrom: ExerciseId.legPress),
    ], id: 'swap').copyWith(abandoned: [abandoned]);
    final summary = summaryOf(log, before: WorkoutHistory.empty);
    expect(summary.sets, 3 + 1);
    expect(summary.volumeKg, 10.0 * 10 * 3 + 60 * 10);
  });

  test('fără istoric nu e niciun record (prima dată nu se pune)', () {
    expect(summaryOf(fridayWorkout(), before: WorkoutHistory.empty).records, isEmpty);
  });

  test('antrenamentele de după nu contează la recorduri', () {
    final later = workoutOn(DateTime(2026, 12, 19), [exerciseLog(ExerciseId.machineChestPress, weightKg: 30)]);
    final summary = summaryOf(fridayWorkout(), before: designHistory().upsert(later));
    expect(summary.records.map((r) => r.exercise), contains(ExerciseId.machineChestPress));
  });

  test('cu aceeași greutate și mai multe repetări nu e record (ca pe Azi)', () {
    final log = workoutOn(friday, [
      exerciseLog(ExerciseId.legPress, weightKg: 65, amounts: [12, 12, 12]),
    ]);
    expect(summaryOf(log).records, isEmpty);
  });

  test('după un antrenament în plus, sesiunea de azi din plan rămâne următoarea', () {
    final extra = workoutOn(
      friday,
      [exerciseLog(ExerciseId.plank)],
      session: const SessionKey(SessionKind.extra),
      id: 'extra',
    );
    final summary = summaryOf(extra);
    expect((summary.next!.on, summary.next!.session.day), (DateTime(2026, 12, 18), Weekday.friday));
  });
}
