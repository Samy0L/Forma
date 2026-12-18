import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/session_key.dart';
import 'package:forma/features/plan/domain/split_planner.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

const SessionKey fullBodyA = SessionKey(SessionKind.fullBody, SessionVariant.a);
const SessionKey fullBodyB = SessionKey(SessionKind.fullBody, SessionVariant.b);

/// Un exercițiu din istoric: [sets] serii de [amount] la [weightKg].
ExerciseLog exerciseLog(
  ExerciseId exercise, {
  int targetSets = 3,
  int targetAmount = 10,
  double? weightKg,
  List<int>? amounts,
  DateTime? at,
  ExerciseId? replacedFrom,
}) {
  final done = amounts ?? List.filled(targetSets, targetAmount);
  final time = at ?? DateTime(2026, 12, 1, 10);
  return ExerciseLog(
    exercise: exercise,
    replacedFrom: replacedFrom,
    targetSets: targetSets,
    targetAmount: targetAmount,
    targetWeightKg: weightKg,
    sets: [
      for (final (i, amount) in done.indexed)
        SetLog(amount: amount, weightKg: weightKg, completedAt: time.add(Duration(minutes: 3 * i))),
    ],
  );
}

/// Un antrenament terminat în ziua [day], la 18:00.
WorkoutLog workoutOn(
  DateTime day,
  List<ExerciseLog> exercises, {
  SessionKey session = fullBodyA,
  bool open = false,
  String? id,
}) {
  final start = DateTime(day.year, day.month, day.day, 18);
  return WorkoutLog(
    id: id ?? 'w-${start.millisecondsSinceEpoch}',
    session: session,
    startedAt: start,
    finishedAt: open ? null : start.add(const Duration(minutes: 45)),
    activeTime: const Duration(minutes: 45),
    warmup: WarmupStatus.done,
    exercises: exercises,
  );
}
