import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/workout/domain/week_streak.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/workout_fixtures.dart';

void main() {
  final today = DateTime(2026, 12, 18);
  Set<DateTime> days(List<DateTime> list) => list.toSet();

  test('săptămâna curentă fără antrenament nu rupe seria', () {
    expect(WeekStreak.of(days([DateTime(2026, 12, 9), DateTime(2026, 12, 2)]), today), 2);
  });

  test('o săptămână lipsă rupe seria', () {
    expect(WeekStreak.of(days([DateTime(2026, 12, 9), DateTime(2026, 11, 25)]), today), 1);
    expect(WeekStreak.of(days([DateTime(2026, 12, 2)]), today), 0);
    expect(WeekStreak.of(const {}, today), 0);
  });

  test('duminica e în aceeași săptămână cu lunea dinainte; ora de vară nu contează', () {
    expect(WeekStreak.of(days([DateTime(2026, 12, 20)]), DateTime(2026, 12, 14)), 1);
    expect(WeekStreak.of(days([DateTime(2027, 3, 22), DateTime(2027, 3, 28)]), DateTime(2027, 3, 29)), 1);
    expect(WeekStreak.of(days([DateTime(2027, 3, 23), DateTime(2027, 3, 30)]), DateTime(2027, 4, 4)), 2);
  });

  test('zilele făcute: fără antrenamentele deschise sau fără nicio serie; o zi o singură dată', () {
    final history = WorkoutHistory([
      workoutOn(DateTime(2026, 12, 1), [exerciseLog(ExerciseId.legPress, weightKg: 60)]),
      workoutOn(DateTime(2026, 12, 1), [exerciseLog(ExerciseId.plank)], id: 'a doua'),
      workoutOn(DateTime(2026, 12, 3), [exerciseLog(ExerciseId.legPress, weightKg: 60)], open: true),
      workoutOn(DateTime(2026, 12, 5), [exerciseLog(ExerciseId.legPress, amounts: const [])]),
    ]);
    expect(history.doneDays, {DateTime(2026, 12, 1)});
    expect(history.counted.length, 2);
  });
}
