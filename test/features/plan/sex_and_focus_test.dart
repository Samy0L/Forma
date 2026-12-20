import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/plan/domain/body_zone.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/exercise_catalog.dart';
import 'package:forma/features/plan/domain/plan_generator.dart';
import 'package:forma/features/plan/domain/start_weight.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/plan/domain/weekly_plan.dart';

import '../../support/plan_fixtures.dart';

/// Sesiunile pentru 1–7 zile, în sală și acasă, pentru fiecare durată.
Iterable<WeeklyPlan> _plans({required Sex sex, TrainingFocus focus = TrainingFocus.balanced}) sync* {
  for (final length in SessionLength.values) {
    for (final (profile, equipment) in [
      (EquipmentProfileKind.gym, designGym),
      (EquipmentProfileKind.home, const <EquipmentType>{}),
    ]) {
      for (var count = 1; count <= 7; count++) {
        yield PlanGenerator.generate(
          designInput(
            sex: sex,
            focus: focus,
            sessionLength: length,
            profile: profile,
            equipment: equipment,
            days: Weekday.values.take(count).toSet(),
            strength: const {},
          ),
        );
      }
    }
  }
}

List<(ExerciseId, Prescription)> _shape(WeeklyPlan plan) => [
  for (final s in plan.sessions)
    for (final e in s.exercises) (e.exercise.id, e.prescription),
];

double? _kg(PlannedExercise e) => switch (e.load) {
  WeightLoad(:final kg) => kg,
  _ => null,
};

int _sets(PlannedSession s, [BodyZone? zone]) => s.exercises
    .where((e) => zone == null || BodyZone.of(e.exercise) == zone)
    .fold(0, (sum, e) => sum + e.prescription.sets);

