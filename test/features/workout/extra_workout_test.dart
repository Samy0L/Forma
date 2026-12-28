import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/domain/muscle.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/split_planner.dart';
import 'package:forma/features/plan/domain/warmup.dart';
import 'package:forma/features/plan/domain/weekly_plan.dart';
import 'package:forma/features/workout/domain/extra_workout.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

void main() {
  // Joi, 17 decembrie 2026, la 10:00.
  final now = DateTime(2026, 12, 17, 10);
  final gym = designSavedPlan().generate();

  /// [sets] serii la [exercise], terminate la [at].
  WorkoutLog workout(DateTime at, Map<ExerciseId, int> sets) => workoutOn(at, [
    for (final e in sets.entries) exerciseLog(e.key, targetSets: e.value, weightKg: 20, at: at),
  ], id: 'w-${at.millisecondsSinceEpoch}-${sets.keys.first.name}');

  ExtraWorkout plan(
    List<WorkoutLog> workouts, {
    WeeklyPlan? on,
    DateTime? at,
    SessionLength length = SessionLength.min45,
    int variant = 0,
  }) => ExtraWorkoutPlanner.plan(
    plan: on ?? gym,
    history: WorkoutHistory(workouts),
    now: at ?? now,
    length: length,
    variant: variant,
  );

  Set<MuscleGroup> primaryGroups(Exercise e) => {for (final m in e.primaryMuscles) MuscleGroup.of(m)};
  Set<MuscleGroup> involvedGroups(Exercise e) => {
    ...primaryGroups(e),
    for (final m in e.secondaryMuscles) MuscleGroup.of(m),
  };
  List<Exercise> exercises(ExtraWorkout w) => [for (final p in w.session.exercises) p.exercise];

  final yesterday = DateTime(2026, 12, 16, 18);
  final twoDaysAgo = DateTime(2026, 12, 15, 18);

  group('oboseala', () {
    test('ponderile după vechime: 1, 0,6, 0,3, apoi nimic', () {
      expect(MuscleFatigue.recencyWeight(const Duration(hours: 20)), 1);
      expect(MuscleFatigue.recencyWeight(const Duration(hours: 30)), 0.6);
      expect(MuscleFatigue.recencyWeight(const Duration(hours: 60)), 0.3);
      expect(MuscleFatigue.recencyWeight(const Duration(hours: 80)), 0);
    });

    test('mușchii secundari primesc jumătate; mobilitatea și setul de test nu contează', () {
      final f = MuscleFatigue.of(
        WorkoutHistory([
          workout(yesterday, {ExerciseId.seatedCableRow: 4, ExerciseId.catCow: 3}),
        ]),
        now,
      );
      expect(f.score[MuscleGroup.back], 4);
      expect(f.score[MuscleGroup.arms], 2); // biceps, secundar
      expect(f.primarySets[MuscleGroup.back], 4);
      expect(f.recentWork, [RecentWork(MuscleGroup.back, DateTime(2026, 12, 16))]);
    });
  });

  test('nimic făcut în ultimele 3 zile → corp întreg', () {
    final w = plan([workout(DateTime(2026, 12, 13, 18), {ExerciseId.legPress: 6})]);
    expect(w.kind, ExtraWorkoutKind.fullBody);
    expect(w.focus, isEmpty);
    expect(w.recent, isEmpty);
    expect(w.session.kind, SessionKind.extra);
    expect(w.session.exercises, hasLength(SessionLength.min45.exerciseCount));
    expect(exercises(w).any((e) => e.isMobility), isFalse);
    expect(w.warnings, isEmpty);
  });

  test('picioarele ieri, pieptul alaltăieri → cele mai odihnite grupe: spate și umeri', () {
    final w = plan([
      workout(twoDaysAgo, {ExerciseId.machineChestPress: 3}),
      workout(yesterday, {ExerciseId.legPress: 6}),
    ]);
    expect(w.kind, ExtraWorkoutKind.focused);
    expect(w.focus, [MuscleGroup.back, MuscleGroup.shoulders]);
    expect(w.recent, [
      RecentWork(MuscleGroup.legs, DateTime(2026, 12, 16)),
      RecentWork(MuscleGroup.chest, DateTime(2026, 12, 15)),
    ]);
    expect(w.session.exercises, hasLength(SessionLength.min45.exerciseCount));
    for (final e in exercises(w)) {
      expect({MuscleGroup.back, MuscleGroup.shoulders, MuscleGroup.abs}.containsAll(primaryGroups(e)), isTrue, reason: e.id.name);
    }
    expect(exercises(w).any((e) => primaryGroups(e).contains(MuscleGroup.abs)), isTrue);
  });

  test('la egalitate decide accentul: „Partea de sus” pune pieptul înaintea picioarelor', () {
    // Spatele a lucrat (umerii și brațele, ca secundari): picioarele și pieptul sunt la 0.
    final history = [workout(yesterday, {ExerciseId.seatedCableRow: 2})];
    expect(plan(history).focus, [MuscleGroup.legs, MuscleGroup.chest]);
    final upper = designSavedPlan(input: designInput(focus: TrainingFocus.upperBody)).generate();
    expect(plan(history, on: upper).focus, [MuscleGroup.chest, MuscleGroup.legs]);
  });

  test('totul obosit → mobilitate și cardio ușor', () {
    final w = plan([
      workout(yesterday, {
        ExerciseId.legPress: 6,
        ExerciseId.seatedCableRow: 6,
        ExerciseId.machineChestPress: 6,
        ExerciseId.machineShoulderPress: 6,
        ExerciseId.cableCurl: 6,
      }),
    ]);
    expect(w.kind, ExtraWorkoutKind.recovery);
    expect(w.focus, isEmpty);
    expect(exercises(w).every((e) => e.isMobility), isTrue);
    expect(exercises(w), isNotEmpty);
    expect(w.cardio, const EasyCardio(minutes: 15, onBike: false), reason: 'sala din design n-are bicicletă');
    final bikeOnly = designSavedPlan(
      input: designInput(profile: EquipmentProfileKind.home, equipment: const {EquipmentType.exerciseBike}),
    ).generate();
    expect(
      plan(
        [workout(yesterday, {ExerciseId.legPress: 6, ExerciseId.seatedCableRow: 6, ExerciseId.machineChestPress: 6, ExerciseId.machineShoulderPress: 6, ExerciseId.cableCurl: 6})],
        on: bikeOnly,
      ).cardio,
      const EasyCardio(minutes: 15, onBike: true),
    );
    expect(
      plan(
        [workout(yesterday, {ExerciseId.legPress: 6, ExerciseId.seatedCableRow: 6, ExerciseId.machineChestPress: 6, ExerciseId.machineShoulderPress: 6, ExerciseId.cableCurl: 6})],
        length: SessionLength.min30,
        on: designSavedPlan(
          input: designInput(profile: EquipmentProfileKind.home, equipment: const {EquipmentType.dumbbells}),
        ).generate(),
      ).cardio,
      const EasyCardio(minutes: 10, onBike: false),
    );
  });

  group('doar gantere', () {
    final home = designSavedPlan(
      input: designInput(profile: EquipmentProfileKind.home, equipment: const {EquipmentType.dumbbells}, strength: const {}),
    ).generate();

    test('corp întreg: doar exerciții posibile cu gantere', () {
      final w = plan(const [], on: home);
      expect(exercises(w), isNotEmpty);
      for (final e in exercises(w)) {
        expect(e.isAvailableWith(const {EquipmentType.dumbbells}), isTrue, reason: e.id.name);
      }
    });

    test('pe grupe: tot doar cu gantere', () {
      final w = plan([workout(yesterday, {ExerciseId.gobletSquat: 6})], on: home);
      expect(w.kind, ExtraWorkoutKind.focused);
      expect(exercises(w), isNotEmpty);
      for (final e in exercises(w)) {
        expect(e.isAvailableWith(const {EquipmentType.dumbbells}), isTrue, reason: e.id.name);
      }
    });
  });

  group('accidentare la umăr', () {
    final shoulder = designSavedPlan(input: designInput(injuries: const {BodyArea.shoulder})).generate();

    test('corp întreg: niciun exercițiu care solicită umărul', () {
      final w = plan(const [], on: shoulder);
      expect(exercises(w), isNotEmpty);
      expect(exercises(w).any((e) => e.stressesAny(const {BodyArea.shoulder})), isFalse);
    });

    test('pe grupe: nici când umerii sunt odihniți', () {
      final w = plan([workout(yesterday, {ExerciseId.legPress: 6})], on: shoulder);
      expect(exercises(w), isNotEmpty);
      expect(exercises(w).any((e) => e.stressesAny(const {BodyArea.shoulder})), isFalse);
    });

    test('la recuperare: mobilitatea care nu solicită umărul', () {
      final w = plan([
        workout(yesterday, {
          ExerciseId.legPress: 6,
          ExerciseId.seatedCableRow: 6,
          ExerciseId.machineChestPress: 6,
          ExerciseId.machineShoulderPress: 6,
          ExerciseId.cableCurl: 6,
        }),
      ], on: shoulder);
      expect(w.kind, ExtraWorkoutKind.recovery);
      expect(exercises(w).any((e) => e.stressesAny(const {BodyArea.shoulder})), isFalse);
    });
  });

  test('o grupă lucrată intens nu e solicitată de exerciții cu greutăți, nici ca secundară', () {
    final intense = plan([workout(yesterday, {ExerciseId.legPress: 6, ExerciseId.machineShoulderPress: 6})]);
    for (final e in exercises(intense)) {
      if (e.load.isWeighted) {
        expect(involvedGroups(e).contains(MuscleGroup.shoulders), isFalse, reason: e.id.name);
      }
    }
    expect(exercises(intense), isNotEmpty);
    // Fără umerii lucrați intens, presa de piept la aparat (umeri secundari) e prima alegere.
    final light = plan([workout(yesterday, {ExerciseId.legPress: 6, ExerciseId.machineShoulderPress: 3})]);
    expect(exercises(light).map((e) => e.id), contains(ExerciseId.machineChestPress));
    expect(exercises(intense).map((e) => e.id), isNot(contains(ExerciseId.machineChestPress)));
  });

  group('avertismente', () {
    test('a 3-a zi la rând', () {
      final w = plan([
        workout(twoDaysAgo, {ExerciseId.legPress: 3}),
        workout(yesterday, {ExerciseId.machineChestPress: 3}),
      ]);
      expect(w.warnings, {ExtraWorkoutWarning.thirdDayInRow});
      expect(plan([workout(yesterday, {ExerciseId.machineChestPress: 3})]).warnings, isEmpty);
    });

    test('peste 5 antrenamente în săptămână', () {
      final saturday = DateTime(2026, 12, 19, 10);
      final week = [
        for (var d = 14; d <= 18; d++) workout(DateTime(2026, 12, d, 18), {ExerciseId.plank: 3}),
      ];
      final w = plan(week, at: saturday);
      expect(w.warnings, containsAll([ExtraWorkoutWarning.overWeeklyLimit, ExtraWorkoutWarning.thirdDayInRow]));
      expect(plan(week.take(4).toList(), at: saturday).warnings.contains(ExtraWorkoutWarning.overWeeklyLimit), isFalse);
    });
  });

  test('sesiunea e de azi, cu încălzirea profilului', () {
    final w = plan(const []);
    expect(w.session.day.index, now.weekday - 1);
    expect(w.session.warmup, WarmupCardio.highKneesMarch, reason: 'sala din design n-are bicicletă');
    final withBike = designSavedPlan(input: designInput(equipment: {...designGym, EquipmentType.exerciseBike})).generate();
    expect(plan(const [], on: withBike).session.warmup, WarmupCardio.exerciseBike);
  });

  test('„Altă variantă”: aceleași grupe, alte exerciții unde există alternative', () {
    final history = [
      workout(twoDaysAgo, {ExerciseId.machineChestPress: 3}),
      workout(yesterday, {ExerciseId.legPress: 6}),
    ];
    final first = plan(history);
    final second = plan(history, variant: 1);
    expect(second.focus, first.focus);
    expect(second.session.exercises, hasLength(first.session.exercises.length));
    expect(exercises(second), isNot(exercises(first)));
    for (final e in exercises(second)) {
      expect({...first.focus, MuscleGroup.abs}.containsAll(primaryGroups(e)), isTrue, reason: e.id.name);
    }
    expect(exercises(second).toSet(), hasLength(exercises(second).length), reason: 'fără dubluri');
    expect(exercises(plan(history, variant: 2)), isNotEmpty);
  });

  test('ziua de ieri: „E a doua zi la rând”', () {
    expect(plan([workout(yesterday, {ExerciseId.machineChestPress: 3})]).trainedYesterday, isTrue);
    expect(plan([workout(twoDaysAgo, {ExerciseId.machineChestPress: 3})]).trainedYesterday, isFalse);
  });
}
