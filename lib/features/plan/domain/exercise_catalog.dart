import '../../../core/domain/muscle.dart';
import '../../onboarding/domain/equipment.dart';
import '../../onboarding/domain/onboarding_answers.dart';
import 'exercise.dart';
import 'start_weight.dart';

/// Catalogul de exerciții, doar variante potrivite pentru începători.
///
/// Exercițiile adăugate la pasul 14E (cele din prompturile pentru clipuri) au prescripțiile și
/// greutățile de start propuse de noi, de verificat de un antrenor (TODO).
///
/// Prescripțiile sunt cele pentru „Prind forță”; cele care apar în Plan.dc.html au exact valorile
/// de acolo (3 × 10, ramat 3 × 12, fandări 2 × 8 pe picior, plank 3 × 30 s). Greutățile implicite
/// pentru exercițiile din Forta.dc.html sunt cele din design.
///
/// [bundled] e catalogul din cod (versiunea 0), mereu rezerva. Serverul poate corecta greutatea de
/// start și schema de serii și poate scoate un exercițiu din planurile noi; corecturile, deja
/// validate, se aplică o singură dată, la pornire ([applyCorrections]), ca planul să nu se schimbe
/// în timpul folosirii.
abstract final class ExerciseCatalog {
  static const _db = EquipmentGroups.dumbbells;
  static const _cable = EquipmentGroups.cable;

  /// Împinsul și fluturările la scripete cer mânere din ambele părți: scripetele de perete are o
  /// singură coloană, deci nu ajunge.
  static const _twoSidedCable = {EquipmentType.cableStation};

