import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/exercise_catalog.dart';
import 'package:forma/features/plan/domain/plan_generator.dart';
import 'package:forma/features/workout/domain/replacement_finder.dart';

import '../../support/plan_fixtures.dart';

void main() {
  final plan = PlanGenerator.generate(designInput());
  final monday = {for (final e in plan.sessions.first.exercises) e.exercise.id};

  List<ExerciseId> find(
    ExerciseId current, {
    Set<ExerciseId>? inSession,
    Set<EquipmentType> equipment = designGym,
    Set<BodyArea> injuries = const {},
    ReplacementReason? reason,
  }) => [
    for (final o in ReplacementFinder.find(
      current: current,
      inSession: inSession ?? monday,
      equipment: equipment,
      injuries: injuries,
      reason: reason,
    ))
      o.exercise.id,
  ];

  test('presa de piept din design: împins cu gantere (cel mai apropiat), presă la scripete, flotări', () {
    final options = ReplacementFinder.find(
      current: ExerciseId.machineChestPress,
      inSession: monday,
      equipment: designGym,
      injuries: const {},
    );
    expect(options.map((o) => o.exercise.id), [
      ExerciseId.dumbbellBenchPress,
      ExerciseId.cableChestPress,
      ExerciseId.pushUp,
    ]);
    expect(options.map((o) => o.closest), [true, false, false]);
  });

  test('toate variantele: posibile cu echipamentul, aceiași mușchi, nu din sesiune, cel mult 3', () {
    for (final session in plan.sessions) {
      final ids = {for (final e in session.exercises) e.exercise.id};
      for (final planned in session.exercises) {
        for (final reason in [null, ...ReplacementReason.values]) {
          final options = find(planned.exercise.id, inSession: ids, reason: reason);
          expect(options.length, lessThanOrEqualTo(ReplacementFinder.maxOptions));
          for (final id in options) {
            final e = ExerciseCatalog.byId(id);
            expect(ids.contains(id), isFalse, reason: '$id e deja în sesiune');
            expect(e.isAvailableWith(designGym), isTrue, reason: '$id cu sala din design');
            expect(e.primaryMuscles.any(planned.exercise.primaryMuscles.contains), isTrue, reason: '$id');
            expect(e.isMobility, planned.exercise.isMobility);
          }
        }
      }
    }
  });

  test('acasă, fără aparate: doar exerciții fără aparat', () {
    final options = find(ExerciseId.plank, inSession: const {}, equipment: const {});
    expect(options, unorderedEquals([ExerciseId.deadBug, ExerciseId.sidePlank]));
    // Flotările sunt singurul exercițiu de piept fără aparat.
    expect(find(ExerciseId.pushUp, inSession: const {}, equipment: const {}), isEmpty);
    expect(options.every((id) => ExerciseCatalog.byId(id).requires.isEmpty), isTrue);
  });

  test('„Aparat ocupat” → alt aparat decât cel de acum', () {
    final options = find(ExerciseId.seatedCableRow, reason: ReplacementReason.busy);
    expect(options, isNotEmpty);
    expect(options.every((id) => ExerciseCatalog.byId(id).gear != EquipmentType.cableStation), isTrue);
  });

  test('„Simt disconfort” → fără exerciții care solicită aceleași zone', () {
    final options = find(ExerciseId.legPress, reason: ReplacementReason.discomfort);
    expect(options, isNotEmpty);
    expect(options.every((id) => !ExerciseCatalog.byId(id).stresses.contains(BodyArea.knee)), isTrue);
  });

  test('zonele cu durere din profil sunt evitate', () {
    final options = find(ExerciseId.machineChestPress, injuries: {BodyArea.shoulder});
    expect(options.every((id) => !ExerciseCatalog.byId(id).stresses.contains(BodyArea.shoulder)), isTrue);
  });

  test('fără variante posibile → listă goală', () {
    expect(find(ExerciseId.calfRaise, inSession: const {}, equipment: const {}), isEmpty);
  });

  test('a doua și a treia variantă preferă alt aparat', () {
    final gears = find(ExerciseId.machineChestPress).map((id) => ExerciseCatalog.byId(id).gear).toList();
    expect(gears.toSet().length, gears.length);
  });
}
