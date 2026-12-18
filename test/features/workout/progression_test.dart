import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/exercise_catalog.dart';
import 'package:forma/features/plan/domain/plan_generator.dart';
import 'package:forma/features/plan/domain/weekly_plan.dart';
import 'package:forma/features/workout/domain/progression.dart';

import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

PlannedExercise _planned(ExerciseId id) => PlanGenerator.planExercise(ExerciseCatalog.byId(id), designInput());

void main() {
  group('prima dată', () {
    test('greutatea de start din plan', () {
      final t = Progression.target(planned: _planned(ExerciseId.machineChestPress), history: const []);
      expect((t.sets, t.amount, t.weightKg, t.testSet, t.reason), (3, 10, 20.0, false, TargetReason.firstTime));
      expect(t.last, isNull);
    });

    test('„Nu știu încă” → set de test cu greutatea implicită', () {
      final t = Progression.target(planned: _planned(ExerciseId.dumbbellShoulderPress), history: const []);
      expect((t.weightKg, t.testSet, t.reason), (6.0, true, TargetReason.testSet));
    });

    test('greutatea corpului: ținta din plan', () {
      final t = Progression.target(planned: _planned(ExerciseId.plank), history: const []);
      expect((t.sets, t.amount, t.weightKg, t.testSet), (3, 30, null, false));
    });
  });

  group('cu greutăți (DESIGN.md §5)', () {
    final planned = _planned(ExerciseId.machineChestPress);

    test('toate repetările în 2 antrenamente la aceeași greutate → +2,5 kg', () {
      final t = Progression.target(
        planned: planned,
        history: [
          exerciseLog(ExerciseId.machineChestPress, weightKg: 17.5),
          exerciseLog(ExerciseId.machineChestPress, weightKg: 17.5),
        ],
      );
      expect((t.weightKg, t.reason), (20.0, TargetReason.increase));
      expect((t.last!.amount, t.last!.weightKg), (10, 17.5), reason: '„Data trecută: 10 × 17,5 kg”');
    });

    test('un singur antrenament complet → rămâne', () {
      final t = Progression.target(planned: planned, history: [exerciseLog(ExerciseId.machineChestPress, weightKg: 20)]);
      expect((t.weightKg, t.reason), (20.0, TargetReason.keep));
    });

    test('o serie cu mai puține repetări → rămâne', () {
      final t = Progression.target(
        planned: planned,
        history: [
          exerciseLog(ExerciseId.machineChestPress, weightKg: 20),
          exerciseLog(ExerciseId.machineChestPress, weightKg: 20, amounts: [10, 10, 9]),
        ],
      );
      expect(t.weightKg, 20);
    });

    test('greutăți diferite în cele 2 antrenamente → rămâne la ultima', () {
      final t = Progression.target(
        planned: planned,
        history: [
          exerciseLog(ExerciseId.machineChestPress, weightKg: 17.5),
          exerciseLog(ExerciseId.machineChestPress, weightKg: 20),
        ],
      );
      expect((t.weightKg, t.reason), (20.0, TargetReason.keep));
    });

    test('după o urcare, mai trebuie 2 antrenamente complete la greutatea nouă', () {
      final t = Progression.target(
        planned: planned,
        history: [
          exerciseLog(ExerciseId.machineChestPress, weightKg: 17.5),
          exerciseLog(ExerciseId.machineChestPress, weightKg: 17.5),
          exerciseLog(ExerciseId.machineChestPress, weightKg: 20),
        ],
      );
      expect(t.weightKg, 20);
    });

    test('pasul echipamentului: 5 kg la presa de picioare, 2 kg la gantere', () {
      final leg = Progression.target(
        planned: _planned(ExerciseId.legPress),
        history: [exerciseLog(ExerciseId.legPress, weightKg: 60), exerciseLog(ExerciseId.legPress, weightKg: 60)],
      );
      expect(leg.weightKg, 65);
      final db = Progression.target(
        planned: _planned(ExerciseId.dumbbellShoulderPress),
        history: [
          exerciseLog(ExerciseId.dumbbellShoulderPress, weightKg: 6),
          exerciseLog(ExerciseId.dumbbellShoulderPress, weightKg: 6),
        ],
      );
      expect((db.weightKg, db.testSet), (8.0, false), reason: 'setul de test doar prima dată');
    });

    test('greutatea scăzută la o serie contează: urcăm de la cea mai mică', () {
      final t = Progression.target(
        planned: planned,
        history: [
          exerciseLog(ExerciseId.machineChestPress, weightKg: 20),
          exerciseLog(ExerciseId.machineChestPress, weightKg: 20).withSet(
            // Seria a patra, mai ușoară: greutatea de lucru devine 17,5.
            exerciseLog(ExerciseId.machineChestPress, weightKg: 17.5, targetSets: 1).sets.single,
          ),
        ],
      );
      expect(t.weightKg, 17.5);
    });
  });

  group('fără greutăți', () {
    test('+1 repetare după 2 antrenamente complete', () {
      final t = Progression.target(
        planned: _planned(ExerciseId.pushUp),
        history: [exerciseLog(ExerciseId.pushUp, targetAmount: 8), exerciseLog(ExerciseId.pushUp, targetAmount: 8)],
      );
      expect((t.amount, t.weightKg, t.reason), (9, null, TargetReason.increase));
    });

    test('+5 s la menținere', () {
      final t = Progression.target(
        planned: _planned(ExerciseId.plank),
        history: [exerciseLog(ExerciseId.plank, targetAmount: 30), exerciseLog(ExerciseId.plank, targetAmount: 30)],
      );
      expect(t.amount, 35);
    });

    test('altfel rămâne ținta de data trecută', () {
      final t = Progression.target(
        planned: _planned(ExerciseId.plank),
        history: [
          exerciseLog(ExerciseId.plank, targetAmount: 35),
          exerciseLog(ExerciseId.plank, targetAmount: 35, amounts: [35, 30, 25]),
        ],
      );
      expect((t.amount, t.reason), (35, TargetReason.keep));
    });

    test('mobilitatea nu progresează', () {
      final planned = _planned(ExerciseId.catCow);
      final base = switch (planned.prescription.dose) {
        RepsDose(:final reps) => reps,
        HoldDose(:final seconds) => seconds,
      };
      final t = Progression.target(
        planned: planned,
        history: [
          exerciseLog(ExerciseId.catCow, targetAmount: base),
          exerciseLog(ExerciseId.catCow, targetAmount: base),
        ],
      );
      expect(t.amount, base);
    });
  });
}