  static const List<Exercise> bundled = [
    // ── Împins orizontal ────────────────────────────────────────────────
    Exercise(
      id: ExerciseId.machineChestPress,
      requires: [
        {EquipmentType.chestPressMachine},
      ],
      gear: EquipmentType.chestPressMachine,
      load: LoadKind.machine,
      prescription: Prescription(3, RepsDose(10)),
      defaultLoadKg: 17.5,
      primaryMuscles: {Muscle.chest},
      secondaryMuscles: {Muscle.shoulders, Muscle.triceps},
      stresses: {BodyArea.shoulder},
    ),
    Exercise(
      id: ExerciseId.dumbbellBenchPress,
      requires: [_db, EquipmentGroups.anyBench],
      gear: EquipmentType.dumbbells,
      load: LoadKind.dumbbellPair,
      prescription: Prescription(3, RepsDose(10)),
      defaultLoadKg: 6,
      primaryMuscles: {Muscle.chest},
      secondaryMuscles: {Muscle.shoulders, Muscle.triceps},
      stresses: {BodyArea.shoulder},
    ),
    Exercise(
      id: ExerciseId.inclineDumbbellPress,
      requires: [_db, EquipmentGroups.inclineBench],
      gear: EquipmentType.dumbbells,
      load: LoadKind.dumbbellPair,
      prescription: Prescription(3, RepsDose(10)),
      defaultLoadKg: 6,
      primaryMuscles: {Muscle.chest},
      secondaryMuscles: {Muscle.shoulders, Muscle.triceps},
      stresses: {BodyArea.shoulder},
    ),
    Exercise(
      id: ExerciseId.cableChestPress,
      requires: [_twoSidedCable],
      gear: EquipmentType.cableStation,
      load: LoadKind.cable,
      prescription: Prescription(3, RepsDose(10)),
      defaultLoadKg: 10,
      primaryMuscles: {Muscle.chest},
      secondaryMuscles: {Muscle.shoulders, Muscle.triceps},
      stresses: {BodyArea.shoulder},
    ),
    Exercise(
      // Amplitudinea e oprită de podea: mai blând cu umerii decât pe bancă.
      id: ExerciseId.dumbbellFloorPress,
      requires: [_db],
      gear: EquipmentType.dumbbells,
      load: LoadKind.dumbbellPair,
      prescription: Prescription(3, RepsDose(10)),
      defaultLoadKg: 6,
      primaryMuscles: {Muscle.chest},
      secondaryMuscles: {Muscle.triceps},
      stresses: {BodyArea.wrist},
    ),
    Exercise(
      id: ExerciseId.pushUp,
      requires: [],
      gear: null,
      load: LoadKind.bodyweight,
      prescription: Prescription(3, RepsDose(8)),
      primaryMuscles: {Muscle.chest},
      secondaryMuscles: {Muscle.triceps, Muscle.shoulders, Muscle.abs},
      stresses: {BodyArea.shoulder, BodyArea.wrist},
    ),
    Exercise(
      id: ExerciseId.cableFly,
      requires: [_twoSidedCable],
      gear: EquipmentType.cableStation,
      load: LoadKind.cable,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 5,
      primaryMuscles: {Muscle.chest},
      secondaryMuscles: {Muscle.shoulders},
      stresses: {BodyArea.shoulder},
    ),

    Exercise(
      id: ExerciseId.barbellBenchPress,
      // Pe bancă, în rack, cu brațele de siguranță puțin sub piept, sau pe banca cu suport (fără brațe:
      // ghidul recomandă pe cineva alături la greutăți mari).
      requires: [EquipmentGroups.straightBar, EquipmentGroups.pressBench, EquipmentGroups.pressSupport],
      gear: EquipmentType.barbell,
      load: LoadKind.barbell,
      prescription: Prescription(3, RepsDose(8)),
      defaultLoadKg: 20,
      primaryMuscles: {Muscle.chest},
      secondaryMuscles: {Muscle.shoulders, Muscle.triceps},
      stresses: {BodyArea.shoulder, BodyArea.wrist},
    ),

    // ── Împins vertical, umeri ──────────────────────────────────────────
    Exercise(
      id: ExerciseId.machineShoulderPress,
      requires: [
        {EquipmentType.shoulderPressMachine},
      ],
      gear: EquipmentType.shoulderPressMachine,
      load: LoadKind.machine,
      prescription: Prescription(3, RepsDose(10)),
      defaultLoadKg: 15,
      primaryMuscles: {Muscle.shoulders},
      secondaryMuscles: {Muscle.triceps},
      stresses: {BodyArea.shoulder},
    ),
    Exercise(
      id: ExerciseId.dumbbellShoulderPress,
      requires: [_db],
      gear: EquipmentType.dumbbells,
      load: LoadKind.dumbbellPair,
      prescription: Prescription(3, RepsDose(10)),
      defaultLoadKg: 6,
      primaryMuscles: {Muscle.shoulders},
      secondaryMuscles: {Muscle.triceps, Muscle.upperBack},
      stresses: {BodyArea.shoulder},
    ),
    Exercise(
      id: ExerciseId.dumbbellLateralRaise,
      requires: [_db],
      gear: EquipmentType.dumbbells,
      load: LoadKind.dumbbellPair,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 2,
      primaryMuscles: {Muscle.shoulders},
      secondaryMuscles: {Muscle.upperBack},
      stresses: {BodyArea.shoulder},
    ),

    Exercise(
      id: ExerciseId.barbellOverheadPress,
      requires: [EquipmentGroups.straightBar],
      gear: EquipmentType.barbell,
      load: LoadKind.barbell,
      prescription: Prescription(3, RepsDose(8)),
      defaultLoadKg: 20,
      primaryMuscles: {Muscle.shoulders},
      secondaryMuscles: {Muscle.triceps, Muscle.chest, Muscle.abs},
      stresses: {BodyArea.shoulder, BodyArea.lowerBack},
    ),

    // ── Tras ────────────────────────────────────────────────────────────
    Exercise(
      id: ExerciseId.seatedCableRow,
      requires: [_cable],
      gear: EquipmentType.cableStation,
      load: LoadKind.cable,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 22.5,
      primaryMuscles: {Muscle.upperBack},
      secondaryMuscles: {Muscle.biceps, Muscle.shoulders},
    ),
    Exercise(
      id: ExerciseId.machineRow,
      requires: [
        {EquipmentType.seatedRowMachine},
      ],
      gear: EquipmentType.seatedRowMachine,
      load: LoadKind.machine,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 22.5,
      primaryMuscles: {Muscle.upperBack},
      secondaryMuscles: {Muscle.biceps, Muscle.shoulders},
    ),
    Exercise(
      // Cu o mână sprijinită pe bancă sau pe genunchi: spatele jos stă neutru.
      id: ExerciseId.oneArmDumbbellRow,
      requires: [_db],
      gear: EquipmentType.dumbbells,
      load: LoadKind.dumbbellSingle,
      prescription: Prescription(3, RepsDose(10), perSide: true),
      defaultLoadKg: 10,
      primaryMuscles: {Muscle.upperBack},
      secondaryMuscles: {Muscle.biceps, Muscle.shoulders},
    ),
    Exercise(
      id: ExerciseId.barbellRow,
      requires: [EquipmentGroups.anyBar],
      gear: EquipmentType.barbell,
      load: LoadKind.barbell,
      prescription: Prescription(3, RepsDose(10)),
      defaultLoadKg: 20,
      primaryMuscles: {Muscle.upperBack},
      secondaryMuscles: {Muscle.biceps, Muscle.lowerBack, Muscle.hamstrings},
      stresses: {BodyArea.lowerBack},
    ),
    Exercise(
      id: ExerciseId.proneYRaise,
      requires: [],
      gear: null,
      load: LoadKind.bodyweight,
      prescription: Prescription(2, RepsDose(10)),
      primaryMuscles: {Muscle.upperBack},
      secondaryMuscles: {Muscle.shoulders, Muscle.lowerBack},
      stresses: {BodyArea.shoulder},
    ),
    Exercise(
      id: ExerciseId.cableFacePull,
      requires: [_cable],
      gear: EquipmentType.cableStation,
      load: LoadKind.cable,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 10,
      primaryMuscles: {Muscle.shoulders, Muscle.upperBack},
      secondaryMuscles: {Muscle.biceps},
    ),
    Exercise(
      id: ExerciseId.machineLatPulldown,
      requires: [
        {EquipmentType.latPulldownMachine},
      ],
      gear: EquipmentType.latPulldownMachine,
      load: LoadKind.machine,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 25,
      primaryMuscles: {Muscle.upperBack},
      secondaryMuscles: {Muscle.biceps, Muscle.shoulders},
      stresses: {BodyArea.shoulder},
    ),
    Exercise(
      id: ExerciseId.cableLatPulldown,
      requires: [_cable],
      gear: EquipmentType.cableStation,
      load: LoadKind.cable,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 15,
      primaryMuscles: {Muscle.upperBack},
      secondaryMuscles: {Muscle.biceps, Muscle.shoulders},
      stresses: {BodyArea.shoulder},
    ),

    Exercise(
      id: ExerciseId.cableKneelingPulldown,
      requires: [_cable],
      gear: EquipmentType.cableStation,
      load: LoadKind.cable,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 15,
      primaryMuscles: {Muscle.upperBack},
      secondaryMuscles: {Muscle.biceps, Muscle.shoulders},
      stresses: {BodyArea.shoulder},
    ),
    Exercise(
      id: ExerciseId.bandAssistedPullUp,
      requires: [EquipmentGroups.rack, EquipmentGroups.bands],
      gear: EquipmentType.powerRack,
      load: LoadKind.bodyweight,
      prescription: Prescription(3, RepsDose(6)),
      primaryMuscles: {Muscle.upperBack},
      secondaryMuscles: {Muscle.biceps, Muscle.forearms, Muscle.abs},
      stresses: {BodyArea.shoulder, BodyArea.elbow},
    ),

    // ── Picioare ────────────────────────────────────────────────────────
    Exercise(
      id: ExerciseId.legPress,
      requires: [
        {EquipmentType.legPressMachine},
      ],
      gear: EquipmentType.legPressMachine,
      load: LoadKind.legPress,
      prescription: Prescription(3, RepsDose(10)),
      defaultLoadKg: 55,
      primaryMuscles: {Muscle.quads, Muscle.glutes},
      secondaryMuscles: {Muscle.hamstrings, Muscle.calves},
      stresses: {BodyArea.knee},
    ),
    Exercise(
      id: ExerciseId.gobletSquat,
      requires: [_db],
      gear: EquipmentType.dumbbells,
      load: LoadKind.dumbbellSingle,
      prescription: Prescription(3, RepsDose(10)),
      defaultLoadKg: 10,
      primaryMuscles: {Muscle.quads, Muscle.glutes},
      secondaryMuscles: {Muscle.abs, Muscle.hamstrings},
      stresses: {BodyArea.knee},
    ),
    Exercise(
      // Genuflexiune până atingi scaunul sau banca: adâncime controlată.
      id: ExerciseId.chairSquat,
      requires: [],
      gear: null,
      load: LoadKind.bodyweight,
      prescription: Prescription(3, RepsDose(10)),
      primaryMuscles: {Muscle.quads, Muscle.glutes},
      secondaryMuscles: {Muscle.abs},
      stresses: {BodyArea.knee},
    ),
    Exercise(
      id: ExerciseId.dumbbellLunge,
      requires: [_db],
      gear: EquipmentType.dumbbells,
      load: LoadKind.dumbbellPair,
      prescription: Prescription(2, RepsDose(8), perSide: true),
      defaultLoadKg: 6,
      primaryMuscles: {Muscle.quads, Muscle.glutes},
      secondaryMuscles: {Muscle.hamstrings, Muscle.calves},
      stresses: {BodyArea.knee, BodyArea.hip},
    ),
    Exercise(
      id: ExerciseId.bodyweightLunge,
      requires: [],
      gear: null,
      load: LoadKind.bodyweight,
      prescription: Prescription(2, RepsDose(8), perSide: true),
      primaryMuscles: {Muscle.quads, Muscle.glutes},
      secondaryMuscles: {Muscle.hamstrings, Muscle.calves},
      stresses: {BodyArea.knee, BodyArea.hip},
    ),
    Exercise(
      id: ExerciseId.legExtension,
      requires: [
        {EquipmentType.legExtensionMachine},
      ],
      gear: EquipmentType.legExtensionMachine,
      load: LoadKind.machine,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 20,
      primaryMuscles: {Muscle.quads},
      stresses: {BodyArea.knee},
    ),
    Exercise(
      id: ExerciseId.legCurl,
      requires: [
        {EquipmentType.legCurlMachine},
      ],
      gear: EquipmentType.legCurlMachine,
      load: LoadKind.machine,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 20,
      primaryMuscles: {Muscle.hamstrings},
      secondaryMuscles: {Muscle.calves},
      stresses: {BodyArea.knee},
    ),
    Exercise(
      id: ExerciseId.dumbbellRomanianDeadlift,
      requires: [_db],
      gear: EquipmentType.dumbbells,
      load: LoadKind.dumbbellPair,
      prescription: Prescription(3, RepsDose(10)),
      defaultLoadKg: 8,
      primaryMuscles: {Muscle.hamstrings, Muscle.glutes},
      secondaryMuscles: {Muscle.lowerBack, Muscle.forearms},
      stresses: {BodyArea.lowerBack, BodyArea.hip},
    ),
    Exercise(
      id: ExerciseId.barbellRomanianDeadlift,
      requires: [EquipmentGroups.straightBar],
      gear: EquipmentType.barbell,
      load: LoadKind.barbell,
      prescription: Prescription(3, RepsDose(10)),
      defaultLoadKg: 20,
      primaryMuscles: {Muscle.hamstrings, Muscle.glutes},
      secondaryMuscles: {Muscle.lowerBack, Muscle.forearms},
      stresses: {BodyArea.lowerBack, BodyArea.hip},
    ),
    Exercise(
      id: ExerciseId.gluteBridge,
      requires: [],
      gear: null,
      load: LoadKind.bodyweight,
      prescription: Prescription(3, RepsDose(12)),
      primaryMuscles: {Muscle.glutes},
      secondaryMuscles: {Muscle.hamstrings, Muscle.abs},
    ),
    Exercise(
      id: ExerciseId.calfRaise,
      requires: [],
      gear: null,
      load: LoadKind.bodyweight,
      prescription: Prescription(3, RepsDose(15)),
      primaryMuscles: {Muscle.calves},
      stresses: {BodyArea.ankle},
    ),

    Exercise(
      id: ExerciseId.barbellBackSquat,
      // În rack, cu brațele de siguranță puțin sub adâncimea genuflexiunii.
      requires: [EquipmentGroups.straightBar, EquipmentGroups.rack],
      gear: EquipmentType.barbell,
      load: LoadKind.barbell,
      prescription: Prescription(3, RepsDose(8)),
      defaultLoadKg: 20,
      primaryMuscles: {Muscle.quads, Muscle.glutes},
      secondaryMuscles: {Muscle.hamstrings, Muscle.abs, Muscle.lowerBack},
      stresses: {BodyArea.knee, BodyArea.lowerBack, BodyArea.hip},
    ),
    Exercise(
      id: ExerciseId.barbellHipThrust,
      requires: [EquipmentGroups.straightBar, EquipmentGroups.anyBench],
      gear: EquipmentType.barbell,
      load: LoadKind.barbell,
      prescription: Prescription(3, RepsDose(10)),
      defaultLoadKg: 20,
      primaryMuscles: {Muscle.glutes},
      secondaryMuscles: {Muscle.hamstrings, Muscle.abs},
      stresses: {BodyArea.hip, BodyArea.lowerBack},
    ),
    Exercise(
      id: ExerciseId.backExtension45,
      requires: [EquipmentGroups.romanChair],
      gear: EquipmentType.romanChair,
      load: LoadKind.bodyweight,
      prescription: Prescription(3, RepsDose(12)),
      primaryMuscles: {Muscle.lowerBack, Muscle.glutes},
      secondaryMuscles: {Muscle.hamstrings},
      stresses: {BodyArea.lowerBack},
    ),
    Exercise(
      id: ExerciseId.legExtensionBench,
      requires: [EquipmentGroups.legAttachment, EquipmentGroups.anyBench],
      gear: EquipmentType.benchLegAttachment,
      load: LoadKind.machine,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 10,
      primaryMuscles: {Muscle.quads},
      stresses: {BodyArea.knee},
    ),
    Exercise(
      id: ExerciseId.legCurlBenchLying,
      requires: [EquipmentGroups.legAttachment, EquipmentGroups.anyBench],
      gear: EquipmentType.benchLegAttachment,
      load: LoadKind.machine,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 10,
      primaryMuscles: {Muscle.hamstrings},
      secondaryMuscles: {Muscle.calves},
      stresses: {BodyArea.knee},
    ),
    Exercise(
      id: ExerciseId.cableGluteKickback,
      // Cu manșeta pe gleznă, la cablul de jos.
      requires: [_cable],
      gear: EquipmentType.cableStation,
      load: LoadKind.cable,
      prescription: Prescription(2, RepsDose(12), perSide: true),
      defaultLoadKg: 5,
      primaryMuscles: {Muscle.glutes},
      secondaryMuscles: {Muscle.hamstrings},
      stresses: {BodyArea.hip, BodyArea.lowerBack},
    ),

    // ── Brațe ───────────────────────────────────────────────────────────
    Exercise(
      id: ExerciseId.cableTricepsPushdown,
      requires: [_cable],
      gear: EquipmentType.cableStation,
      load: LoadKind.cable,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 10,
      primaryMuscles: {Muscle.triceps},
      stresses: {BodyArea.elbow},
    ),
    Exercise(
      id: ExerciseId.dumbbellKickback,
      requires: [_db],
      gear: EquipmentType.dumbbells,
      load: LoadKind.dumbbellSingle,
      prescription: Prescription(3, RepsDose(12), perSide: true),
      defaultLoadKg: 4,
      primaryMuscles: {Muscle.triceps},
      secondaryMuscles: {Muscle.shoulders},
      stresses: {BodyArea.elbow},
    ),
    Exercise(
      id: ExerciseId.dumbbellCurl,
      requires: [_db],
      gear: EquipmentType.dumbbells,
      load: LoadKind.dumbbellPair,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 4,
      primaryMuscles: {Muscle.biceps},
      secondaryMuscles: {Muscle.forearms},
      stresses: {BodyArea.elbow},
    ),
    Exercise(
      id: ExerciseId.cableCurl,
      requires: [_cable],
      gear: EquipmentType.cableStation,
      load: LoadKind.cable,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 10,
      primaryMuscles: {Muscle.biceps},
      secondaryMuscles: {Muscle.forearms},
      stresses: {BodyArea.elbow},
    ),
    Exercise(
      id: ExerciseId.barbellCurl,
      requires: [EquipmentGroups.anyBar],
      gear: EquipmentType.ezBar,
      load: LoadKind.barbell,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 15,
      primaryMuscles: {Muscle.biceps},
      secondaryMuscles: {Muscle.forearms},
      stresses: {BodyArea.elbow, BodyArea.wrist},
    ),

    Exercise(
      id: ExerciseId.ezBarSkullCrusher,
      requires: [EquipmentGroups.ezBar, EquipmentGroups.anyBench],
      gear: EquipmentType.ezBar,
      load: LoadKind.barbell,
      prescription: Prescription(3, RepsDose(10)),
      defaultLoadKg: 10,
      primaryMuscles: {Muscle.triceps},
      stresses: {BodyArea.elbow},
    ),

    // ── Abdomen ─────────────────────────────────────────────────────────
    Exercise(
      id: ExerciseId.plank,
      requires: [],
      gear: null,
      load: LoadKind.bodyweight,
      prescription: Prescription(3, HoldDose(30)),
      primaryMuscles: {Muscle.abs},
      secondaryMuscles: {Muscle.shoulders, Muscle.glutes},
    ),
    Exercise(
      id: ExerciseId.deadBug,
      requires: [],
      gear: null,
      load: LoadKind.bodyweight,
      prescription: Prescription(3, RepsDose(8), perSide: true),
      primaryMuscles: {Muscle.abs},
      secondaryMuscles: {Muscle.hips},
    ),
    Exercise(
      id: ExerciseId.sidePlank,
      requires: [],
      gear: null,
      load: LoadKind.bodyweight,
      prescription: Prescription(2, HoldDose(20), perSide: true),
      primaryMuscles: {Muscle.abs},
      secondaryMuscles: {Muscle.shoulders, Muscle.glutes},
      stresses: {BodyArea.shoulder},
    ),

    Exercise(
      id: ExerciseId.cableKneelingCrunch,
      requires: [_cable],
      gear: EquipmentType.cableStation,
      load: LoadKind.cable,
      prescription: Prescription(3, RepsDose(12)),
      defaultLoadKg: 15,
      primaryMuscles: {Muscle.abs},
      stresses: {BodyArea.lowerBack},
    ),
    Exercise(
      id: ExerciseId.abWheelRolloutKneeling,
      requires: [EquipmentGroups.abWheel],
      gear: EquipmentType.abWheel,
      load: LoadKind.bodyweight,
      prescription: Prescription(3, RepsDose(8)),
      primaryMuscles: {Muscle.abs},
      secondaryMuscles: {Muscle.upperBack, Muscle.shoulders},
      stresses: {BodyArea.lowerBack, BodyArea.shoulder},
    ),
    Exercise(
      id: ExerciseId.declineBenchCrunch,
      requires: [EquipmentGroups.sitUpBench],
      gear: EquipmentType.sitUpBench,
      load: LoadKind.bodyweight,
      prescription: Prescription(3, RepsDose(10)),
      primaryMuscles: {Muscle.abs},
      secondaryMuscles: {Muscle.hips},
      stresses: {BodyArea.lowerBack, BodyArea.hip},
    ),
    Exercise(
      id: ExerciseId.declineBenchKneeRaise,
      // Cu capul la capătul înalt, cu mâinile pe role.
      requires: [EquipmentGroups.sitUpBench],
      gear: EquipmentType.sitUpBench,
      load: LoadKind.bodyweight,
      prescription: Prescription(3, RepsDose(10)),
      primaryMuscles: {Muscle.abs},
      secondaryMuscles: {Muscle.hips},
      stresses: {BodyArea.lowerBack, BodyArea.hip},
    ),

    // ── Mobilitate ──────────────────────────────────────────────────────
    Exercise(
      id: ExerciseId.catCow,
      requires: [],
      gear: null,
      load: LoadKind.bodyweight,
      prescription: Prescription(2, RepsDose(10)),
      primaryMuscles: {Muscle.lowerBack, Muscle.upperBack},
      secondaryMuscles: {Muscle.abs},
      stresses: {BodyArea.wrist},
      tempo: Tempo(up: Duration(seconds: 2), down: Duration(seconds: 2)),
    ),
    Exercise(
      id: ExerciseId.hipFlexorStretch,
      requires: [],
      gear: null,
      load: LoadKind.bodyweight,
      prescription: Prescription(2, HoldDose(30), perSide: true),
      primaryMuscles: {Muscle.hips},
      secondaryMuscles: {Muscle.quads},
      stresses: {BodyArea.knee, BodyArea.hip},
    ),
    Exercise(
      id: ExerciseId.thoracicRotation,
      requires: [],
      gear: null,
      load: LoadKind.bodyweight,
      prescription: Prescription(2, RepsDose(8), perSide: true),
      primaryMuscles: {Muscle.upperBack},
      secondaryMuscles: {Muscle.shoulders},
      tempo: Tempo(up: Duration(seconds: 2), down: Duration(seconds: 2)),
    ),
    Exercise(
      id: ExerciseId.hamstringStretch,
      requires: [],
      gear: null,
      load: LoadKind.bodyweight,
      prescription: Prescription(2, HoldDose(30), perSide: true),
      primaryMuscles: {Muscle.hamstrings},
      secondaryMuscles: {Muscle.calves, Muscle.lowerBack},
    ),
  ];