void main() {
  group('zona corpului', () {
    test('după mușchii principali', () {
      expect(BodyZone.of(ExerciseCatalog.byId(ExerciseId.machineChestPress)), BodyZone.upper);
      expect(BodyZone.of(ExerciseCatalog.byId(ExerciseId.seatedCableRow)), BodyZone.upper);
      expect(BodyZone.of(ExerciseCatalog.byId(ExerciseId.legPress)), BodyZone.lower);
      expect(BodyZone.of(ExerciseCatalog.byId(ExerciseId.plank)), BodyZone.core);
    });
  });

  group('greutatea implicită după sex', () {
    final weighted = [
      for (final e in ExerciseCatalog.all)
        if (e.load.stepKg != null && e.defaultLoadKg > 0) e,
    ];

    test('„Bărbat” = valorile din catalog (design)', () {
      for (final e in weighted) {
        expect(DefaultLoad.of(e, Sex.male), e.defaultLoadKg, reason: e.id.name);
      }
    });

    test('„Femeie” = mai puțin, mai ales sus; multiplu de pas, cel puțin un pas', () {
      expect(DefaultLoad.of(ExerciseCatalog.byId(ExerciseId.machineChestPress), Sex.female), 10);
      expect(DefaultLoad.of(ExerciseCatalog.byId(ExerciseId.legPress), Sex.female), 45);
      for (final e in weighted) {
        final kg = DefaultLoad.of(e, Sex.female);
        final step = e.load.stepKg!;
        expect(kg, lessThanOrEqualTo(e.defaultLoadKg), reason: e.id.name);
        expect(kg, greaterThanOrEqualTo(step), reason: e.id.name);
        expect((kg / step - (kg / step).round()).abs(), lessThan(1e-9), reason: e.id.name);
      }
    });

    test('„Prefer să nu spun” = cele mai prudente valori (ca la „Femeie”)', () {
      for (final e in weighted) {
        expect(DefaultLoad.of(e, Sex.unspecified), DefaultLoad.of(e, Sex.female), reason: e.id.name);
      }
    });

    test('fără greutate (corpul propriu) nu se schimbă nimic', () {
      for (final e in ExerciseCatalog.all.where((e) => e.load.stepKg == null)) {
        expect(DefaultLoad.of(e, Sex.female), e.defaultLoadKg, reason: e.id.name);
      }
    });
  });

  group('sexul în plan', () {
    test('aceleași exerciții, serii și repetări pentru toate variantele', () {
      final male = _plans(sex: Sex.male).map(_shape).toList();
      for (final sex in [Sex.female, Sex.unspecified]) {
        expect(_plans(sex: sex).map(_shape).toList(), male, reason: sex.name);
      }
    });

    test('doar greutățile diferă: „Femeie” ≤ „Bărbat”, unele strict mai mici', () {
      final male = _plans(sex: Sex.male).toList();
      final female = _plans(sex: Sex.female).toList();
      var lower = 0;
      for (var i = 0; i < male.length; i++) {
        final m = [for (final s in male[i].sessions) ...s.exercises];
        final f = [for (final s in female[i].sessions) ...s.exercises];
        for (var j = 0; j < m.length; j++) {
          final (mk, fk) = (_kg(m[j]), _kg(f[j]));
          if (mk == null) continue;
          expect(fk, lessThanOrEqualTo(mk));
          if (fk! < mk) lower++;
        }
      }
      expect(lower, greaterThan(0));
    });

    test('forța introdusă în Forță e folosită la fel, oricare ar fi sexul', () {
      for (final sex in Sex.values) {
        final plan = PlanGenerator.generate(designInput(sex: sex));
        final chest = plan.sessions.first.exercises.firstWhere((e) => e.exercise.id == ExerciseId.machineChestPress);
        expect(chest.load, const WeightLoad(20, LoadKind.machine), reason: sex.name);
      }
    });
  });

  group('accentul', () {
    test('„Echilibrat” nu schimbă planul', () {
      final plan = PlanGenerator.generate(designInput());
      expect(
        PlanGenerator.applyFocus(plan.sessions.first.exercises, TrainingFocus.balanced),
        plan.sessions.first.exercises,
      );
    });

    for (final focus in [TrainingFocus.lowerBody, TrainingFocus.upperBody]) {
      test('${focus.name}: aceleași exerciții, în aceeași ordine, cu același total de serii (aceeași durată)', () {
        final balanced = _plans(sex: Sex.male).toList();
        final focused = _plans(sex: Sex.male, focus: focus).toList();
        final target = focus == TrainingFocus.lowerBody ? BodyZone.lower : BodyZone.upper;
        var moved = 0;
        for (var i = 0; i < balanced.length; i++) {
          for (var k = 0; k < balanced[i].sessions.length; k++) {
            final (b, f) = (balanced[i].sessions[k], focused[i].sessions[k]);
            expect([for (final e in f.exercises) e.exercise.id], [for (final e in b.exercises) e.exercise.id]);
            expect(_sets(f), _sets(b));
            expect(_sets(f, target), greaterThanOrEqualTo(_sets(b, target)));
            expect(_sets(f, BodyZone.core), _sets(b, BodyZone.core));
            for (var j = 0; j < f.exercises.length; j++) {
              final (be, fe) = (b.exercises[j], f.exercises[j]);
              expect(fe.load, be.load);
              expect(fe.prescription.dose, be.prescription.dose);
              if (fe.prescription.sets > be.prescription.sets) {
                expect(fe.prescription.sets, lessThanOrEqualTo(PlanGenerator.maxFocusSets));
              }
              if (fe.prescription.sets < be.prescription.sets) {
                expect(fe.prescription.sets, greaterThanOrEqualTo(PlanGenerator.minDonorSets));
              }
            }
            if (_sets(f, target) > _sets(b, target)) moved++;
          }
        }
        expect(moved, greaterThan(0));
      });
    }

    test('scenariul din design, „Picioare și fesieri”: partea de jos primește serii de la partea de sus', () {
      final balanced = PlanGenerator.generate(designInput()).sessions.first;
      final lower = PlanGenerator.generate(designInput(focus: TrainingFocus.lowerBody)).sessions.first;
      expect(_sets(lower, BodyZone.lower), greaterThan(_sets(balanced, BodyZone.lower)));
      expect(_sets(lower, BodyZone.upper), lessThan(_sets(balanced, BodyZone.upper)));
      expect(_sets(lower), _sets(balanced));
    });
  });
}
