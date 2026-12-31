import '../../../core/domain/muscle.dart';
import '../../onboarding/domain/equipment.dart';
import '../../onboarding/domain/onboarding_answers.dart';
import 'start_weight.dart';

/// Identificatorii exercițiilor din catalog. Numele afișate vin din ARB, după id.
enum ExerciseId {
  // Împins orizontal
  machineChestPress,
  dumbbellBenchPress,
  inclineDumbbellPress,
  cableChestPress,
  dumbbellFloorPress,
  pushUp,
  cableFly,
  barbellBenchPress,
  // Împins vertical, umeri
  machineShoulderPress,
  dumbbellShoulderPress,
  dumbbellLateralRaise,
  barbellOverheadPress,
  // Tras
  seatedCableRow,
  machineRow,
  oneArmDumbbellRow,
  barbellRow,
  proneYRaise,
  cableFacePull,
  machineLatPulldown,
  cableLatPulldown,
  cableKneelingPulldown,
  bandAssistedPullUp,
  // Picioare
  legPress,
  gobletSquat,
  chairSquat,
  dumbbellLunge,
  bodyweightLunge,
  legExtension,
  legCurl,
  dumbbellRomanianDeadlift,
  barbellRomanianDeadlift,
  gluteBridge,
  calfRaise,
  barbellBackSquat,
  barbellHipThrust,
  backExtension45,
  legExtensionBench,
  legCurlBenchLying,
  cableGluteKickback,
  // Brațe
  cableTricepsPushdown,
  dumbbellKickback,
  dumbbellCurl,
  cableCurl,
  barbellCurl,
  ezBarSkullCrusher,
  // Abdomen
  plank,
  deadBug,
  sidePlank,
  cableKneelingCrunch,
  abWheelRolloutKneeling,
  declineBenchCrunch,
  declineBenchKneeRaise,
  // Mobilitate
  catCow,
  hipFlexorStretch,
  thoracicRotation,
  hamstringStretch,
}

/// Cât durează o serie: repetări sau secunde de menținere.
sealed class Dose {
  const Dose();
}

final class RepsDose extends Dose {
  const RepsDose(this.reps);

  final int reps;

  @override
  bool operator ==(Object other) => other is RepsDose && other.reps == reps;

  @override
  int get hashCode => reps.hashCode;

  @override
  String toString() => '$reps rep.';
}

final class HoldDose extends Dose {
  const HoldDose(this.seconds);

  final int seconds;

  @override
  bool operator ==(Object other) => other is HoldDose && other.seconds == seconds;

  @override
  int get hashCode => seconds.hashCode;

  @override
  String toString() => '$seconds s';
}

/// Serii × repetări (sau secunde). [perSide]: pe fiecare picior/braț/parte.
class Prescription {
  const Prescription(this.sets, this.dose, {this.perSide = false});

  final int sets;
  final Dose dose;
  final bool perSide;

  /// Prescripția de bază e cea pentru „Prind forță” (valorile din Plan.dc.html).
  /// „Slăbesc” și „Mă tonifiez”: +2 repetări. „Sănătate”: cel mult 2 serii.
  Prescription forGoal(Goal goal) => switch (goal) {
    Goal.strength => this,
    Goal.loseFat || Goal.tone => Prescription(sets, switch (dose) {
      RepsDose(:final reps) => RepsDose(reps + 2),
      HoldDose() => dose,
    }, perSide: perSide),
    Goal.health => Prescription(sets > 2 ? 2 : sets, dose, perSide: perSide),
  };

  @override
  bool operator ==(Object other) =>
      other is Prescription && other.sets == sets && other.dose == dose && other.perSide == perSide;

  @override
  int get hashCode => Object.hash(sets, dose, perSide);

  @override
  String toString() => '$sets × $dose${perSide ? ' / parte' : ''}';
}

/// Tempo-ul unei repetări: faza concentrică (sus) și excentrică (jos). Folosit de player.
class Tempo {
  const Tempo({this.up = const Duration(seconds: 1), this.down = const Duration(seconds: 2)});

  final Duration up;
  final Duration down;

  @override
  bool operator ==(Object other) => other is Tempo && other.up == up && other.down == down;

  @override
  int get hashCode => Object.hash(up, down);
}

/// Un exercițiu din catalog.
class Exercise {
  const Exercise({
    required this.id,
    required this.requires,
    required this.gear,
    required this.load,
    required this.prescription,
    required this.primaryMuscles,
    this.secondaryMuscles = const {},
    this.stresses = const {},
    this.defaultLoadKg = 0,
    this.tempo = const Tempo(),
  });

  final ExerciseId id;

  /// Grupuri „oricare dintre”: e nevoie de câte un aparat din fiecare grup. Gol = fără aparat.
  final List<Set<EquipmentType>> requires;

  /// Aparatul afișat sub nume în Plan („Presă piept”, „Gantere”). `null` = „Fără aparat”.
  final EquipmentType? gear;

  final LoadKind load;

  /// Pentru obiectivul „Prind forță”; vezi [Prescription.forGoal].
  final Prescription prescription;

  /// Greutatea pentru începători, folosită când nu știm ce ridică utilizatorul.
  /// Pe mână la gantere; 0 la greutatea corpului. Multiplu de pasul lui [load].
  final double defaultLoadKg;

  final Set<Muscle> primaryMuscles;
  final Set<Muscle> secondaryMuscles;

  /// Zonele pe care le solicită. Generatorul evită exercițiul dacă una e marcată cu durere.
  final Set<BodyArea> stresses;

  final Tempo tempo;

  /// Același exercițiu, cu o corectură de pe server (vezi `ExerciseCatalog.applyCorrections`).
  Exercise corrected({double? defaultLoadKg, Prescription? prescription}) => Exercise(
    id: id,
    requires: requires,
    gear: gear,
    load: load,
    prescription: prescription ?? this.prescription,
    primaryMuscles: primaryMuscles,
    secondaryMuscles: secondaryMuscles,
    stresses: stresses,
    defaultLoadKg: defaultLoadKg ?? this.defaultLoadKg,
    tempo: tempo,
  );

  /// Aparatul din [equipment] care ține locul lui [gear] (ex. ganterele reglabile, scripetele de
  /// perete), ca pe ecran să nu apară unul pe care omul nu îl are. Fără înlocuitor, rămâne [gear].
  EquipmentType? gearWith(Set<EquipmentType> equipment) {
    if (gear == null || equipment.contains(gear)) return gear;
    for (final group in requires) {
      if (!group.contains(gear)) continue;
      for (final type in group) {
        if (equipment.contains(type)) return type;
      }
    }
    return gear;
  }

  bool isAvailableWith(Set<EquipmentType> equipment) => requires.every((group) => group.any(equipment.contains));

  bool stressesAny(Set<BodyArea> areas) => stresses.any(areas.contains);

  /// Întinderile și mobilitatea: nu progresează și nu se amestecă cu exercițiile de forță
  /// la înlocuiri.
  bool get isMobility => _mobility.contains(id);

  static const Set<ExerciseId> _mobility = {
    ExerciseId.catCow,
    ExerciseId.hipFlexorStretch,
    ExerciseId.thoracicRotation,
    ExerciseId.hamstringStretch,
  };

  @override
  String toString() => 'Exercise(${id.name})';
}
