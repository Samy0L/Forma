import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/workout/domain/progression.dart';
import 'package:forma/features/workout/domain/workout_hint.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/workout_fixtures.dart';

void main() {
  final at = DateTime(2026, 12, 18, 10);
  ExerciseLog fresh({bool testSet = false, double? kg = 20}) => ExerciseLog(
    exercise: ExerciseId.machineChestPress,
    targetSets: 3,
    targetAmount: 10,
    targetWeightKg: kg,
    testSet: testSet,
  );

  test('prima dată la exercițiu', () {
    const target = ExerciseTarget(sets: 3, amount: 10, weightKg: 20, reason: TargetReason.firstTime);
    expect(WorkoutHint.of(log: fresh(), target: target, stepKg: 2.5), isA<FirstTimeHint>());
  });

  test('„Data trecută: 10 × 17,5 kg. Azi urcăm la 20 kg.”', () {
    final last = exerciseLog(ExerciseId.machineChestPress, weightKg: 17.5).lastWorkSet;
    final target = ExerciseTarget(sets: 3, amount: 10, weightKg: 20, reason: TargetReason.increase, last: last);
    final hint = WorkoutHint.of(log: fresh(), target: target, stepKg: 2.5) as LastTimeHint;
    expect(hint.increase, isTrue);
    expect(hint.last.weightKg, 17.5);
    expect(hint.targetWeightKg, 20);
  });

  test('setul de test: întâi instrucțiunea, apoi greutatea de lucru calculată din el', () {
    const target = ExerciseTarget(sets: 3, amount: 10, weightKg: 6, testSet: true, reason: TargetReason.testSet);
    final log = fresh(testSet: true, kg: 6);
    expect(WorkoutHint.of(log: log, target: target, stepKg: 2), isA<TestSetHint>());

    final afterTest = log.withSet(SetLog(amount: 15, weightKg: 6, kind: SetKind.test, completedAt: at));
    final hint = WorkoutHint.of(log: afterTest, target: target, stepKg: 2) as FromTestHint;
    expect(hint.weightKg, afterTest.nextWeightKg(2));
  });

  test('la greutatea corpului, ținta e în repetări', () {
    final last = exerciseLog(ExerciseId.pushUp, targetAmount: 8).lastWorkSet;
    final target = ExerciseTarget(sets: 3, amount: 9, reason: TargetReason.increase, last: last);
    final hint = WorkoutHint.of(log: fresh(kg: null), target: target, stepKg: null) as LastTimeHint;
    expect(hint.targetWeightKg, isNull);
    expect(hint.targetAmount, 9);
  });
}
