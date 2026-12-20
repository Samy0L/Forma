import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/saved_plan.dart';
import 'package:forma/features/plan/domain/start_weight.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/plan/domain/weekly_plan.dart';

/// Zilele din Zile.dc.html: Luni, Miercuri, Vineri.
const Set<Weekday> designDays = {Weekday.monday, Weekday.wednesday, Weekday.friday};

/// Aparatele confirmate din Echipament.dc.html (bara cu discuri e nesigură, deci lipsește).
const Set<EquipmentType> designGym = {
  EquipmentType.chestPressMachine,
  EquipmentType.cableStation,
  EquipmentType.adjustableBench,
  EquipmentType.dumbbells,
  EquipmentType.legPressMachine,
};

/// Valorile din Forta.dc.html; la împins umeri e bifat „Nu știu încă”.
const Map<ExerciseId, StrengthEntry> designStrength = {
  ExerciseId.machineChestPress: StrengthEntry(weightKg: 17.5, reps: 15),
  ExerciseId.legPress: StrengthEntry(weightKg: 55, reps: 14),
  ExerciseId.seatedCableRow: StrengthEntry(weightKg: 22.5, reps: 14),
  ExerciseId.dumbbellShoulderPress: StrengthEntry(weightKg: 6, reps: 10, unknown: true),
};

/// Scenariul din design: Forță, Puțin, 45 min, Lu/Mi/Vi, sala din design.
PlanInput designInput({
  Goal goal = Goal.strength,
  ExperienceLevel level = ExperienceLevel.some,
  SessionLength sessionLength = SessionLength.min45,
  Set<Weekday> days = designDays,
  EquipmentProfileKind profile = EquipmentProfileKind.gym,
  Set<EquipmentType> equipment = designGym,
  Map<ExerciseId, StrengthEntry> strength = designStrength,
  Set<BodyArea> injuries = const {},
  // Greutățile și manechinul din design sunt cele pentru „Bărbat”.
  Sex sex = Sex.male,
  TrainingFocus focus = TrainingFocus.balanced,
}) => PlanInput(
  goal: goal,
  level: level,
  sessionLength: sessionLength,
  days: days,
  profile: profile,
  equipment: equipment,
  strength: strength,
  injuries: injuries,
  sex: sex,
  focus: focus,
);

/// Planul din design, salvat luni, 14 decembrie 2026 (Azi.dc.html e vineri, 18 decembrie).
SavedPlan designSavedPlan({PlanInput? input, DateTime? startedOn, int variant = 0}) => SavedPlan(
  input: input ?? designInput(),
  variant: variant,
  startedOn: startedOn ?? DateTime(2026, 12, 14),
);
