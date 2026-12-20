import '../../onboarding/domain/equipment.dart';
import '../../onboarding/domain/onboarding_answers.dart';
import 'exercise.dart';
import 'session_key.dart';
import 'split_planner.dart';
import 'start_weight.dart';
import 'weekday.dart';

/// Tot ce folosește generatorul: răspunsurile din onboarding.
class PlanInput {
  const PlanInput({
    required this.goal,
    required this.level,
    required this.sessionLength,
    required this.days,
    required this.profile,
    required this.equipment,
    this.strength = const {},
    this.injuries = const {},
    this.sex = Sex.unspecified,
    this.focus = TrainingFocus.balanced,
  });

  final Goal goal;
  final ExperienceLevel level;
  final SessionLength sessionLength;
  final Set<Weekday> days;
  final EquipmentProfileKind profile;

  /// Doar aparatele confirmate. Cele nesigure nu intră până nu sunt confirmate.
  final Set<EquipmentType> equipment;

  /// Ce ridică utilizatorul acum, pe exercițiile principale (ecranul Forță).
  final Map<ExerciseId, StrengthEntry> strength;

  /// Zonele cu accidentări sau dureri.
  final Set<BodyArea> injuries;

  /// Doar greutățile implicite și silueta ([DefaultLoad]).
  final Sex sex;

  /// „Pe ce vrei să insiști” ([PlanGenerator.applyFocus]).
  final TrainingFocus focus;
}

/// Greutatea din dreapta unui rând de plan.
sealed class PlannedLoad {
  const PlannedLoad();
}

/// Kilograme. La [LoadKind.dumbbellPair], [kg] e pe mână („2 × 6 kg”).
final class WeightLoad extends PlannedLoad {
  const WeightLoad(this.kg, this.kind);

  final double kg;
  final LoadKind kind;

  bool get perHand => kind == LoadKind.dumbbellPair;

  @override
  bool operator ==(Object other) => other is WeightLoad && other.kg == kg && other.kind == kind;

  @override
  int get hashCode => Object.hash(kg, kind);

  @override
  String toString() => perHand ? '2 × $kg kg' : '$kg kg';
}

/// „greutatea corpului”.
final class BodyweightLoad extends PlannedLoad {
  const BodyweightLoad();

  @override
  bool operator ==(Object other) => other is BodyweightLoad;

  @override
  int get hashCode => 0;

  @override
  String toString() => 'greutatea corpului';
}

/// Un exercițiu din sesiune, cu doza și greutatea de start.
class PlannedExercise {
  const PlannedExercise({
    required this.exercise,
    required this.prescription,
    required this.load,
    this.testSetFirst = false,
  });

  final Exercise exercise;

  /// Deja ajustată după obiectiv.
  final Prescription prescription;
  final PlannedLoad load;

  /// „Nu știu încă” → primul antrenament începe cu un set de test; [load] e greutatea implicită.
  final bool testSetFirst;

  /// Aceeași doză cu alt număr de serii (accentul planului).
  PlannedExercise withSets(int sets) => PlannedExercise(
    exercise: exercise,
    prescription: Prescription(sets, prescription.dose, perSide: prescription.perSide),
    load: load,
    testSetFirst: testSetFirst,
  );

  @override
  String toString() => '${exercise.id.name} $prescription @ $load${testSetFirst ? ' (test)' : ''}';
}

/// Încălzirea: cu bicicletă în sală (sau dacă ai bicicletă acasă), altfel doar mobilitate.
enum WarmupKind { bikeAndMobility, mobilityOnly }

/// O zi din plan: încălzire, exerciții, revenire.
class PlannedSession {
  const PlannedSession({required this.schedule, required this.warmup, required this.exercises});

  static const int warmupMinutes = 6;
  static const int cooldownMinutes = 4;

  final ScheduledSession schedule;
  final WarmupKind warmup;
  final List<PlannedExercise> exercises;

  Weekday get day => schedule.day;
  SessionKind get kind => schedule.kind;
  SessionVariant? get variant => schedule.variant;
  SessionKey get key => SessionKey.of(schedule);

  PlannedSession withExercises(List<PlannedExercise> exercises) =>
      PlannedSession(schedule: schedule, warmup: warmup, exercises: exercises);
}

/// Planul săptămânal generat (Plan.dc.html).
class WeeklyPlan {
  const WeeklyPlan({
    required this.input,
    required this.split,
    required this.sessions,
    required this.avoidedAreas,
    required this.variant,
  });

  /// „Săptămâna 1 din 8”.
  static const int totalWeeks = 8;

  final PlanInput input;

  /// `null` dacă nu e aleasă nicio zi.
  final SplitKind? split;
  final List<PlannedSession> sessions;

  /// Zonele pentru care am scos exerciții fără alternativă. Dacă nu e gol, Plan afișează nota
  /// „Am evitat exercițiile pentru …”.
  final Set<BodyArea> avoidedAreas;

  /// Crește la „Generează alt plan”.
  final int variant;

  /// „6 aparate din sala ta”.
  int get equipmentCount => input.equipment.length;

  WeeklyPlan withSessions(List<PlannedSession> sessions) =>
      WeeklyPlan(input: input, split: split, sessions: sessions, avoidedAreas: avoidedAreas, variant: variant);
}
