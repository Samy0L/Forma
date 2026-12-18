import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/storage/json_document_store.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/workout/data/workout_history_codec.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/workout_fixtures.dart';

void main() {
  final day = DateTime(2026, 12, 14);

  group('ExerciseLog', () {
    test('gata după toate seriile de lucru; complet doar cu toate repetările', () {
      final log = exerciseLog(ExerciseId.legPress, weightKg: 60, amounts: [10, 10, 8]);
      expect(log.isDone, isTrue);
      expect(log.isComplete, isFalse);
      expect(exerciseLog(ExerciseId.legPress, weightKg: 60).isComplete, isTrue);
      expect(exerciseLog(ExerciseId.legPress, weightKg: 60, amounts: [10, 10]).isDone, isFalse);
    });

    test('greutatea de lucru e cea mai mică dintre serii', () {
      final log = ExerciseLog(
        exercise: ExerciseId.legPress,
        targetSets: 2,
        targetAmount: 10,
        targetWeightKg: 60,
        sets: [
          SetLog(amount: 10, weightKg: 65, completedAt: day),
          SetLog(amount: 10, weightKg: 60, completedAt: day),
        ],
      );
      expect(log.workingWeightKg, 60);
    });

    test('setul de test nu e serie de lucru; greutatea următoare vine din el', () {
      final log = ExerciseLog(
        exercise: ExerciseId.dumbbellShoulderPress,
        targetSets: 3,
        targetAmount: 10,
        targetWeightKg: 6,
        testSet: true,
      );
      expect(log.testPending, isTrue);
      expect(log.nextWeightKg(2), 6);
      final after = log.withSet(SetLog(amount: 15, weightKg: 6, kind: SetKind.test, completedAt: day));
      expect(after.testPending, isFalse);
      expect(after.workSetCount, 0);
      // 6 × (1 + 15/30) = 9; × 0,75 = 6,75 → 6 (pas de 2 kg).
      expect(after.nextWeightKg(2), 6);
      final strong = log.withSet(SetLog(amount: 20, weightKg: 8, kind: SetKind.test, completedAt: day));
      // 8 × (1 + 20/30) = 13,3; × 0,75 = 10 → 10.
      expect(strong.nextWeightKg(2), 10);
    });
  });

  group('WorkoutHistory', () {
    test('ordonat după început; logsFor dă doar intrările cu serii, fără antrenamentul curent', () {
      final w2 = workoutOn(day.add(const Duration(days: 2)), [exerciseLog(ExerciseId.legPress, weightKg: 62.5)]);
      final w1 = workoutOn(day, [
        exerciseLog(ExerciseId.legPress, weightKg: 60),
        exerciseLog(ExerciseId.plank, amounts: const []),
      ]);
      final history = WorkoutHistory([w2, w1]);
      expect(history.workouts.first.id, w1.id);
      expect(history.logsFor(ExerciseId.legPress).map((e) => e.workingWeightKg), [60, 62.5]);
      expect(history.logsFor(ExerciseId.legPress, except: w2.id).length, 1);
      expect(history.logsFor(ExerciseId.plank), isEmpty);
    });

    test('exercițiile înlocuite după câteva serii rămân în istoric', () {
      final w = workoutOn(day, const []).copyWith(abandoned: [exerciseLog(ExerciseId.legPress, weightKg: 60)]);
      expect(WorkoutHistory([w]).logsFor(ExerciseId.legPress).length, 1);
      expect(w.hasWork, isTrue);
    });

    test('un antrenament nou încheie antrenamentul rămas deschis', () {
      final open = workoutOn(day, [exerciseLog(ExerciseId.legPress, weightKg: 60)], open: true);
      final next = workoutOn(day.add(const Duration(days: 2)), const [], open: true);
      final now = DateTime(2026, 12, 16, 18);
      final history = WorkoutHistory([open]).begin(next, now);
      expect(history.workouts.length, 2);
      expect(history.byId(open.id)!.finishedAt, now);
      expect(history.open!.id, next.id);
    });

    test('„Încheie” fără nicio serie șterge antrenamentul', () {
      final empty = workoutOn(day, [exerciseLog(ExerciseId.legPress, weightKg: 60, amounts: const [])], open: true);
      expect(WorkoutHistory([empty]).end(empty.id, day).workouts, isEmpty);
      expect(WorkoutHistory([empty]).begin(workoutOn(day, const [], open: true, id: 'x'), day).workouts.map((w) => w.id), [
        'x',
      ]);
    });

    test('contează (zi bifată) doar terminat și cu măcar o serie', () {
      expect(workoutOn(day, [exerciseLog(ExerciseId.legPress, weightKg: 60)]).counts, isTrue);
      expect(workoutOn(day, [exerciseLog(ExerciseId.legPress, weightKg: 60)], open: true).counts, isFalse);
      expect(workoutOn(day, [exerciseLog(ExerciseId.legPress, amounts: const [])]).counts, isFalse);
    });
  });

  group('WorkoutHistoryCodec', () {
    final history = WorkoutHistory([
      workoutOn(day, [
        exerciseLog(ExerciseId.legPress, weightKg: 60),
        exerciseLog(ExerciseId.plank, targetAmount: 30, replacedFrom: ExerciseId.deadBug),
      ]),
      WorkoutLog(
        id: 'w-open',
        session: fullBodyB,
        startedAt: DateTime(2026, 12, 16, 18, 5),
        activeTime: const Duration(minutes: 12, seconds: 48),
        exercises: [
          ExerciseLog(
            exercise: ExerciseId.dumbbellShoulderPress,
            targetSets: 3,
            targetAmount: 10,
            targetWeightKg: 6,
            testSet: true,
            sets: [SetLog(amount: 15, weightKg: 6, kind: SetKind.test, completedAt: DateTime(2026, 12, 16, 18, 20))],
          ),
        ],
        abandoned: [exerciseLog(ExerciseId.legPress, weightKg: 60, amounts: [10])],
      ),
    ]);

    test('codificare → decodificare → codificare dă același JSON', () {
      final json = WorkoutHistoryCodec.encode(history);
      final decoded = WorkoutHistoryCodec.decode(json);
      expect(WorkoutHistoryCodec.encode(decoded), json);
      expect(decoded.open!.id, 'w-open');
      expect(decoded.open!.startedAt, DateTime(2026, 12, 16, 18, 5));
      expect(decoded.open!.activeTime, const Duration(minutes: 12, seconds: 48));
      expect(decoded.workouts.first.exercises[1].replacedFrom, ExerciseId.deadBug);
    });

    test('momentele se scriu în UTC, câmpurile goale lipsesc', () {
      final json = WorkoutHistoryCodec.encode(history);
      final open = (json['workouts']! as List).last as Map<String, Object?>;
      expect(open['startedAt'], endsWith('Z'));
      expect(open.containsKey('finishedAt'), isFalse);
      final plank = ((((json['workouts']! as List).first as Map)['exercises'] as List)[1]) as Map;
      expect(plank.containsKey('targetWeightKg'), isFalse);
    });

    test('un tip greșit face documentul nevalid', () {
      final json = WorkoutHistoryCodec.encode(history);
      ((json['workouts']! as List).first as Map<String, Object?>)['activeSeconds'] = '45';
      expect(() => WorkoutHistoryCodec.decode(json), throwsA(isA<StoreFormatException>()));
      expect(() => WorkoutHistoryCodec.decode({'workouts': [1]}), throwsA(isA<StoreFormatException>()));
    });
  });
}
