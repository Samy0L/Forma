import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/community/domain/workout_share.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/workout_fixtures.dart';

void main() {
  test('fără antrenamente terminate nu e nimic de partajat', () {
    expect(WorkoutShare.latest(WorkoutHistory.empty), isNull);
    final open = workoutOn(DateTime(2026, 12, 14), [exerciseLog(ExerciseId.legPress, weightKg: 40)], open: true);
    expect(WorkoutShare.latest(WorkoutHistory([open])), isNull);
  });

  test('cel mai recent antrenament: exercițiile cu serii făcute și recordurile noi', () {
    final first = workoutOn(DateTime(2026, 12, 10), [
      exerciseLog(ExerciseId.legPress, weightKg: 40),
      exerciseLog(ExerciseId.machineChestPress, weightKg: 20),
    ], id: 'a');
    final last = workoutOn(
      DateTime(2026, 12, 14),
      [
        exerciseLog(ExerciseId.legPress, weightKg: 45),
        exerciseLog(ExerciseId.machineChestPress, weightKg: 20),
        exerciseLog(ExerciseId.gobletSquat, amounts: const []),
      ],
      session: fullBodyB,
      id: 'b',
    );
    final share = WorkoutShare.latest(WorkoutHistory([last, first]))!;
    expect(share.log.id, 'b');
    expect(share.exercises, 2, reason: 'exercițiul fără serii nu se numără');
    expect(share.records, 1, reason: 'doar presa de picioare a crescut');
  });
}
