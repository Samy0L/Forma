import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/exercise_catalog.dart';
import 'package:forma/features/plan/domain/session_templates.dart';
import 'package:forma/features/plan/domain/split_planner.dart';

void main() {
  const catalog = ExerciseCatalog.bundled;

  test('fiecare id are exact un exercițiu', () {
    expect(catalog.map((e) => e.id).toSet(), ExerciseId.values.toSet());
    expect(catalog.length, ExerciseId.values.length);
  });

  test('fiecare exercițiu are mușchi principali, fără suprapunere cu cei secundari', () {
    for (final e in catalog) {
      expect(e.primaryMuscles, isNotEmpty, reason: e.id.name);
      expect(e.primaryMuscles.intersection(e.secondaryMuscles), isEmpty, reason: e.id.name);
    }
  });

  test('tempo-ul implicit e 1 s sus, 2 s jos', () {
    const tempo = Tempo();
    expect(tempo.up, const Duration(seconds: 1));
    expect(tempo.down, const Duration(seconds: 2));
    expect(ExerciseCatalog.byId(ExerciseId.machineChestPress).tempo, tempo);
  });

  test('greutatea implicită: pozitivă și multiplu de pas la cele cu greutate, 0 la corp', () {
    for (final e in catalog) {
      final step = e.load.stepKg;
      if (step == null) {
        expect(e.defaultLoadKg, 0, reason: e.id.name);
      } else {
        expect(e.defaultLoadKg, greaterThan(0), reason: e.id.name);
        final steps = e.defaultLoadKg / step;
        expect(steps, closeTo(steps.roundToDouble(), 1e-9), reason: e.id.name);
      }
    }
  });

  test('aparatul afișat face parte din ce cere exercițiul; fără cerințe → „Fără aparat”', () {
    for (final e in catalog) {
      if (e.requires.isEmpty) {
        expect(e.gear, isNull, reason: e.id.name);
      } else {
        expect(e.requires.any((group) => group.contains(e.gear)), isTrue, reason: e.id.name);
      }
    }
  });

  test('exercițiile fără aparat sunt mereu disponibile', () {
    for (final e in catalog.where((e) => e.requires.isEmpty)) {
      expect(e.isAvailableWith({}), isTrue, reason: e.id.name);
    }
  });

  test('disponibilitatea cere câte un aparat din fiecare grup', () {
    final bench = ExerciseCatalog.byId(ExerciseId.dumbbellBenchPress);
    expect(bench.isAvailableWith({EquipmentType.dumbbells}), isFalse);
    expect(bench.isAvailableWith({EquipmentType.dumbbells, EquipmentType.flatBench}), isTrue);
    expect(bench.isAvailableWith({EquipmentType.adjustableDumbbells, EquipmentType.adjustableBench}), isTrue);

    final incline = ExerciseCatalog.byId(ExerciseId.inclineDumbbellPress);
    expect(incline.isAvailableWith({EquipmentType.dumbbells, EquipmentType.flatBench}), isFalse);
  });

  test('fiecare exercițiu din catalog poate apărea într-o sesiune', () {
    final reachable = {
      for (final kind in SessionKind.values)
        for (final variant in [null, ...SessionVariant.values])
          for (final slot in SessionTemplates.forSession(kind, variant)) ...slot,
    };
    expect(reachable, ExerciseId.values.toSet());
  });

  test('exercițiile de împins solicită umărul, genuflexiunile și fandările genunchiul', () {
    for (final id in [ExerciseId.machineChestPress, ExerciseId.dumbbellShoulderPress, ExerciseId.pushUp]) {
      expect(ExerciseCatalog.byId(id).stresses, contains(BodyArea.shoulder), reason: id.name);
    }
    for (final id in [ExerciseId.legPress, ExerciseId.gobletSquat, ExerciseId.dumbbellLunge]) {
      expect(ExerciseCatalog.byId(id).stresses, contains(BodyArea.knee), reason: id.name);
    }
    expect(ExerciseCatalog.byId(ExerciseId.dumbbellRomanianDeadlift).stresses, contains(BodyArea.lowerBack));
  });

  group('prescripția după obiectiv', () {
    const base = Prescription(3, RepsDose(10));
    const hold = Prescription(3, HoldDose(30));
    const lunge = Prescription(2, RepsDose(8), perSide: true);

    test('Prind forță → neschimbată', () {
      expect(base.forGoal(Goal.strength), base);
    });

    test('Slăbesc și Mă tonifiez → +2 repetări; menținerile rămân la fel', () {
      expect(base.forGoal(Goal.loseFat), const Prescription(3, RepsDose(12)));
      expect(base.forGoal(Goal.tone), const Prescription(3, RepsDose(12)));
      expect(hold.forGoal(Goal.loseFat), hold);
      expect(lunge.forGoal(Goal.tone), const Prescription(2, RepsDose(10), perSide: true));
    });

    test('Sănătate → cel mult 2 serii', () {
      expect(base.forGoal(Goal.health), const Prescription(2, RepsDose(10)));
      expect(lunge.forGoal(Goal.health), lunge);
    });
  });
}
