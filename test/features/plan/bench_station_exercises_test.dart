import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/domain/muscle.dart';
import 'package:forma/features/catalog/domain/exercise_key.dart';
import 'package:forma/features/exercise/presentation/exercise_l10n.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/exercise_catalog.dart';
import 'package:forma/features/plan/domain/plan_generator.dart';
import 'package:forma/features/plan/domain/session_templates.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/workout/domain/extra_workout.dart';
import 'package:forma/features/workout/domain/replacement_finder.dart';
import 'package:forma/l10n/app_localizations.dart';

import '../../support/plan_fixtures.dart';

const _bar = EquipmentType.barbell;
const _station = EquipmentType.benchPressStation;
const _sitUp = EquipmentType.sitUpBench;
const _press = ExerciseId.barbellBenchPress;
const _abs = {ExerciseId.declineBenchCrunch, ExerciseId.declineBenchKneeRaise};

/// Exercițiile din toate planurile: 1–7 zile, 60 de minute, primele variante din „Generează alt plan”.
Set<ExerciseId> _planned(Set<EquipmentType> equipment, {Set<BodyArea> injuries = const {}}) => {
  for (var days = 1; days <= 7; days++)
    for (var variant = 0; variant < 8; variant++)
      for (final s in PlanGenerator.generate(
        designInput(
          days: Weekday.values.take(days).toSet(),
          equipment: equipment,
          strength: const {},
          injuries: injuries,
          sessionLength: SessionLength.min60,
        ),
        variant: variant,
      ).sessions)
        for (final e in s.exercises) e.exercise.id,
};

List<ExerciseId> _options(ExerciseId current, Set<EquipmentType> equipment, {Set<BodyArea> injuries = const {}}) => [
  for (final o in ReplacementFinder.find(
    current: current,
    inSession: const {},
    equipment: equipment,
    injuries: injuries,
  ))
    o.exercise.id,
];

void main() {
  group('banca cu suport pentru împins', () {
    test('împinsul cu bara: suportul și bara dreaptă ajung, fără rack și fără altă bancă', () {
      final press = ExerciseCatalog.byId(_press);
      for (final (equipment, available) in [
        ({_station, _bar}, true),
        ({_station}, false),
        ({_station, EquipmentType.ezBar}, false),
        ({_bar}, false),
        ({_bar, EquipmentType.flatBench}, false),
        ({_bar, EquipmentType.powerRack}, false),
        ({_bar, EquipmentType.powerRack, EquipmentType.adjustableBench}, true),
        ({_bar, _station, EquipmentType.flatBench}, true),
      ]) {
        expect(press.isAvailableWith(equipment), available, reason: '$equipment');
        expect(_planned(equipment).contains(_press), available, reason: 'planul cu $equipment');
        expect(
          _options(ExerciseId.machineChestPress, equipment).contains(_press),
          available,
          reason: 'înlocuirea cu $equipment',
        );
      }
    });

    test('nu ține loc de rack la genuflexiuni și nici de bancă la celelalte exerciții', () {
      for (final others in [
        <EquipmentType>{},
        {_bar},
        {_bar, EquipmentType.ezBar, EquipmentType.dumbbells, EquipmentType.resistanceBands, EquipmentType.benchLegAttachment},
      ]) {
        final without = {for (final e in ExerciseCatalog.all) if (e.isAvailableWith(others)) e.id};
        final withStation = {for (final e in ExerciseCatalog.all) if (e.isAvailableWith({...others, _station})) e.id};
        expect(withStation.difference(without), others.contains(_bar) ? {_press} : isEmpty, reason: '$others');
      }
    });

    test('Forța cere și împinsul cu bara', () {
      expect(PlanGenerator.keyLifts(equipment: {_station, _bar}).map((e) => e.id), contains(_press));
      expect(PlanGenerator.keyLifts(equipment: {_station}).map((e) => e.id), isNot(contains(_press)));
    });

    test('ghidul recomandă pe cineva alături la greutăți mari (ro/en)', () {
      expect(
        _press.guide(lookupAppLocalizations(AppLocalizations.supportedLocales.firstWhere((l) => l.languageCode == 'ro')))
            .steps
            .last,
        contains('La greutăți mari, lucrează cu cineva lângă tine.'),
      );
      expect(
        _press.guide(lookupAppLocalizations(AppLocalizations.supportedLocales.firstWhere((l) => l.languageCode == 'en')))
            .steps
            .last,
        contains('With heavy weights, train with someone next to you.'),
      );
    });
  });

  group('banca pentru abdomene', () {
    test('abdomenele și ridicările de genunchi apar în plan doar cu banca în profil', () {
      expect(_planned({_sitUp}), containsAll(_abs));
      expect(_planned(EquipmentType.values.toSet().difference({_sitUp})).intersection(_abs), isEmpty);
    });

    test('stau după variantele de dinainte: primul plan rămâne cu plank și dead bug', () {
      for (final slot in [SessionTemplates.core, SessionTemplates.coreDeadBugFirst]) {
        expect(slot.skip(slot.length - 2).toSet(), _abs);
      }
      PlanGenerator.generate(designInput(equipment: {...designGym, _sitUp, _station})).sessions.forEach((s) {
        expect(s.exercises.map((e) => e.exercise.id).toSet().intersection({..._abs, _press}), isEmpty);
      });
    });

    test('la dureri de spate sau de șold nu sunt propuse', () {
      for (final area in [BodyArea.lowerBack, BodyArea.hip]) {
        expect(_planned({_sitUp}, injuries: {area}).intersection(_abs), isEmpty, reason: '$area');
        expect(_options(ExerciseId.plank, {_sitUp}, injuries: {area}).toSet().intersection(_abs), isEmpty, reason: '$area');
      }
    });

    test('ReplacementFinder le propune la abdomen, doar cu banca, și le găsește înlocuitori', () {
      expect(_options(ExerciseId.plank, {_sitUp}).toSet().intersection(_abs), isNotEmpty);
      expect(_options(ExerciseId.declineBenchCrunch, {_sitUp}), contains(ExerciseId.declineBenchKneeRaise));
      expect(_options(ExerciseId.plank, const {}).toSet().intersection(_abs), isEmpty);
      for (final id in _abs) {
        expect(_options(id, const {}), isNotEmpty, reason: '$id');
      }
    });

    test('antrenamentul în plus le are la abdomen; fără greutate, cu cheia pentru clip', () {
      expect(ExtraWorkoutPlanner.groupSlots[MuscleGroup.abs]!.expand((s) => s), containsAll(_abs));
      for (final id in _abs) {
        expect(ExerciseCatalog.byId(id).load.isWeighted, isFalse);
        expect(ExerciseKey.parse(ExerciseKey.of(id)), id);
      }
      expect(ExerciseKey.of(ExerciseId.declineBenchKneeRaise), 'decline_bench_knee_raise');
    });

    test('ghidurile cer un unghi mic al băncii (începători), ro/en', () {
      for (final l in AppLocalizations.supportedLocales.map(lookupAppLocalizations)) {
        for (final id in _abs) {
          expect(id.guide(l).steps.first, contains(l.localeName == 'ro' ? 'unghi mic' : 'small angle'), reason: '$id');
        }
      }
    });
  });
}
