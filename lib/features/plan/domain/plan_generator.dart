import '../../onboarding/domain/equipment.dart';
import '../../onboarding/domain/onboarding_answers.dart';
import 'exercise.dart';
import 'body_zone.dart';
import 'exercise_catalog.dart';
import 'session_templates.dart';
import 'split_planner.dart';
import 'start_weight.dart';
import 'weekly_plan.dart';

/// Generează planul săptămânal din răspunsurile de onboarding.
///
/// Pentru fiecare zi aleasă ia șablonul sesiunii (vezi [SplitPlanner]) și completează locurile
/// în ordine până la numărul de exerciții al duratei (45 min → 6). La fiecare loc alege o variantă:
/// - posibilă cu aparatele confirmate (altfel locul e sărit, fără notă);
/// - care nu solicită o zonă cu durere; dacă toate variantele posibile o solicită, exercițiul
///   e scos și zona apare în [WeeklyPlan.avoidedAreas];
/// - care nu e deja în sesiune.
///
/// [variant] alege, la fiecare loc, a câta variantă potrivită („Generează alt plan”).
/// [retired]: exercițiile scoase din planurile noi; implicit cele de acum
/// ([ExerciseCatalog.retired]), iar un plan salvat dă lista din ziua creării lui.
abstract final class PlanGenerator {
  static WeeklyPlan generate(PlanInput input, {int variant = 0, Set<ExerciseId>? retired}) {
    final avoided = <BodyArea>{};
    final skip = retired ?? ExerciseCatalog.retired;
    final warmup = input.profile == EquipmentProfileKind.gym || input.equipment.contains(EquipmentType.exerciseBike)
        ? WarmupKind.bikeAndMobility
        : WarmupKind.mobilityOnly;

    final sessions = [
      for (final scheduled in SplitPlanner.schedule(input.days))
        PlannedSession(
          schedule: scheduled,
          warmup: warmup,
          exercises: applyFocus([
            for (final exercise in _pick(
              SessionTemplates.forSession(scheduled.kind, scheduled.variant),
              count: input.sessionLength.exerciseCount,
              equipment: input.equipment,
              injuries: input.injuries,
              variant: variant,
              avoided: avoided,
              retired: skip,
            ))
              planExercise(exercise, input),
          ], input.focus),
        ),
    ];

    return WeeklyPlan(
      input: input,
      split: SplitPlanner.splitKind(input.days.length),
      sessions: sessions,
      avoidedAreas: avoided,
      variant: variant,
    );
  }

  /// Exercițiile principale pentru ecranul Forță: presă piept, presă picioare, ramat, împins umeri
  /// sau alternativele lor cu aparatele confirmate. Doar cele cu greutate (la cele fără aparat
  /// nu e nimic de introdus).
  static List<Exercise> keyLifts({required Set<EquipmentType> equipment, Set<BodyArea> injuries = const {}}) => [
    for (final e in _pick(
      SessionTemplates.keyLifts,
      count: SessionTemplates.keyLifts.length,
      equipment: equipment,
      injuries: injuries,
      variant: 0,
      avoided: <BodyArea>{},
      retired: ExerciseCatalog.retired,
    ))
      if (e.load.isWeighted) e,
  ];

  /// Cele mai multe serii pe care le primește un exercițiu din accent.
  static const int maxFocusSets = 4;

  /// Cele mai puține serii la care coboară un exercițiu care cedează o serie.
  static const int minDonorSets = 2;

  /// „Pe ce vrei să insiști”: fiecare exercițiu din zona aleasă primește o serie în plus, luată
  /// de la un exercițiu din cealaltă zonă (de la ultimul spre primul). Totalul seriilor rămâne
  /// același, deci și durata. Exercițiile, ordinea și greutățile nu se schimbă; abdomenul și
  /// mobilitatea nu dau și nu primesc. O sesiune doar cu zona aleasă (ex. „Picioare”) rămâne la fel.
  static List<PlannedExercise> applyFocus(List<PlannedExercise> exercises, TrainingFocus focus) {
    final target = switch (focus) {
      TrainingFocus.balanced => null,
      TrainingFocus.lowerBody => BodyZone.lower,
      TrainingFocus.upperBody => BodyZone.upper,
    };
    if (target == null) return exercises;
    final other = target == BodyZone.lower ? BodyZone.upper : BodyZone.lower;
    final result = [...exercises];
    final receivers = [
      for (final (i, e) in result.indexed)
        if (BodyZone.of(e.exercise) == target && e.prescription.sets < maxFocusSets) i,
    ];
    final donors = [
      for (final (i, e) in result.indexed.toList().reversed)
        if (BodyZone.of(e.exercise) == other && e.prescription.sets > minDonorSets) i,
    ];
    for (var k = 0; k < receivers.length && k < donors.length; k++) {
      result[receivers[k]] = result[receivers[k]].withSets(result[receivers[k]].prescription.sets + 1);
      result[donors[k]] = result[donors[k]].withSets(result[donors[k]].prescription.sets - 1);
    }
    return result;
  }

  static List<Exercise> _pick(
    List<Slot> slots, {
    required int count,
    required Set<EquipmentType> equipment,
    required Set<BodyArea> injuries,
    required int variant,
    required Set<BodyArea> avoided,
    required Set<ExerciseId> retired,
  }) {
    final picked = <Exercise>[];
    final used = <ExerciseId>{};
    for (final slot in slots) {
      if (picked.length == count) break;
      final possible = [
        for (final id in slot)
          if (!used.contains(id) && !retired.contains(id)) ExerciseCatalog.byId(id),
      ].where((e) => e.isAvailableWith(equipment)).toList();
      if (possible.isEmpty) continue;

      final safe = possible.where((e) => !e.stressesAny(injuries)).toList();
      if (safe.isEmpty) {
        for (final e in possible) {
          avoided.addAll(e.stresses.intersection(injuries));
        }
        continue;
      }

      final choice = safe[variant % safe.length];
      picked.add(choice);
      used.add(choice.id);
    }
    return picked;
  }

  /// Doza și greutatea de start ale unui exercițiu pentru [input] (folosit și la înlocuiri).
  static PlannedExercise planExercise(Exercise exercise, PlanInput input) {
    final prescription = exercise.prescription.forGoal(input.goal);
    final step = exercise.load.stepKg;
    if (step == null) {
      return PlannedExercise(exercise: exercise, prescription: prescription, load: const BodyweightLoad());
    }
    final entry = input.strength[exercise.id];
    if (entry == null || entry.unknown) {
      return PlannedExercise(
        exercise: exercise,
        prescription: prescription,
        load: WeightLoad(DefaultLoad.of(exercise, input.sex), exercise.load),
        testSetFirst: entry?.unknown ?? false,
      );
    }
    return PlannedExercise(
      exercise: exercise,
      prescription: prescription,
      load: WeightLoad(StartWeight.start(weightKg: entry.weightKg, reps: entry.reps, stepKg: step), exercise.load),
    );
  }
}
