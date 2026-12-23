import '../../../core/storage/json_document_store.dart';
import '../../../core/storage/json_read.dart';
import '../../plan/data/session_key_codec.dart';
import '../../plan/domain/exercise.dart';
import '../domain/workout_log.dart';

/// [WorkoutHistory] ↔ JSON (`history.json`). Momentele se scriu în UTC; câmpurile fără
/// valoare lipsesc.
abstract final class WorkoutHistoryCodec {
  /// Versiunea schemei documentului `history.json`.
  static const int schemaVersion = 1;

  static JsonMap encode(WorkoutHistory history) => {
    'workouts': [for (final w in history.workouts) _encodeWorkout(w)],
  };

  static WorkoutHistory decode(JsonMap json) =>
      WorkoutHistory([for (final w in json.list('workouts')) _decodeWorkout(asObject(w))]);

  /// Un singur antrenament (copia din cont, pasul 8 al Etapei 5).
  static JsonMap encodeWorkout(WorkoutLog w) => _encodeWorkout(w);

  static WorkoutLog decodeWorkout(JsonMap json) => _decodeWorkout(json);

  static JsonMap _encodeWorkout(WorkoutLog w) => {
    'id': w.id,
    'session': SessionKeyCodec.encode(w.session),
    'startedAt': formatInstant(w.startedAt),
    if (w.finishedAt != null) 'finishedAt': formatInstant(w.finishedAt!),
    'activeSeconds': w.activeTime.inSeconds,
    'warmup': w.warmup.name,
    'exercises': [for (final e in w.exercises) _encodeExercise(e)],
    'abandoned': [for (final e in w.abandoned) _encodeExercise(e)],
  };

  static WorkoutLog _decodeWorkout(JsonMap json) => WorkoutLog(
    id: json.string('id'),
    session: SessionKeyCodec.decode(json.object('session')),
    startedAt: json.instant('startedAt'),
    finishedAt: json.instantOrNull('finishedAt'),
    activeTime: Duration(seconds: json.integer('activeSeconds')),
    warmup: json.enumValue('warmup', WarmupStatus.values),
    exercises: [for (final e in json.list('exercises')) _decodeExercise(asObject(e))],
    abandoned: [for (final e in json.list('abandoned')) _decodeExercise(asObject(e))],
  );

  static JsonMap _encodeExercise(ExerciseLog e) => {
    'exercise': e.exercise.name,
    if (e.replacedFrom != null) 'replacedFrom': e.replacedFrom!.name,
    'targetSets': e.targetSets,
    'targetAmount': e.targetAmount,
    if (e.targetWeightKg != null) 'targetWeightKg': e.targetWeightKg,
    'testSet': e.testSet,
    'sets': [for (final s in e.sets) _encodeSet(s)],
  };

  static ExerciseLog _decodeExercise(JsonMap json) => ExerciseLog(
    exercise: json.enumValue('exercise', ExerciseId.values),
    replacedFrom: json.enumOrNull('replacedFrom', ExerciseId.values),
    targetSets: json.integer('targetSets'),
    targetAmount: json.integer('targetAmount'),
    targetWeightKg: json.numberOrNull('targetWeightKg'),
    testSet: json.boolean('testSet'),
    sets: [for (final s in json.list('sets')) _decodeSet(asObject(s))],
  );

  static JsonMap _encodeSet(SetLog s) => {
    'amount': s.amount,
    if (s.weightKg != null) 'weightKg': s.weightKg,
    'kind': s.kind.name,
    'completedAt': formatInstant(s.completedAt),
  };

  static SetLog _decodeSet(JsonMap json) => SetLog(
    amount: json.integer('amount'),
    weightKg: json.numberOrNull('weightKg'),
    kind: json.enumValue('kind', SetKind.values),
    completedAt: json.instant('completedAt'),
  );
}
