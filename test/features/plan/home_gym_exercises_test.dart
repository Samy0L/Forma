import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/domain/muscle.dart';
import 'package:forma/features/catalog/domain/exercise_key.dart';
import 'package:forma/features/exercise/domain/exercise_media.dart';
import 'package:forma/features/exercise/domain/exercise_media_catalog.dart';
import 'package:forma/features/onboarding/data/mock_equipment_recognizer.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/onboarding/presentation/onboarding_l10n.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/exercise_catalog.dart';
import 'package:forma/features/plan/domain/plan_generator.dart';
import 'package:forma/features/plan/domain/session_templates.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/plan/domain/weekly_plan.dart';
import 'package:forma/features/workout/domain/extra_workout.dart';
import 'package:forma/features/workout/domain/replacement_finder.dart';

import '../../support/plan_fixtures.dart';

/// Exercițiile adăugate la pasul 14E și cel mai mic set de echipament cu care se pot face.
const Map<ExerciseId, Set<EquipmentType>> _minimal = {
  ExerciseId.barbellBenchPress: {EquipmentType.barbell, EquipmentType.flatBench, EquipmentType.powerRack},
  ExerciseId.barbellOverheadPress: {EquipmentType.barbell},
  ExerciseId.cableKneelingPulldown: {EquipmentType.wallCable},
  ExerciseId.bandAssistedPullUp: {EquipmentType.powerRack, EquipmentType.resistanceBands},
  ExerciseId.barbellBackSquat: {EquipmentType.barbell, EquipmentType.powerRack},
  ExerciseId.barbellHipThrust: {EquipmentType.barbell, EquipmentType.flatBench},
  ExerciseId.backExtension45: {EquipmentType.romanChair},
  ExerciseId.legExtensionBench: {EquipmentType.benchLegAttachment, EquipmentType.flatBench},
  ExerciseId.legCurlBenchLying: {EquipmentType.benchLegAttachment, EquipmentType.flatBench},
  ExerciseId.cableGluteKickback: {EquipmentType.wallCable},
  ExerciseId.ezBarSkullCrusher: {EquipmentType.ezBar, EquipmentType.flatBench},
  ExerciseId.cableKneelingCrunch: {EquipmentType.wallCable},
  ExerciseId.abWheelRolloutKneeling: {EquipmentType.abWheel},
};

/// Sala de acasă din prompturile pentru clipuri.
const Set<EquipmentType> _homeGym = {
  EquipmentType.powerRack,
  EquipmentType.barbell,
  EquipmentType.ezBar,
  EquipmentType.adjustableBench,
  EquipmentType.wallCable,
  EquipmentType.romanChair,
  EquipmentType.benchLegAttachment,
  EquipmentType.abWheel,
  EquipmentType.resistanceBands,
};

Set<ExerciseId> _planIds(Set<EquipmentType> equipment, {Set<BodyArea> injuries = const {}, int variant = 0}) => {
  for (var count = 1; count <= 7; count++)
    for (final s in PlanGenerator.generate(
      designInput(
        days: Weekday.values.take(count).toSet(),
        profile: EquipmentProfileKind.home,
        equipment: equipment,
        strength: const {},
        injuries: injuries,
      ),
      variant: variant,
    ).sessions)
      for (final e in s.exercises) e.exercise.id,
};

