import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/plan/data/saved_plan_codec.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/exercise_catalog.dart';
import 'package:forma/features/plan/domain/plan_generator.dart';
import 'package:forma/features/plan/domain/weekly_plan.dart';
import 'package:forma/features/workout/domain/replacement_finder.dart';

import '../../support/plan_fixtures.dart';

List<ExerciseId> _monday(WeeklyPlan plan) => [for (final e in plan.sessions.first.exercises) e.exercise.id];

void main() {
  tearDown(ExerciseCatalog.resetCorrections);

  group('ExerciseCatalog.applyCorrections', () {
    test('fără corecturi, catalogul e cel din cod', () {
      expect(identical(ExerciseCatalog.all, ExerciseCatalog.bundled), isTrue);
      expect(ExerciseCatalog.retired, isEmpty);
    });

    test('seriile, repetările și greutatea de start se schimbă; restul rămâne', () {
      ExerciseCatalog.applyCorrections({
        ExerciseId.machineChestPress: const ExerciseCorrection(sets: 2, dose: RepsDose(8), defaultLoadKg: 15),
      });
      final corrected = ExerciseCatalog.byId(ExerciseId.machineChestPress);
      final original = ExerciseCatalog.bundledById(ExerciseId.machineChestPress);
      expect(corrected.prescription, const Prescription(2, RepsDose(8)));
      expect(corrected.defaultLoadKg, 15);
      expect(corrected.primaryMuscles, original.primaryMuscles);
      expect(corrected.requires, original.requires);
      expect(ExerciseCatalog.all.map((e) => e.id), ExerciseCatalog.bundled.map((e) => e.id));
    });

    test('„pe parte” rămâne; o doză de alt fel și greutatea la greutatea corpului se ignoră', () {
      ExerciseCatalog.applyCorrections({
        ExerciseId.dumbbellLunge: const ExerciseCorrection(dose: RepsDose(10)),
        ExerciseId.plank: const ExerciseCorrection(dose: RepsDose(10), defaultLoadKg: 5),
      });
      expect(
        ExerciseCatalog.byId(ExerciseId.dumbbellLunge).prescription,
        const Prescription(2, RepsDose(10), perSide: true),
      );
      expect(
        ExerciseCatalog.byId(ExerciseId.plank).prescription,
        ExerciseCatalog.bundledById(ExerciseId.plank).prescription,
      );
      expect(ExerciseCatalog.byId(ExerciseId.plank).defaultLoadKg, 0);
    });

    test('o aplicare nouă înlocuiește corecturile de dinainte', () {
      ExerciseCatalog.applyCorrections(
        {ExerciseId.legPress: const ExerciseCorrection(sets: 2)},
        retired: {ExerciseId.legPress},
      );
      ExerciseCatalog.applyCorrections(const {});
      expect(ExerciseCatalog.byId(ExerciseId.legPress).prescription.sets, 3);
      expect(ExerciseCatalog.retired, isEmpty);
    });
  });

  group('planul cu corecturi', () {
    test('seriile și greutatea de start corectate apar în plan', () {
      final before = PlanGenerator.generate(designInput()).sessions.first.exercises;
      ExerciseCatalog.applyCorrections({
        ExerciseId.machineChestPress: const ExerciseCorrection(sets: 2, dose: RepsDose(8)),
        // Împinsul de umeri e „Nu știu încă” în design: pornește de la greutatea implicită.
        ExerciseId.dumbbellShoulderPress: const ExerciseCorrection(defaultLoadKg: 4),
      });
      final after = PlanGenerator.generate(designInput()).sessions.first.exercises;
      expect(after.first.prescription, const Prescription(2, RepsDose(8)));
      expect(after[4].exercise.id, ExerciseId.dumbbellShoulderPress);
      expect(after[4].load, isNot(before[4].load));
      expect(after[1].prescription, before[1].prescription);
    });

    test('un exercițiu scos nu mai apare în planurile noi', () {
      expect(_monday(PlanGenerator.generate(designInput())).first, ExerciseId.machineChestPress);
      ExerciseCatalog.applyCorrections(const {}, retired: {ExerciseId.machineChestPress});
      final plan = PlanGenerator.generate(designInput());
      expect(_monday(plan), isNot(contains(ExerciseId.machineChestPress)));
      expect(_monday(plan), hasLength(6));
    });

    test('un plan salvat păstrează lista din ziua creării lui, oricum s-ar schimba serverul', () {
      final saved = designSavedPlan();
      final before = _monday(saved.generate());
      ExerciseCatalog.applyCorrections(const {}, retired: {ExerciseId.machineChestPress});
      expect(_monday(saved.generate()), before);

      final newer = SavedPlanCodec.decode({
        ...SavedPlanCodec.encode(saved),
        'retired': ['machineChestPress'],
      });
      ExerciseCatalog.resetCorrections();
      expect(_monday(newer.generate()), isNot(contains(ExerciseId.machineChestPress)));
    });

    test('Înlocuirea nu propune un exercițiu scos', () {
      List<ExerciseId> options() => [
        for (final o in ReplacementFinder.find(
          current: ExerciseId.machineChestPress,
          inSession: const {},
          equipment: designInput().equipment,
          injuries: const {},
        ))
          o.exercise.id,
      ];
      final first = options().first;
      ExerciseCatalog.applyCorrections(const {}, retired: {first});
      expect(options(), isNot(contains(first)));
    });
  });

  group('SavedPlanCodec, schema 6', () {
    test('lista exercițiilor scoase se salvează, în ordinea din catalog', () {
      final plan = SavedPlanCodec.decode({
        ...SavedPlanCodec.encode(designSavedPlan()),
        'retired': ['plank', 'legPress'],
      });
      expect(plan.retired, {ExerciseId.legPress, ExerciseId.plank});
      expect(SavedPlanCodec.encode(plan)['retired'], ['legPress', 'plank']);
      expect(plan.copyWith(photoReminder: false).retired, plan.retired);
    });

    test('un id necunoscut se ignoră; o listă lipsă face documentul nevalid', () {
      final json = SavedPlanCodec.encode(designSavedPlan());
      expect(
        SavedPlanCodec.decode({
          ...json,
          'retired': ['barbellBackSquat'],
        }).retired,
        isEmpty,
      );
      expect(() => SavedPlanCodec.decode({...json}..remove('retired')), throwsA(anything));
    });

    test('migrarea 5 → 6: planurile vechi primesc o listă goală', () {
      final old = {...SavedPlanCodec.encode(designSavedPlan())}..remove('retired');
      expect(SavedPlanCodec.decode(SavedPlanCodec.migrations[5]!(old)).retired, isEmpty);
    });
  });
}
