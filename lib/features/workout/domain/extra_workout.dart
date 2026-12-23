import '../../../core/domain/muscle.dart';
import '../../../core/time/clock.dart';
import '../../onboarding/domain/equipment.dart';
import '../../onboarding/domain/onboarding_answers.dart';
import '../../plan/domain/exercise.dart';
import '../../plan/domain/exercise_catalog.dart';
import '../../plan/domain/plan_generator.dart';
import '../../plan/domain/session_templates.dart';
import '../../plan/domain/split_planner.dart';
import '../../plan/domain/weekday.dart';
import '../../plan/domain/weekly_plan.dart';
import 'workout_log.dart';

/// Cât au lucrat grupele musculare în ultimele 72 de ore.
///
/// Fiecare serie de lucru făcută (nu setul de test, nu mobilitatea) adaugă grupelor
/// exercițiului o valoare ponderată după vechime: [recencyWeight]. Grupele mușchilor
/// secundari primesc [secondaryWeight] din ea.
///
/// Pragurile sunt alese de noi și trebuie verificate de un antrenor (TODO.md).
class MuscleFatigue {
  const MuscleFatigue._({
    required this.score,
    required this.score48h,
    required this.primarySets,
    required this.lastWorked,
  });

  /// Vechimea maximă a seriilor care contează.
  static const Duration window = Duration(hours: 72);

  /// Partea din serie care revine grupelor mușchilor secundari.
  static const double secondaryWeight = 0.5;

  /// De la acest scor (pe 72 de ore), grupa e obosită: nu e aleasă azi.
  static const double tiredScore = 6;

  /// De la acest scor pe ultimele 48 de ore, grupa a lucrat intens: niciun exercițiu cu greutăți
  /// care o solicită, nici ca mușchi secundar (ca principal, oricum e obosită și nu e aleasă).
  static const double intenseScore = 6;

  /// Câte serii (ca mușchi principal) trebuie ca o grupă să apară în motiv („Ai lucrat
  /// picioarele ieri…”).
  static const int recentWorkMinSets = 3;

  /// 1 în ultimele 24 de ore, 0,6 între 24 și 48, 0,3 între 48 și 72, apoi 0.
  static double recencyWeight(Duration age) {
    if (age <= const Duration(hours: 24)) return 1;
    if (age <= const Duration(hours: 48)) return 0.6;
    if (age <= window) return 0.3;
    return 0;
  }

  factory MuscleFatigue.of(WorkoutHistory history, DateTime now) {
    final score = {for (final g in MuscleGroup.values) g: 0.0};
    final score48h = {for (final g in MuscleGroup.values) g: 0.0};
    final primarySets = {for (final g in MuscleGroup.values) g: 0};
    final lastWorked = <MuscleGroup, DateTime>{};

    for (final workout in history.workouts) {
      for (final log in workout.allLogs) {
        final exercise = ExerciseCatalog.byId(log.exercise);
        if (exercise.isMobility) continue;
        final primary = {for (final m in exercise.primaryMuscles) MuscleGroup.of(m)};
        final secondary = {for (final m in exercise.secondaryMuscles) MuscleGroup.of(m)}.difference(primary);
        for (final set in log.workSets) {
          final age = set.completedAt.isAfter(now) ? Duration.zero : now.difference(set.completedAt);
          final weight = recencyWeight(age);
          if (weight == 0) continue;
          final recent = age <= const Duration(hours: 48);
          for (final g in primary) {
            score[g] = score[g]! + weight;
            if (recent) score48h[g] = score48h[g]! + weight;
            primarySets[g] = primarySets[g]! + 1;
            final last = lastWorked[g];
            if (last == null || set.completedAt.isAfter(last)) lastWorked[g] = set.completedAt;
          }
          for (final g in secondary) {
            score[g] = score[g]! + weight * secondaryWeight;
            if (recent) score48h[g] = score48h[g]! + weight * secondaryWeight;
          }
        }
      }
    }
    return MuscleFatigue._(score: score, score48h: score48h, primarySets: primarySets, lastWorked: lastWorked);
  }

  /// Scorul ponderat pe 72 de ore.
  final Map<MuscleGroup, double> score;