void main() {
  group('exercițiile noi din catalog', () {
    test('fiecare se poate face cu echipamentul lui, dar nu fără el', () {
      for (final MapEntry(key: id, value: equipment) in _minimal.entries) {
        final e = ExerciseCatalog.byId(id);
        expect(e.isAvailableWith(equipment), isTrue, reason: '$id');
        expect(e.isAvailableWith(const {}), isFalse, reason: '$id');
        for (final missing in equipment) {
          expect(e.isAvailableWith(equipment.difference({missing})), isFalse, reason: '$id fără $missing');
        }
      }
    });

    test('genuflexiunile și împinsul cu bara cer rackul; bara singură nu ajunge', () {
      const barOnly = {EquipmentType.barbell, EquipmentType.adjustableBench};
      expect(ExerciseCatalog.byId(ExerciseId.barbellBackSquat).isAvailableWith(barOnly), isFalse);
      expect(ExerciseCatalog.byId(ExerciseId.barbellBenchPress).isAvailableWith(barOnly), isFalse);
      expect(_planIds(barOnly), isNot(contains(ExerciseId.barbellBackSquat)));
    });

    test('mușchi, zone solicitate și tempo-ul implicit (1 s sus, 2 s jos)', () {
      for (final id in _minimal.keys) {
        final e = ExerciseCatalog.byId(id);
        expect(e.primaryMuscles, isNotEmpty, reason: '$id');
        expect(e.stresses, isNotEmpty, reason: '$id');
        expect(e.tempo, const Tempo(), reason: '$id');
        expect(e.isMobility, isFalse, reason: '$id');
      }
      expect(ExerciseCatalog.byId(ExerciseId.barbellBackSquat).stresses, contains(BodyArea.knee));
      expect(ExerciseCatalog.byId(ExerciseId.abWheelRolloutKneeling).stresses, contains(BodyArea.lowerBack));
      expect(ExerciseCatalog.byId(ExerciseId.cableGluteKickback).prescription.perSide, isTrue);
    });

    test('fiecare are animație cu poziția lui și numele fișierului de clip din prompturi', () {
      expect(ExerciseMediaCatalog.of(ExerciseId.bandAssistedPullUp).position, ExercisePosition.hanging);
      expect(ExerciseMediaCatalog.of(ExerciseId.abWheelRolloutKneeling).position, ExercisePosition.onKnees);
      expect(ExerciseKey.of(ExerciseId.backExtension45), 'back_extension_45');
      expect(ExerciseKey.of(ExerciseId.ezBarSkullCrusher), 'ez_bar_skull_crusher');
      expect(ExerciseKey.parse('back_extension_45'), ExerciseId.backExtension45);
      expect(ExerciseKey.of(ExerciseId.abWheelRolloutKneeling), 'ab_wheel_rollout_kneeling');
    });
  });

  group('locul în generator', () {
    test('fiecare exercițiu nou stă într-un loc din sesiuni', () {
      final inSlots = {for (final slot in SessionTemplates.patterns) ...slot};
      expect(inSlots, containsAll(_minimal.keys));
    });

    test('vin după variantele de dinainte: planul din design rămâne același', () {
      for (final slot in SessionTemplates.patterns) {
        // Locul fesierilor e nou de tot, deci poate începe cu un exercițiu nou.
        if (identical(slot, SessionTemplates.glutes)) continue;
        final firstNew = slot.indexWhere(_minimal.containsKey);
        if (firstNew == -1) continue;
        expect(firstNew, greaterThan(0), reason: '$slot');
      }
      final design = _planIdsFor(designInput());
      expect(design.intersection(_minimal.keys.toSet()), isEmpty);
    });

    test('sala de acasă din prompturi primește exercițiile ei', () {
      final ids = _planIds(_homeGym);
      expect(
        ids,
        containsAll([
          ExerciseId.barbellBenchPress,
          ExerciseId.barbellBackSquat,
          ExerciseId.barbellOverheadPress,
          ExerciseId.legCurlBenchLying,
          ExerciseId.legExtensionBench,
        ]),
      );
      // Ganterele lipsesc, deci nimic cu gantere.
      expect(ids.map(ExerciseCatalog.byId).where((e) => e.gear == EquipmentType.dumbbells), isEmpty);
    });

    test('scripetele de perete face exercițiile la cablu, în afară de cele cu mânere din ambele părți', () {
      const wall = {EquipmentType.wallCable};
      for (final id in [
        ExerciseId.seatedCableRow,
        ExerciseId.cableFacePull,
        ExerciseId.cableTricepsPushdown,
        ExerciseId.cableCurl,
        ExerciseId.cableKneelingPulldown,
        ExerciseId.cableGluteKickback,
        ExerciseId.cableKneelingCrunch,
      ]) {
        expect(ExerciseCatalog.byId(id).isAvailableWith(wall), isTrue, reason: '$id');
      }
      expect(ExerciseCatalog.byId(ExerciseId.cableChestPress).isAvailableWith(wall), isFalse);
      expect(ExerciseCatalog.byId(ExerciseId.cableFly).isAvailableWith(wall), isFalse);
    });

    test('fără scripete și gantere, împinsul orizontal e cu bara', () {
      const rackOnly = {EquipmentType.powerRack, EquipmentType.barbell, EquipmentType.flatBench};
      expect(_planIds(rackOnly), containsAll([ExerciseId.barbellBenchPress, ExerciseId.barbellBackSquat]));
    });

    test('o durere la genunchi scoate genuflexiunile cu bara și atașamentul pentru picioare', () {
      final ids = _planIds(_homeGym, injuries: {BodyArea.knee});
      expect(
        ids.intersection({ExerciseId.barbellBackSquat, ExerciseId.legExtensionBench, ExerciseId.legCurlBenchLying}),
        isEmpty,
      );
    });

    test('antrenamentul în plus pentru picioare are și locul fesierilor', () {
      expect(ExtraWorkoutPlanner.groupSlots[MuscleGroup.legs], contains(SessionTemplates.glutes));
    });
  });

  group('ReplacementFinder', () {
    List<ExerciseId> options(ExerciseId current, Set<EquipmentType> equipment, {ReplacementReason? reason}) => [
      for (final o in ReplacementFinder.find(
        current: current,
        inSession: const {},
        equipment: equipment,
        injuries: const {},
        reason: reason,
      ))
        o.exercise.id,
    ];

    test('aparatul de extensii e ocupat → atașamentul de la bancă', () {
      expect(
        options(ExerciseId.legExtension, {
          EquipmentType.legExtensionMachine,
          EquipmentType.benchLegAttachment,
          EquipmentType.adjustableBench,
        }, reason: ReplacementReason.busy),
        contains(ExerciseId.legExtensionBench),
      );
    });

    test('tras la helcometru, acasă → din genunchi la scripetele de perete sau tracțiuni asistate', () {
      final ids = options(ExerciseId.cableLatPulldown, _homeGym);
      expect(ids, isNotEmpty);
      expect(ids.first, ExerciseId.cableKneelingPulldown);
      expect(ids, contains(ExerciseId.bandAssistedPullUp));
    });

    test('fiecare exercițiu nou poate fi și înlocuit, și propus ca înlocuitor', () {
      final everything = {...EquipmentType.values};
      for (final MapEntry(key: id, value: equipment) in _minimal.entries) {
        expect(options(id, everything), isNotEmpty, reason: '$id');
        // Cu echipamentul lui plus sala de acasă, apare printre variante la cel puțin un exercițiu.
        final home = {..._homeGym, ...equipment};
        final offered = {for (final e in ExerciseCatalog.all) ...options(e.id, home)};
        expect(offered, contains(id), reason: '$id');
      }
    });
  });

  group('recunoașterea simulată', () {
    test('acasă găsește, după cele trei din design, echipamentul nou', () {
      final types = MockEquipmentRecognizer.homeSequence.map((d) => d.type).toList();
      expect(types.take(3), [
        EquipmentType.adjustableDumbbells,
        EquipmentType.adjustableBench,
        EquipmentType.exerciseBike,
      ]);
      expect(
        types.skip(3),
        containsAll([
          EquipmentType.powerRack,
          EquipmentType.wallCable,
          EquipmentType.romanChair,
          EquipmentType.benchLegAttachment,
          EquipmentType.abWheel,
          EquipmentType.resistanceBands,
        ]),
      );
    });

    test('echipamentul nou e o familie separată: nu se confundă cu iconițele împrumutate', () {
      for (final t in [EquipmentType.powerRack, EquipmentType.wallCable, EquipmentType.abWheel]) {
        expect(t.similar, [t]);
      }
      expect(EquipmentType.barbell.similar, isNot(contains(EquipmentType.powerRack)));
      expect(EquipmentType.cableStation.similar, isNot(contains(EquipmentType.wallCable)));
      expect(EquipmentGroups.cable, containsAll([EquipmentType.cableStation, EquipmentType.wallCable]));
    });
  });
}

Set<ExerciseId> _planIdsFor(PlanInput input) => {
  for (final s in PlanGenerator.generate(input).sessions)
    for (final e in s.exercises) e.exercise.id,
};
