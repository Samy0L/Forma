import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/session_key.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/workout/domain/workout_launch.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

void main() {
  final plan = designSavedPlan().generate();
  final friday = DateTime(2026, 12, 18, 9, 30);

  WorkoutLaunch resolve({WorkoutHistory? history, Weekday? day, int? start, DateTime? now}) => WorkoutLaunch.resolve(
    plan: plan,
    history: history ?? WorkoutHistory.empty,
    now: now ?? friday,
    day: day,
    start: start,
  );

  WorkoutLog openOn(DateTime day, {SessionKey session = fullBodyA}) => workoutOn(
    day,
    [exerciseLog(ExerciseId.machineChestPress, weightKg: 20)],
    session: session,
    open: true,
    id: 'open',
  );

  test('cu zi: pornește sesiunea din ziua respectivă, de la exercițiul cerut', () {
    final launch = resolve(day: Weekday.friday, start: 4) as StartWorkout;
    expect(launch.session.day, Weekday.friday);
    expect(launch.startAt, 4);
  });

  test('un index în afara sesiunii pornește de la primul exercițiu', () {
    expect((resolve(day: Weekday.friday, start: 9) as StartWorkout).startAt, 0);
    expect((resolve(day: Weekday.friday, start: -1) as StartWorkout).startAt, 0);
  });

  test('aceeași sesiune lăsată deschisă azi (X) continuă', () {
    final history = WorkoutHistory([openOn(DateTime(2026, 12, 18))]);
    final launch = resolve(history: history, day: Weekday.friday, start: 2) as ResumeWorkout;
    expect(launch.log.id, 'open');
    expect(launch.goTo, 2);
  });

  test('o sesiune deschisă din altă zi sau alt tip nu continuă: pornește una nouă', () {
    expect(resolve(history: WorkoutHistory([openOn(DateTime(2026, 12, 14))]), day: Weekday.friday), isA<StartWorkout>());
    expect(
      resolve(history: WorkoutHistory([openOn(DateTime(2026, 12, 18), session: fullBodyB)]), day: Weekday.friday),
      isA<StartWorkout>(),
    );
  });

  test('fără zi: antrenamentul deschis sau nimic', () {
    final history = WorkoutHistory([openOn(DateTime(2026, 12, 14))]);
    expect((resolve(history: history) as ResumeWorkout).log.id, 'open');
    expect(resolve(), isA<NoWorkout>());
  });

  test('o zi fără sesiune nu deschide nimic', () {
    expect(resolve(day: Weekday.tuesday), isA<NoWorkout>());
  });
}