  /// Scorul ponderat doar din ultimele 48 de ore.
  final Map<MuscleGroup, double> score48h;

  /// Seriile din 72 de ore în care grupa a fost mușchi principal (fără ponderare).
  final Map<MuscleGroup, int> primarySets;

  /// Ultima serie în care grupa a fost mușchi principal (doar din 72 de ore).
  final Map<MuscleGroup, DateTime> lastWorked;

  bool isTired(MuscleGroup group) => score[group]! >= tiredScore;

  bool isIntense(MuscleGroup group) => score48h[group]! >= intenseScore;

  /// Nicio serie în ultimele 72 de ore.
  bool get nothingRecent => score.values.every((s) => s == 0);

  /// Grupele lucrate serios (cel puțin [recentWorkMinSets] serii), de la cea mai recentă.
  List<RecentWork> get recentWork => [
    for (final g in MuscleGroup.values)
      if (primarySets[g]! >= recentWorkMinSets) RecentWork(g, dateOnly(lastWorked[g]!)),
  ]..sort((a, b) => b.on.compareTo(a.on));
}

/// „Ai lucrat picioarele ieri”: grupa și ziua.
class RecentWork {
  const RecentWork(this.group, this.on);

  final MuscleGroup group;
  final DateTime on;

  /// 0 = azi, 1 = ieri, 2 = alaltăieri.
  int daysAgo(DateTime today) => daysBetween(on, today);

  @override
  bool operator ==(Object other) => other is RecentWork && other.group == group && other.on == on;

  @override
  int get hashCode => Object.hash(group, on);

  @override
  String toString() => 'RecentWork(${group.name}, $on)';
}

/// Felul antrenamentului în plus.
enum ExtraWorkoutKind {
  /// Nimic în ultimele 3 zile: corp întreg.
  fullBody,

  /// Grupele cele mai odihnite ([ExtraWorkout.focus]).
  focused,

  /// Toate grupele mari sunt obosite: mobilitate și cardio ușor.
  recovery,
}

/// Avertismentele de dinainte de start.
enum ExtraWorkoutWarning {
  /// Ieri și alaltăieri au fost antrenamente: azi ar fi a 3-a zi la rând.
  thirdDayInRow,

  /// Săptămâna asta sunt deja [ExtraWorkoutPlanner.maxWeeklyWorkouts] antrenamente.
  overWeeklyLimit,
}

/// Cardio ușor la recuperare: pe bicicletă (sala sau bicicleta de acasă) sau mers alert.
class EasyCardio {
  const EasyCardio({required this.minutes, required this.onBike});

  final int minutes;
  final bool onBike;

  @override
  bool operator ==(Object other) => other is EasyCardio && other.minutes == minutes && other.onBike == onBike;

  @override
  int get hashCode => Object.hash(minutes, onBike);
}

/// Antrenamentul în plus propus și motivul lui.
class ExtraWorkout {
  const ExtraWorkout({
    required this.kind,
    required this.focus,
    required this.recent,
    required this.session,
    this.cardio,
    this.warnings = const {},
    this.trainedYesterday = false,
  });

  final ExtraWorkoutKind kind;

  /// Grupele alese azi („azi: spate și umeri”); goală la corp întreg și la recuperare.
  final List<MuscleGroup> focus;

  /// Ce s-a lucrat în ultimele zile („Ai lucrat picioarele ieri și pieptul alaltăieri”).
  final List<RecentWork> recent;

  /// Sesiunea, cu [SessionKind.extra]: intră în istoric ca orice antrenament.
  final PlannedSession session;

  /// Doar la recuperare.
  final EasyCardio? cardio;
  final Set<ExtraWorkoutWarning> warnings;

  /// Ieri a fost un antrenament („E a doua zi la rând de antrenament”).
  final bool trainedYesterday;
}