  static final Map<ExerciseId, Exercise> _bundledById = {for (final e in bundled) e.id: e};

  static Map<ExerciseId, Exercise> _byId = _bundledById;
  static List<Exercise> _all = bundled;
  static Set<ExerciseId> _retired = const {};

  /// Catalogul cu corecturile aplicate, în ordinea din [bundled].
  static List<Exercise> get all => _all;

  static Exercise byId(ExerciseId id) => _byId[id]!;

  /// Exercițiul din cod, fără corecturi.
  static Exercise bundledById(ExerciseId id) => _bundledById[id]!;

  /// Exercițiile scoase din planurile noi (rămân în planurile existente și în istoric).
  static Set<ExerciseId> get retired => _retired;

  /// Aplică [corrections] peste catalogul din cod (corecturile de dinainte se pierd). O valoare
  /// care nu se potrivește exercițiului (secunde la un exercițiu cu repetări, greutate la unul fără
  /// greutăți) e ignorată și aici, chiar dacă a trecut de validare.
  static void applyCorrections(Map<ExerciseId, ExerciseCorrection> corrections, {Set<ExerciseId> retired = const {}}) {
    _all = [for (final e in bundled) _correct(e, corrections[e.id])];
    _byId = {for (final e in _all) e.id: e};
    _retired = Set.unmodifiable(retired);
  }

  /// Înapoi la catalogul din cod (teste).
  static void resetCorrections() => applyCorrections(const {});

  static Exercise _correct(Exercise e, ExerciseCorrection? c) {
    if (c == null) return e;
    final base = e.prescription;
    final dose = switch ((base.dose, c.dose)) {
      (RepsDose(), final RepsDose reps) => reps,
      (HoldDose(), final HoldDose hold) => hold,
      _ => base.dose,
    };
    final sets = c.sets ?? base.sets;
    final load = c.defaultLoadKg;
    return e.corrected(
      prescription: Prescription(sets, dose, perSide: base.perSide),
      defaultLoadKg: load != null && e.load.isWeighted && load > 0 ? load : null,
    );
  }
}

/// O corectură de pe server pentru un exercițiu, deja validată. `null` = valoarea din cod.
class ExerciseCorrection {
  const ExerciseCorrection({this.defaultLoadKg, this.sets, this.dose});

  final double? defaultLoadKg;
  final int? sets;
  final Dose? dose;

  bool get isEmpty => defaultLoadKg == null && sets == null && dose == null;
}
