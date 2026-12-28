import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/plan_generator.dart';
import 'package:forma/features/plan/domain/split_planner.dart';
import 'package:forma/features/plan/domain/start_weight.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/plan/domain/warmup.dart';
import 'package:forma/features/plan/domain/weekly_plan.dart';

import '../../support/plan_fixtures.dart';

List<ExerciseId> _ids(PlannedSession s) => [for (final e in s.exercises) e.exercise.id];

/// Toate sesiunile pentru 1–7 zile.
Iterable<PlannedSession> _allSessions(PlanInput Function(Set<Weekday> days) input, {int variant = 0}) sync* {
  for (var count = 1; count <= 7; count++) {
    yield* PlanGenerator.generate(input(Weekday.values.take(count).toSet()), variant: variant).sessions;
  }
}

void main() {
  group('scenariul din design → Plan.dc.html', () {
    final plan = PlanGenerator.generate(designInput());

    test('3 sesiuni: Luni A, Miercuri B, Vineri A', () {
      expect(plan.split, SplitKind.fullBody);
      expect([for (final s in plan.sessions) (s.day, s.kind, s.variant)], [
        (Weekday.monday, SessionKind.fullBody, SessionVariant.a),
        (Weekday.wednesday, SessionKind.fullBody, SessionVariant.b),
        (Weekday.friday, SessionKind.fullBody, SessionVariant.a),
      ]);
    });

    test('Luni: exact cele 6 rânduri din design, cu serii și greutăți', () {
      final monday = plan.sessions.first.exercises;
      String row(PlannedExercise e) => '${e.exercise.id.name} ${e.prescription} @ ${e.load}'
          '${e.testSetFirst ? ' (test)' : ''}';
      expect(monday.map(row), [
        'machineChestPress 3 × 10 rep. @ 20.0 kg',
        'seatedCableRow 3 × 12 rep. @ 25.0 kg',
        'legPress 3 × 10 rep. @ 60.0 kg',
        'dumbbellLunge 2 × 8 rep. / parte @ 2 × 6.0 kg',
        // „Nu știu încă” → greutatea implicită din catalog și set de test.
        'dumbbellShoulderPress 3 × 10 rep. @ 2 × 6.0 kg (test)',
        'plank 3 × 30 s @ greutatea corpului',
      ]);
    });

    test('aparatul afișat sub fiecare exercițiu e cel din design', () {
      expect(plan.sessions.first.exercises.map((e) => e.exercise.gear), [
        EquipmentType.chestPressMachine,
        EquipmentType.cableStation,
        EquipmentType.legPressMachine,
        EquipmentType.dumbbells,
        EquipmentType.dumbbells,
        null,
      ]);
    });

    test('Vineri repetă Luni (A)', () {
      expect(_ids(plan.sessions[2]), _ids(plan.sessions[0]));
    });

    test('Miercuri (B): alte mișcări pentru aceleași grupe', () {
      expect(_ids(plan.sessions[1]), [
        ExerciseId.inclineDumbbellPress,
        ExerciseId.cableLatPulldown,
        ExerciseId.dumbbellRomanianDeadlift,
        ExerciseId.gobletSquat,
        ExerciseId.cableFly,
        ExerciseId.deadBug,
      ]);
    });

    test('sala din design n-are bicicletă: încălzire fără aparat, fără zone evitate, 5 aparate confirmate', () {
      expect(plan.sessions.every((s) => s.warmup == WarmupCardio.highKneesMarch), isTrue);
      expect(plan.avoidedAreas, isEmpty);
      expect(plan.equipmentCount, 5);
      expect(plan.variant, 0);
    });

    test('cu bara confirmată, sunt 6 aparate și planul A rămâne același', () {
      final withBar = PlanGenerator.generate(
        designInput(equipment: {...designGym, EquipmentType.barbell}),
      );
      expect(withBar.equipmentCount, 6);
      expect(_ids(withBar.sessions.first), _ids(plan.sessions.first));
    });
  });

  group('durata', () {
    test('30 min → 4 exerciții, 45 → 6, 60 → 7', () {
      for (final (length, count) in [
        (SessionLength.min30, 4),
        (SessionLength.min45, 6),
        (SessionLength.min60, 7),
      ]) {
        final plan = PlanGenerator.generate(designInput(sessionLength: length));
        for (final s in plan.sessions) {
          expect(s.exercises.length, count, reason: '$length ${s.kind} ${s.variant}');
        }
      }
    });

    test('30 min păstrează primele exerciții din șablon', () {
      final short = PlanGenerator.generate(designInput(sessionLength: SessionLength.min30));
      expect(_ids(short.sessions.first), [
        ExerciseId.machineChestPress,
        ExerciseId.seatedCableRow,
        ExerciseId.legPress,
        ExerciseId.dumbbellLunge,
      ]);
    });
  });

  group('echipamentul', () {
    const homeDumbbells = {EquipmentType.dumbbells};

    test('doar exerciții posibile cu aparatele confirmate, fără repetări în sesiune', () {
      for (final equipment in <Set<EquipmentType>>[
        designGym,
        homeDumbbells,
        {},
        {EquipmentType.cableStation},
        EquipmentType.values.toSet(),
      ]) {
        for (final s in _allSessions((days) => designInput(days: days, equipment: equipment))) {
          for (final e in s.exercises) {
            expect(e.exercise.isAvailableWith(equipment), isTrue, reason: '${e.exercise.id} cu $equipment');
          }
          expect(_ids(s).toSet().length, s.exercises.length, reason: '${s.kind} cu $equipment');
        }
      }
    });

    test('acasă, doar cu gantere: 6 exerciții cu gantere sau fără aparat, încălzire fără bicicletă', () {
      final plan = PlanGenerator.generate(
        designInput(profile: EquipmentProfileKind.home, equipment: homeDumbbells, strength: const {}),
      );
      expect(_ids(plan.sessions.first), [
        ExerciseId.dumbbellFloorPress,
        ExerciseId.oneArmDumbbellRow,
        ExerciseId.gobletSquat,
        ExerciseId.dumbbellLunge,
        ExerciseId.dumbbellShoulderPress,
        ExerciseId.plank,
      ]);
      expect(plan.sessions.first.warmup, WarmupCardio.highKneesMarch);
    });

    test('acasă cu bicicletă → încălzire cu bicicletă', () {
      final plan = PlanGenerator.generate(
        designInput(
          profile: EquipmentProfileKind.home,
          equipment: {EquipmentType.dumbbells, EquipmentType.exerciseBike},
        ),
      );
      expect(plan.sessions.first.warmup, WarmupCardio.exerciseBike);
    });

    test('fără niciun aparat: tot 6 exerciții, toate cu greutatea corpului', () {
      final plan = PlanGenerator.generate(designInput(equipment: const {}, strength: const {}));
      for (final s in plan.sessions) {
        expect(s.exercises.length, 6, reason: '${s.kind} ${s.variant}');
        expect(s.exercises.every((e) => e.load is BodyweightLoad), isTrue);
      }
      expect(plan.avoidedAreas, isEmpty, reason: 'lipsa aparatelor nu e o zonă evitată');
    });

    test('nicio zi aleasă → plan fără sesiuni', () {
      final plan = PlanGenerator.generate(designInput(days: const {}));
      expect(plan.sessions, isEmpty);
      expect(plan.split, isNull);
    });
  });

  group('obiectivul', () {
    PlannedExercise first(Goal goal, ExerciseId id) => PlanGenerator.generate(designInput(goal: goal))
        .sessions
        .first
        .exercises
        .firstWhere((e) => e.exercise.id == id);

    test('Slăbesc / Mă tonifiez → +2 repetări, aceeași greutate de start', () {
      for (final goal in [Goal.loseFat, Goal.tone]) {
        final chest = first(goal, ExerciseId.machineChestPress);
        expect(chest.prescription, const Prescription(3, RepsDose(12)));
        expect(chest.load, const WeightLoad(20, LoadKind.machine));
        expect(first(goal, ExerciseId.plank).prescription, const Prescription(3, HoldDose(30)));
      }
    });

    test('Sănătate → 2 serii', () {
      expect(first(Goal.health, ExerciseId.machineChestPress).prescription, const Prescription(2, RepsDose(10)));
      expect(first(Goal.health, ExerciseId.plank).prescription, const Prescription(2, HoldDose(30)));
    });
  });

  group('forța de start', () {
    PlannedExercise chest(Map<ExerciseId, StrengthEntry> strength) =>
        PlanGenerator.generate(designInput(strength: strength)).sessions.first.exercises.first;

    test('cunoscută → greutatea calculată cu Epley, fără set de test', () {
      final e = chest(const {ExerciseId.machineChestPress: StrengthEntry(weightKg: 30, reps: 10)});
      expect(e.load, const WeightLoad(30, LoadKind.machine)); // 40 × 0,75 = 30
      expect(e.testSetFirst, isFalse);
    });

    test('„Nu știu încă” → greutatea implicită și set de test', () {
      final e = chest(const {ExerciseId.machineChestPress: StrengthEntry(weightKg: 40, reps: 8, unknown: true)});
      expect(e.load, const WeightLoad(17.5, LoadKind.machine));
      expect(e.testSetFirst, isTrue);
    });

    test('necompletată → greutatea implicită, fără set de test', () {
      final e = chest(const {});
      expect(e.load, const WeightLoad(17.5, LoadKind.machine));
      expect(e.testSetFirst, isFalse);
    });

    test('gantere: greutatea e pe mână', () {
      final plan = PlanGenerator.generate(designInput());
      final shoulder = plan.sessions.first.exercises[4];
      expect((shoulder.load as WeightLoad).perHand, isTrue);
    });
  });

  group('accidentări', () {
    test('o zonă marcată nu mai apare în niciun exercițiu, pentru orice număr de zile', () {
      for (final area in BodyArea.values) {
        for (final equipment in <Set<EquipmentType>>[designGym, {}, EquipmentType.values.toSet()]) {
          for (final s in _allSessions(
            (days) => designInput(days: days, equipment: equipment, injuries: {area}),
          )) {
            for (final e in s.exercises) {
              expect(e.exercise.stresses, isNot(contains(area)), reason: '${e.exercise.id} cu $area');
            }
          }
        }
      }
    });

    test('genunchi: presa de picioare e înlocuită, fandările scoase, cu notă', () {
      final plan = PlanGenerator.generate(designInput(injuries: {BodyArea.knee}));
      final monday = _ids(plan.sessions.first);
      expect(monday, isNot(contains(ExerciseId.legPress)));
      expect(monday, isNot(contains(ExerciseId.dumbbellLunge)));
      // Locul genuflexiunilor primește alternativa fără genunchi.
      expect(monday[2], ExerciseId.gluteBridge);
      expect(plan.avoidedAreas, {BodyArea.knee});
      // Locul rămas liber e completat, ca sesiunea să-și păstreze durata.
      expect(monday.length, 6);
    });

    test('umăr: împinsul la piept devine împins de pe podea, împinsul la umeri e scos', () {
      final plan = PlanGenerator.generate(designInput(injuries: {BodyArea.shoulder}));
      final monday = _ids(plan.sessions.first);
      expect(monday.first, ExerciseId.dumbbellFloorPress);
      expect(monday, isNot(contains(ExerciseId.dumbbellShoulderPress)));
      expect(plan.avoidedAreas, {BodyArea.shoulder});
    });

    test('înlocuire fără pierdere → fără notă', () {
      // Spate jos: în B, îndreptările românești devin ridicări de bazin; A nu e afectat.
      final plan = PlanGenerator.generate(designInput(injuries: {BodyArea.lowerBack}));
      expect(_ids(plan.sessions[1]), isNot(contains(ExerciseId.dumbbellRomanianDeadlift)));
      expect(_ids(plan.sessions[1]), contains(ExerciseId.gluteBridge));
      expect(_ids(plan.sessions.first), _ids(PlanGenerator.generate(designInput()).sessions.first));
      expect(plan.avoidedAreas, isEmpty);
    });

    test('mai multe zone → nota le numește pe cele cu exerciții scoase', () {
      final plan = PlanGenerator.generate(
        designInput(injuries: {BodyArea.knee, BodyArea.shoulder, BodyArea.wrist}),
      );
      expect(plan.avoidedAreas, {BodyArea.knee, BodyArea.shoulder, BodyArea.wrist});
    });

    test('o zonă e în notă și când alternativa ei e deja folosită în sesiune', () {
      // Genunchi + spate jos: ridicările de bazin iau locul genuflexiunilor, așa că pentru
      // îndreptări (spate jos) nu mai rămâne nicio alternativă.
      final plan = PlanGenerator.generate(designInput(injuries: {BodyArea.knee, BodyArea.lowerBack}));
      expect(plan.avoidedAreas, {BodyArea.knee, BodyArea.lowerBack});
    });

    test('o zonă pe care n-o solicită nimic din plan → fără notă', () {
      final plan = PlanGenerator.generate(designInput(injuries: {BodyArea.elbow}));
      expect(plan.avoidedAreas, isEmpty);
      expect(_ids(plan.sessions.first), _ids(PlanGenerator.generate(designInput()).sessions.first));
    });
  });

  group('„Generează alt plan”', () {
    test('aceeași variantă → același plan', () {
      expect(
        _ids(PlanGenerator.generate(designInput(), variant: 1).sessions.first),
        _ids(PlanGenerator.generate(designInput(), variant: 1).sessions.first),
      );
    });

    test('altă variantă → alte exerciții, tot cu aparatele confirmate', () {
      final base = _ids(PlanGenerator.generate(designInput()).sessions.first);
      final next = PlanGenerator.generate(designInput(), variant: 1);
      expect(_ids(next.sessions.first), isNot(equals(base)));
      expect(next.variant, 1);
      for (final s in _allSessions((days) => designInput(days: days), variant: 1)) {
        expect(s.exercises.every((e) => e.exercise.isAvailableWith(designGym)), isTrue);
        expect(_ids(s).toSet().length, s.exercises.length);
      }
    });

    test('variantele respectă și accidentările', () {
      for (var variant = 0; variant < 5; variant++) {
        final plan = PlanGenerator.generate(designInput(injuries: {BodyArea.knee}), variant: variant);
        for (final s in plan.sessions) {
          expect(s.exercises.any((e) => e.exercise.stresses.contains(BodyArea.knee)), isFalse);
        }
      }
    });
  });

  group('exercițiile principale (ecranul Forță)', () {
    test('sala din design → presă piept, presă picioare, ramat la scripete, împins umeri', () {
      expect(PlanGenerator.keyLifts(equipment: designGym).map((e) => e.id), [
        ExerciseId.machineChestPress,
        ExerciseId.legPress,
        ExerciseId.seatedCableRow,
        ExerciseId.dumbbellShoulderPress,
      ]);
    });

    test('acasă cu gantere → variantele cu gantere', () {
      expect(PlanGenerator.keyLifts(equipment: {EquipmentType.dumbbells}).map((e) => e.id), [
        ExerciseId.dumbbellFloorPress,
        ExerciseId.gobletSquat,
        ExerciseId.oneArmDumbbellRow,
        ExerciseId.dumbbellShoulderPress,
      ]);
    });

    test('fără aparate → nimic de completat', () {
      expect(PlanGenerator.keyLifts(equipment: const {}), isEmpty);
    });

    test('cu durere de umăr → fără împins umeri', () {
      expect(
        PlanGenerator.keyLifts(equipment: designGym, injuries: {BodyArea.shoulder}).map((e) => e.id),
        [ExerciseId.dumbbellFloorPress, ExerciseId.legPress, ExerciseId.seatedCableRow],
      );
    });

    test('exercițiile principale sunt cele din planul A, ca greutățile introduse să fie folosite', () {
      final monday = _ids(PlanGenerator.generate(designInput()).sessions.first);
      for (final lift in PlanGenerator.keyLifts(equipment: designGym)) {
        expect(monday, contains(lift.id));
      }
    });
  });
}