/// „Antrenament în plus”: o sesiune construită din catalog după cât s-a lucrat recent.
///
/// - [MuscleFatigue]: grupele obosite nu sunt alese; cele lucrate intens în ultimele 48 de ore
///   nu sunt solicitate de exerciții cu greutăți, nici ca mușchi secundari;
/// - nimic în ultimele 72 de ore → corp întreg;
/// - altfel, cele mai odihnite [focusGroups] grupe mari (la egalitate: cea lucrată mai demult,
///   apoi zona din accent, apoi picioare, spate, piept, umeri, brațe), plus un exercițiu de
///   abdomen dacă abdomenul nu e obosit;
/// - toate grupele mari obosite → mobilitate și cardio ușor;
/// - doar exerciții posibile cu echipamentul profilului, fără zonele cu durere; doza și
///   greutatea de start ca în plan (obiectiv, Forță, sex), apoi accentul. Ținta de azi o dă
///   progresia, din istoric, ca la orice antrenament.
///
/// Sesiunea nu schimbă programul: e doar în istoric.
abstract final class ExtraWorkoutPlanner {
  static const int focusGroups = 2;
  static const int maxWeeklyWorkouts = 5;

  /// Grupele mari (fără abdomen), în ordinea preferinței la egalitate.
  static const List<MuscleGroup> majorGroups = [
    MuscleGroup.legs,
    MuscleGroup.back,
    MuscleGroup.chest,
    MuscleGroup.shoulders,
    MuscleGroup.arms,
  ];

  /// Locurile din care se aleg exercițiile pentru fiecare grupă, în ordinea preferinței.
  static const Map<MuscleGroup, List<Slot>> groupSlots = {
    MuscleGroup.legs: [
      SessionTemplates.squat,
      SessionTemplates.hinge,
      SessionTemplates.lunge,
      SessionTemplates.hamstrings,
      SessionTemplates.quads,
      SessionTemplates.glutes,
      SessionTemplates.calves,
    ],
    MuscleGroup.back: [SessionTemplates.horizontalPull, SessionTemplates.verticalPull, SessionTemplates.rearShoulders],
    MuscleGroup.chest: [
      SessionTemplates.horizontalPush,
      SessionTemplates.inclinePush,
      [ExerciseId.cableFly, ExerciseId.pushUp],
    ],
    MuscleGroup.shoulders: [
      SessionTemplates.verticalPush,
      SessionTemplates.sideShoulders,
      SessionTemplates.rearShoulders,
    ],
    MuscleGroup.arms: [SessionTemplates.biceps, SessionTemplates.triceps],
    MuscleGroup.abs: [SessionTemplates.core, SessionTemplates.coreDeadBugFirst],
  };

  static const List<ExerciseId> recoveryExercises = [
    ExerciseId.catCow,
    ExerciseId.thoracicRotation,
    ExerciseId.hipFlexorStretch,
    ExerciseId.hamstringStretch,
  ];

