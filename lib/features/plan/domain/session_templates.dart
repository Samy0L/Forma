import 'exercise.dart';
import 'split_planner.dart';

/// Un loc din sesiune și variantele lui, în ordinea preferinței.
///
/// Generatorul ia prima variantă posibilă cu echipamentul confirmat care nu solicită o zonă
/// cu durere. Ultimele variante sunt, unde se poate, fără aparat. Exercițiile adăugate la pasul 14E
/// stau după variantele de dinainte, ca planurile din design să rămână aceleași.
typedef Slot = List<ExerciseId>;

/// Șabloanele sesiunilor. Primele locuri sunt exercițiile de bază; cele de după completează
/// sesiunile mai lungi (60 min) sau locurile rămase goale din lipsă de aparate ori din cauza
/// unei dureri.
abstract final class SessionTemplates {
  // ── Locuri refolosite ─────────────────────────────────────────────────
  static const Slot horizontalPush = [
    ExerciseId.machineChestPress,
    ExerciseId.dumbbellBenchPress,
    ExerciseId.cableChestPress,
    ExerciseId.barbellBenchPress,
    ExerciseId.dumbbellFloorPress,
    ExerciseId.pushUp,
  ];
  static const Slot inclinePush = [
    ExerciseId.inclineDumbbellPress,
    ExerciseId.dumbbellBenchPress,
    ExerciseId.machineChestPress,
    ExerciseId.dumbbellFloorPress,
    ExerciseId.pushUp,
  ];
  static const Slot horizontalPull = [
    ExerciseId.seatedCableRow,
    ExerciseId.machineRow,
    ExerciseId.oneArmDumbbellRow,
    ExerciseId.barbellRow,
    ExerciseId.proneYRaise,
  ];
  static const Slot verticalPull = [
    ExerciseId.machineLatPulldown,
    ExerciseId.cableLatPulldown,
    ExerciseId.cableKneelingPulldown,
    ExerciseId.bandAssistedPullUp,
    ExerciseId.oneArmDumbbellRow,
    ExerciseId.proneYRaise,
  ];
  static const Slot verticalPush = [
    ExerciseId.machineShoulderPress,
    ExerciseId.dumbbellShoulderPress,
    ExerciseId.barbellOverheadPress,
    ExerciseId.dumbbellLateralRaise,
  ];
  static const Slot squat = [
    ExerciseId.legPress,
    ExerciseId.gobletSquat,
    ExerciseId.barbellBackSquat,
    ExerciseId.chairSquat,
    ExerciseId.gluteBridge,
  ];
  static const Slot gobletFirstSquat = [
    ExerciseId.gobletSquat,
    ExerciseId.legPress,
    ExerciseId.barbellBackSquat,
    ExerciseId.chairSquat,
    ExerciseId.gluteBridge,
  ];
  static const Slot lunge = [
    ExerciseId.dumbbellLunge,
    ExerciseId.bodyweightLunge,
    ExerciseId.gluteBridge,
  ];
  static const Slot hinge = [
    ExerciseId.dumbbellRomanianDeadlift,
    ExerciseId.barbellRomanianDeadlift,
    ExerciseId.legCurl,
    ExerciseId.backExtension45,
    ExerciseId.legCurlBenchLying,
    ExerciseId.gluteBridge,
  ];
  static const Slot hamstrings = [ExerciseId.legCurl, ExerciseId.legCurlBenchLying, ExerciseId.gluteBridge];
  static const Slot quads = [ExerciseId.legExtension, ExerciseId.legExtensionBench, ExerciseId.chairSquat];

