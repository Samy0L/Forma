import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/workout/domain/personal_records.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/workout_fixtures.dart';
import '../today/today_summary_test.dart' show designHistory;

void main() {
  test('prima dată nu e record; la greutatea corpului contează repetările/secundele', () {
    final records = PersonalRecords.of(designHistory());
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
    expect(PersonalRecords.of(history).map((r) => r.on.day), [5]);
  });

  test('fiecare record ține minte recordul de dinainte: „+2,5 kg”, „+5 s”', () {
    final records = PersonalRecords.of(designHistory());
    final chest = records.last;
    expect((chest.weightKg, chest.previousWeightKg, chest.weightDeltaKg), (20, 17.5, 2.5));
    final plank = records[2];
    expect((plank.amount, plank.previousAmount, plank.amountDelta, plank.weightDeltaKg), (35, 30, 5, null));
  });

  test('recordul știe antrenamentul în care a fost bătut', () {
    final history = designHistory();
    final record = PersonalRecords.of(history).last;
    expect(history.byId(record.workoutId)!.startedAt, record.on);
  });

  test('recordul actual: ultimul bătut la fiecare exercițiu, cel mai recent primul', () {
    final current = PersonalRecords.current(PersonalRecords.of(designHistory()));
    expect(current.map((r) => (r.exercise, r.on.day)), [
      (ExerciseId.machineChestPress, 14),
      (ExerciseId.plank, 11),
      (ExerciseId.legPress, 9),
    ]);
  });

  test('recordul actual: în același antrenament, în ordinea exercițiilor', () {
    final history = WorkoutHistory([
      workoutOn(DateTime(2026, 12, 1), [
        exerciseLog(ExerciseId.legPress, weightKg: 60),
        exerciseLog(ExerciseId.machineChestPress, weightKg: 15),
      ]),
      workoutOn(DateTime(2026, 12, 3), [
        exerciseLog(ExerciseId.legPress, weightKg: 65),
        exerciseLog(ExerciseId.machineChestPress, weightKg: 17.5),
      ]),
    ]);
    final current = PersonalRecords.current(PersonalRecords.of(history));
    expect(current.map((r) => r.exercise), [ExerciseId.legPress, ExerciseId.machineChestPress]);
    expect(PersonalRecords.current(const []), isEmpty);
  });

  test('setul de test nu contează la recorduri', () {
    final day = DateTime(2026, 12, 3, 18);
    final history = WorkoutHistory([
      workoutOn(DateTime(2026, 12, 1), [exerciseLog(ExerciseId.legPress, weightKg: 60)]),
      workoutOn(DateTime(2026, 12, 3), [
        ExerciseLog(
          exercise: ExerciseId.legPress,
          targetSets: 3,
          targetAmount: 10,
          targetWeightKg: 80,
          testSet: true,
          sets: [SetLog(amount: 6, weightKg: 80, kind: SetKind.test, completedAt: day)],
        ),
      ]),
    ]);
    expect(PersonalRecords.of(history), isEmpty);
  });

  test('isBetter: cu greutate contează doar greutatea; fără, repetările', () {
    expect(PersonalRecords.isBetter((20, 8), (17.5, 12)), isTrue);
    expect(PersonalRecords.isBetter((20, 12), (20, 8)), isFalse);
    expect(PersonalRecords.isBetter((null, 15), (null, 12)), isTrue);
    expect(PersonalRecords.isBetter((2, 5), (null, 30)), isTrue);
  });
}