  /// [plan] dă profilul (echipament, dureri, obiectiv, Forță, sex, accent); [length] e durata
  /// aleasă pentru antrenamentul în plus.
  ///
  /// [variant] („Altă variantă”): aceleași grupe și locuri, dar alte exerciții acolo unde locul
  /// are alternative (prin rotație; după toate alternativele revine la prima variantă).
  static ExtraWorkout plan({
    required WeeklyPlan plan,
    required WorkoutHistory history,
    required DateTime now,
    required SessionLength length,
    int variant = 0,
  }) {
    final input = plan.input;
    final fatigue = MuscleFatigue.of(history, now);
    final count = length.exerciseCount;
    final intense = {
      for (final g in MuscleGroup.values)
        if (fatigue.isIntense(g)) g,
    };
    final warnings = _warnings(history, now);
    final recent = fatigue.recentWork;
    final today = dateOnly(now);
    final trainedYesterday = history.doneDays.contains(DateTime(today.year, today.month, today.day - 1));

    ExtraWorkout build(ExtraWorkoutKind kind, List<Exercise> exercises, {List<MuscleGroup> focus = const []}) =>
        ExtraWorkout(
          kind: kind,
          focus: focus,
          recent: recent,
          session: _session(
            input,
            now,
            PlanGenerator.applyFocus([for (final e in exercises) PlanGenerator.planExercise(e, input)], input.focus),
          ),
          warnings: warnings,
          trainedYesterday: trainedYesterday,
        );

    if (fatigue.nothingRecent) {
      final exercises = _pick(
        [for (final slot in SessionTemplates.fullBodyA) (slot: slot, group: null)],
        count: count,
        input: input,
        intense: intense,
        variant: variant,
      );
      if (exercises.isNotEmpty) return build(ExtraWorkoutKind.fullBody, exercises);
    }

    final rested = [
      for (final g in majorGroups)
        if (!fatigue.isTired(g)) g,
    ]..sort((a, b) => _compareRest(a, b, fatigue, input.focus));
    if (rested.isNotEmpty) {
      final focus = rested.take(focusGroups).toList();
      final allowed = {...focus, MuscleGroup.abs};
      final slots = <({Slot slot, MuscleGroup? group})>[..._interleave(focus)];
      if (!focus.contains(MuscleGroup.abs) && !fatigue.isTired(MuscleGroup.abs)) {
        // Abdomenul la final, dar înainte să se umple sesiunea cu grupele alese.
        slots.insert((count - 1).clamp(0, slots.length), (slot: SessionTemplates.core, group: MuscleGroup.abs));
      }
      var exercises = _pick(slots, count: count, input: input, intense: intense, allowed: allowed, variant: variant);
      if (exercises.length < count) {
        // Prea puține variante (aparate, dureri): completăm cu celelalte grupe odihnite.
        final others = rested.skip(focusGroups).toList();
        exercises = _pick(
          [...slots, ..._interleave(others)],
          count: count,
          input: input,
          intense: intense,
          allowed: {...allowed, ...others},
          variant: variant,
        );
      }
      if (exercises.isNotEmpty) return build(ExtraWorkoutKind.focused, exercises, focus: focus);
    }

    final mobility = [
      for (final id in recoveryExercises)
        if (_fits(ExerciseCatalog.byId(id), input)) ExerciseCatalog.byId(id),
    ].take(count).toList();
    final onBike = input.profile == EquipmentProfileKind.gym || input.equipment.contains(EquipmentType.exerciseBike);
    return ExtraWorkout(
      kind: ExtraWorkoutKind.recovery,
      focus: const [],
      recent: recent,
      session: _session(input, now, [for (final e in mobility) PlanGenerator.planExercise(e, input)]),
      cardio: EasyCardio(minutes: _cardioMinutes(length), onBike: onBike),
      warnings: warnings,
      trainedYesterday: trainedYesterday,
    );
  }

  /// 10 minute la 30, 15 la 45, 20 la 60.
  static int _cardioMinutes(SessionLength length) => switch (length) {
    SessionLength.min30 => 10,
    SessionLength.min45 => 15,
    SessionLength.min60 => 20,
  };

  static Set<ExtraWorkoutWarning> _warnings(WorkoutHistory history, DateTime now) {
    final today = dateOnly(now);
    final days = history.doneDays;
    DateTime ago(int n) => DateTime(today.year, today.month, today.day - n);
    final monday = ago(today.weekday - DateTime.monday);
    final thisWeek = history.counted.where((w) => !dateOnly(w.startedAt).isBefore(monday)).length;
    return {
      if (days.contains(ago(1)) && days.contains(ago(2))) ExtraWorkoutWarning.thirdDayInRow,
      if (thisWeek >= maxWeeklyWorkouts) ExtraWorkoutWarning.overWeeklyLimit,
    };
  }

  /// Mai odihnită = scor mai mic; apoi lucrată mai demult (sau deloc); apoi accentul; apoi
  /// ordinea din [majorGroups].
  static int _compareRest(MuscleGroup a, MuscleGroup b, MuscleFatigue fatigue, TrainingFocus focus) {
    final byScore = fatigue.score[a]!.compareTo(fatigue.score[b]!);
    if (byScore != 0) return byScore;
    final la = fatigue.lastWorked[a];
    final lb = fatigue.lastWorked[b];
    if (la != lb) {
      if (la == null) return -1;
      if (lb == null) return 1;
      return la.compareTo(lb);
    }
    final fa = _inFocus(a, focus) ? 0 : 1;
    final fb = _inFocus(b, focus) ? 0 : 1;
    if (fa != fb) return fa.compareTo(fb);
    return majorGroups.indexOf(a).compareTo(majorGroups.indexOf(b));
  }