  /// Fesierii (și zona lombară), după genuflexiuni și îndreptări.
  static const Slot glutes = [
    ExerciseId.barbellHipThrust,
    ExerciseId.cableGluteKickback,
    ExerciseId.backExtension45,
    ExerciseId.gluteBridge,
  ];
  static const Slot calves = [ExerciseId.calfRaise];
  static const Slot chestIsolation = [
    ExerciseId.cableFly,
    ExerciseId.cableFacePull,
    ExerciseId.dumbbellLateralRaise,
    ExerciseId.proneYRaise,
  ];
  static const Slot rearShoulders = [ExerciseId.cableFacePull, ExerciseId.proneYRaise];
  static const Slot sideShoulders = [ExerciseId.dumbbellLateralRaise, ExerciseId.cableFacePull];
  static const Slot triceps = [
    ExerciseId.cableTricepsPushdown,
    ExerciseId.ezBarSkullCrusher,
    ExerciseId.dumbbellKickback,
    ExerciseId.pushUp,
  ];
  static const Slot biceps = [ExerciseId.cableCurl, ExerciseId.dumbbellCurl, ExerciseId.barbellCurl];
  static const Slot core = [
    ExerciseId.plank,
    ExerciseId.deadBug,
    ExerciseId.sidePlank,
    ExerciseId.cableKneelingCrunch,
    ExerciseId.abWheelRolloutKneeling,
    ExerciseId.declineBenchCrunch,
    ExerciseId.declineBenchKneeRaise,
  ];
  static const Slot coreDeadBugFirst = [
    ExerciseId.deadBug,
    ExerciseId.plank,
    ExerciseId.sidePlank,
    ExerciseId.abWheelRolloutKneeling,
    ExerciseId.cableKneelingCrunch,
    ExerciseId.declineBenchKneeRaise,
    ExerciseId.declineBenchCrunch,
  ];

  // ── Sesiuni ───────────────────────────────────────────────────────────

  /// „Corp întreg A”: exact lista din Plan.dc.html cu sala din design.
  static const List<Slot> fullBodyA = [
    horizontalPush,
    horizontalPull,
    squat,
    lunge,
    verticalPush,
    core,
    hinge,
    rearShoulders,
    biceps,
    calves,
  ];

  /// „Corp întreg B”: aceleași grupe, cu alte mișcări.
  static const List<Slot> fullBodyB = [
    inclinePush,
    verticalPull,
    hinge,
    gobletFirstSquat,
    chestIsolation,
    coreDeadBugFirst,
    horizontalPull,
    triceps,
    calves,
  ];

  static const List<Slot> upper = [
    horizontalPush,
    horizontalPull,
    verticalPush,
    verticalPull,
    triceps,
    biceps,
    rearShoulders,
    core,
  ];

  static const List<Slot> legs = [
    squat,
    hinge,
    lunge,
    hamstrings,
    quads,
    calves,
    core,
    glutes,
  ];

  static const List<Slot> push = [
    horizontalPush,
    verticalPush,
    inclinePush,
    [ExerciseId.cableFly, ExerciseId.pushUp],
    sideShoulders,
    triceps,
    core,
    [ExerciseId.pushUp],
  ];

  static const List<Slot> pull = [
    verticalPull,
    horizontalPull,
    rearShoulders,
    biceps,
    hamstrings,
    [ExerciseId.oneArmDumbbellRow, ExerciseId.proneYRaise],
    coreDeadBugFirst,
    [ExerciseId.gluteBridge],
  ];

  static const List<Slot> mobility = [
    [ExerciseId.catCow],
    [ExerciseId.thoracicRotation],
    [ExerciseId.hipFlexorStretch],
    [ExerciseId.hamstringStretch],
    [ExerciseId.gluteBridge],
    [ExerciseId.deadBug],
    [ExerciseId.plank],
  ];

  /// Tiparele de mișcare: două exerciții din același loc lucrează la fel (folosit la înlocuiri).
  static const List<Slot> patterns = [
    horizontalPush,
    inclinePush,
    horizontalPull,
    verticalPull,
    verticalPush,
    squat,
    gobletFirstSquat,
    lunge,
    hinge,
    hamstrings,
    quads,
    glutes,
    calves,
    chestIsolation,
    rearShoulders,
    sideShoulders,
    triceps,
    biceps,
    core,
    coreDeadBugFirst,
  ];

  /// Exercițiile principale din ecranul Forță, în ordinea din design:
  /// presă piept, presă picioare, ramat, împins umeri.
  static const List<Slot> keyLifts = [horizontalPush, squat, horizontalPull, verticalPush];

  static List<Slot> forSession(SessionKind kind, SessionVariant? variant) => switch (kind) {
    SessionKind.fullBody => variant == SessionVariant.b ? fullBodyB : fullBodyA,
    SessionKind.upper => upper,
    SessionKind.legs => legs,
    SessionKind.push => push,
    SessionKind.pull => pull,
    SessionKind.mobility => mobility,
    // Fără șablon: exercițiile vin din ExtraWorkoutPlanner.
    SessionKind.extra => const [],
  };
}
