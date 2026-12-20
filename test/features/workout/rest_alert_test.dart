import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/workout/domain/guided_workout.dart';
import 'package:forma/features/workout/domain/rest_alert.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/plan_fixtures.dart';

void main() {
  final start = DateTime(2026, 12, 18, 18);
  final session = designSavedPlan().generate().sessions.last;

  GuidedWorkout afterFirstSet() => GuidedWorkout.start(
    id: 'w1',
    session: session,
    history: WorkoutHistory(const []),
    now: start,
  ).skipWarmup().completeSet(start);

  test('în pauză: vibrația și notificarea la finalul ei (90 s)', () {
    final w = afterFirstSet();
    final now = start.add(const Duration(seconds: 30));
    expect(RestAlert.vibrationIn(w, now), const Duration(seconds: 60));
    expect(RestAlert.notificationAt(w, now), start.add(GuidedWorkout.restDuration));
  });

  test('după finalul pauzei sau fără pauză: nimic', () {
    final w = afterFirstSet();
    final end = start.add(GuidedWorkout.restDuration);
    expect(RestAlert.vibrationIn(w, end), isNull);
    expect(RestAlert.notificationAt(w, end), isNull);
    final skipped = w.skipRest();
    expect(RestAlert.vibrationIn(skipped, start), isNull);
    expect(RestAlert.notificationAt(skipped, start), isNull);
  });
}