  static bool _inFocus(MuscleGroup group, TrainingFocus focus) => switch (focus) {
    TrainingFocus.balanced => false,
    TrainingFocus.lowerBody => group == MuscleGroup.legs,
    TrainingFocus.upperBody => group != MuscleGroup.legs && group != MuscleGroup.abs,
  };

  /// Locurile grupelor, pe rând: primul loc al fiecărei grupe, apoi al doilea…
  static List<({Slot slot, MuscleGroup? group})> _interleave(List<MuscleGroup> groups) {
    final result = <({Slot slot, MuscleGroup? group})>[];
    final longest = groups.fold(0, (n, g) => groupSlots[g]!.length > n ? groupSlots[g]!.length : n);
    for (var i = 0; i < longest; i++) {
      for (final g in groups) {
        final slots = groupSlots[g]!;
        if (i < slots.length) result.add((slot: slots[i], group: g));
      }
    }
    return result;
  }

  static bool _fits(Exercise e, PlanInput input) =>
      !ExerciseCatalog.retired.contains(e.id) && e.isAvailableWith(input.equipment) && !e.stressesAny(input.injuries);

  /// Prima variantă potrivită din fiecare loc, până la [count] exerciții:
  /// - posibilă cu echipamentul și fără zonele cu durere;
  /// - fără greutăți dacă solicită (ca mușchi principal sau secundar) o grupă lucrată intens;
  /// - cu [allowed]: toți mușchii principali în grupele permise, iar unul în grupa locului;
  /// - nu de două ori;
  /// - cu [variant], alternativele locurilor alese, prin rotație.
  static List<Exercise> _pick(
    List<({Slot slot, MuscleGroup? group})> slots, {
    required int count,
    required PlanInput input,
    required Set<MuscleGroup> intense,
    Set<MuscleGroup>? allowed,
    int variant = 0,
  }) {
    bool suits(Exercise e, MuscleGroup? group) {
      if (!_fits(e, input) || e.isMobility) return false;
      final groups = {for (final m in e.primaryMuscles) MuscleGroup.of(m)};
      final involved = {...groups, for (final m in e.secondaryMuscles) MuscleGroup.of(m)};
      if (e.load.isWeighted && involved.any(intense.contains)) return false;
      return allowed == null || (allowed.containsAll(groups) && (group == null || groups.contains(group)));
    }

    final candidates = [
      for (final (:slot, :group) in slots)
        [
          for (final id in slot)
            if (suits(ExerciseCatalog.byId(id), group)) ExerciseCatalog.byId(id),
        ],
    ];
    final picked = <Exercise>[];
    final pickedSlot = <int>[];
    for (var i = 0; i < slots.length && picked.length < count; i++) {
      final free = candidates[i].where((e) => !picked.contains(e));
      if (free.isEmpty) continue;
      picked.add(free.first);
      pickedSlot.add(i);
    }
    if (variant == 0) return picked;
    // „Altă variantă”: fiecare exercițiu trece, prin rotație, prin alternativele locului lui
    // (și înapoi la el); aceleași locuri, deci același număr de exerciții și aceleași grupe.
    final used = {...picked};
    for (var k = 0; k < picked.length; k++) {
      final alternatives = candidates[pickedSlot[k]].where((e) => !used.contains(e)).toList();
      final choice = (variant.abs() - 1) % (alternatives.length + 1);
      if (choice == alternatives.length) continue;
      used.add(alternatives[choice]);
      picked[k] = alternatives[choice];
    }
    return picked;
  }

  static PlannedSession _session(PlanInput input, DateTime now, List<PlannedExercise> exercises) => PlannedSession(
    schedule: ScheduledSession(Weekday.of(now), SessionKind.extra),
    warmup: input.profile == EquipmentProfileKind.gym || input.equipment.contains(EquipmentType.exerciseBike)
        ? WarmupKind.bikeAndMobility
        : WarmupKind.mobilityOnly,
    exercises: exercises,
  );
}
