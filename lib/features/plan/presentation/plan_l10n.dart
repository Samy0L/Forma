import '../../../l10n/app_localizations.dart';
import '../../onboarding/domain/equipment.dart';
import '../../onboarding/presentation/onboarding_l10n.dart';
import '../domain/exercise.dart';
import '../domain/session_key.dart';
import '../domain/split_planner.dart';
import '../domain/weekday.dart';
import '../domain/weekly_plan.dart';

extension WeekdayL10n on Weekday {
  String label(AppLocalizations l) => switch (this) {
    Weekday.monday => l.dayMon,
    Weekday.tuesday => l.dayTue,
    Weekday.wednesday => l.dayWed,
    Weekday.thursday => l.dayThu,
    Weekday.friday => l.dayFri,
    Weekday.saturday => l.daySat,
    Weekday.sunday => l.daySun,
  };

  String short(AppLocalizations l) => switch (this) {
    Weekday.monday => l.dayShortMon,
    Weekday.tuesday => l.dayShortTue,
    Weekday.wednesday => l.dayShortWed,
    Weekday.thursday => l.dayShortThu,
    Weekday.friday => l.dayShortFri,
    Weekday.saturday => l.dayShortSat,
    Weekday.sunday => l.dayShortSun,
  };
}

extension SplitKindL10n on SplitKind {
  String label(AppLocalizations l) => switch (this) {
    SplitKind.fullBody => l.splitFullBody,
    SplitKind.upperLower => l.splitUpperLower,
    SplitKind.pushPullLegs => l.splitPushPullLegs,
  };
}

extension ScheduledSessionL10n on ScheduledSession {
  /// „Corp întreg A”, „Partea de sus”…
  String label(AppLocalizations l) => SessionKey.of(this).label(l);
}

extension SessionKeyL10n on SessionKey {
  /// „Corp întreg A”, „Partea de sus”…
  String label(AppLocalizations l) => switch ((kind, variant)) {
    (SessionKind.fullBody, SessionVariant.a) => l.sessionFullBodyA,
    (SessionKind.fullBody, SessionVariant.b) => l.sessionFullBodyB,
    (SessionKind.fullBody, null) => l.sessionFullBody,
    (SessionKind.upper, _) => l.sessionUpper,
    (SessionKind.legs, _) => l.sessionLegs,
    (SessionKind.push, _) => l.sessionPush,
    (SessionKind.pull, _) => l.sessionPull,
    (SessionKind.mobility, _) => l.sessionMobility,
    (SessionKind.extra, _) => l.sessionExtra,
  };
}

extension ExerciseL10n on Exercise {
  String name(AppLocalizations l) => id.name(l);

  /// Aparatul din rândurile planului („Presă piept”, „Gantere”, „Fără aparat”): cel din [equipment].
  String gearLabel(AppLocalizations l, Set<EquipmentType> equipment) =>
      gearWith(equipment)?.name(l) ?? l.equipmentNone;

  /// Aparatul din cardurile Forță („Aparat presă piept”, „Aparat la 45°”).
  String strengthGearLabel(AppLocalizations l, Set<EquipmentType> equipment) => switch (id) {
    ExerciseId.machineChestPress => l.strengthGearChestPress,
    ExerciseId.legPress => l.strengthGearLegPress,
    _ => gearLabel(l, equipment),
  };

  /// „pe picior”, „pe braț”, „pe parte” pentru exercițiile făcute pe rând.
  String? perSideLabel(AppLocalizations l) {
    if (!prescription.perSide) return null;
    return switch (id) {
      ExerciseId.dumbbellLunge ||
      ExerciseId.bodyweightLunge ||
      ExerciseId.hipFlexorStretch ||
      ExerciseId.hamstringStretch => l.planPerLeg,
      ExerciseId.oneArmDumbbellRow || ExerciseId.dumbbellKickback => l.planPerArm,
      _ => l.planPerSide,
    };
  }
}

extension ExerciseIdL10n on ExerciseId {
  String name(AppLocalizations l) => switch (this) {
    ExerciseId.machineChestPress => l.exerciseChestPress,
    ExerciseId.dumbbellBenchPress => l.exerciseDumbbellBenchPress,
    ExerciseId.inclineDumbbellPress => l.exerciseInclineDumbbellPress,
    ExerciseId.cableChestPress => l.exerciseCableChestPress,
    ExerciseId.dumbbellFloorPress => l.exerciseDumbbellFloorPress,
    ExerciseId.pushUp => l.exercisePushUp,
    ExerciseId.cableFly => l.exerciseCableFly,
    ExerciseId.machineShoulderPress => l.exerciseMachineShoulderPress,
    ExerciseId.dumbbellShoulderPress => l.exerciseShoulderPress,
    ExerciseId.dumbbellLateralRaise => l.exerciseDumbbellLateralRaise,
    ExerciseId.seatedCableRow => l.exerciseSeatedCableRow,
    ExerciseId.machineRow => l.exerciseMachineRow,
    ExerciseId.oneArmDumbbellRow => l.exerciseOneArmDumbbellRow,
    ExerciseId.barbellRow => l.exerciseBarbellRow,
    ExerciseId.proneYRaise => l.exerciseProneYRaise,
    ExerciseId.cableFacePull => l.exerciseCableFacePull,
    ExerciseId.machineLatPulldown => l.exerciseMachineLatPulldown,
    ExerciseId.cableLatPulldown => l.exerciseCableLatPulldown,
    ExerciseId.legPress => l.exerciseLegPress,
    ExerciseId.gobletSquat => l.exerciseGobletSquat,
    ExerciseId.chairSquat => l.exerciseChairSquat,
    ExerciseId.dumbbellLunge => l.exerciseDumbbellLunge,
    ExerciseId.bodyweightLunge => l.exerciseBodyweightLunge,
    ExerciseId.legExtension => l.exerciseLegExtension,
    ExerciseId.legCurl => l.exerciseLegCurl,
    ExerciseId.dumbbellRomanianDeadlift => l.exerciseDumbbellRomanianDeadlift,
    ExerciseId.barbellRomanianDeadlift => l.exerciseBarbellRomanianDeadlift,
    ExerciseId.gluteBridge => l.exerciseGluteBridge,
    ExerciseId.calfRaise => l.exerciseCalfRaise,
    ExerciseId.cableTricepsPushdown => l.exerciseCableTricepsPushdown,
    ExerciseId.dumbbellKickback => l.exerciseDumbbellKickback,
    ExerciseId.dumbbellCurl => l.exerciseDumbbellCurl,
    ExerciseId.cableCurl => l.exerciseCableCurl,
    ExerciseId.barbellCurl => l.exerciseBarbellCurl,
    ExerciseId.plank => l.exercisePlank,
    ExerciseId.deadBug => l.exerciseDeadBug,
    ExerciseId.sidePlank => l.exerciseSidePlank,
    ExerciseId.catCow => l.exerciseCatCow,
    ExerciseId.hipFlexorStretch => l.exerciseHipFlexorStretch,
    ExerciseId.thoracicRotation => l.exerciseThoracicRotation,
    ExerciseId.hamstringStretch => l.exerciseHamstringStretch,
    ExerciseId.barbellBenchPress => l.exerciseBarbellBenchPress,
    ExerciseId.barbellOverheadPress => l.exerciseBarbellOverheadPress,
    ExerciseId.cableKneelingPulldown => l.exerciseCableKneelingPulldown,
    ExerciseId.bandAssistedPullUp => l.exerciseBandAssistedPullUp,
    ExerciseId.barbellBackSquat => l.exerciseBarbellBackSquat,
    ExerciseId.barbellHipThrust => l.exerciseBarbellHipThrust,
    ExerciseId.backExtension45 => l.exerciseBackExtension45,
    ExerciseId.legExtensionBench => l.exerciseLegExtensionBench,
    ExerciseId.legCurlBenchLying => l.exerciseLegCurlBenchLying,
    ExerciseId.cableGluteKickback => l.exerciseCableGluteKickback,
    ExerciseId.ezBarSkullCrusher => l.exerciseEzBarSkullCrusher,
    ExerciseId.cableKneelingCrunch => l.exerciseCableKneelingCrunch,
    ExerciseId.abWheelRolloutKneeling => l.exerciseAbWheelRolloutKneeling,
    ExerciseId.declineBenchCrunch => l.exerciseDeclineBenchCrunch,
    ExerciseId.declineBenchKneeRaise => l.exerciseDeclineBenchKneeRaise,
  };

  /// Numele scurt (Forță, butonul din Înlocuire, recordurile): doar pentru numele de peste 21 de
  /// caractere; celelalte rămân întregi. Variantele aceluiași exercițiu rămân deosebite.
  String shortName(AppLocalizations l) => switch (this) {
    ExerciseId.machineChestPress => l.exerciseChestPressShort,
    ExerciseId.seatedCableRow => l.exerciseSeatedCableRowShort,
    ExerciseId.dumbbellShoulderPress => l.exerciseShoulderPressShort,
    ExerciseId.dumbbellBenchPress => l.exerciseDumbbellBenchPressShort,
    ExerciseId.inclineDumbbellPress => l.exerciseInclineDumbbellPressShort,
    ExerciseId.cableChestPress => l.exerciseCableChestPressShort,
    ExerciseId.dumbbellFloorPress => l.exerciseDumbbellFloorPressShort,
    ExerciseId.machineShoulderPress => l.exerciseMachineShoulderPressShort,
    ExerciseId.dumbbellLateralRaise => l.exerciseDumbbellLateralRaiseShort,
    ExerciseId.oneArmDumbbellRow => l.exerciseOneArmDumbbellRowShort,
    ExerciseId.proneYRaise => l.exerciseProneYRaiseShort,
    ExerciseId.cableFacePull => l.exerciseCableFacePullShort,
    ExerciseId.machineLatPulldown => l.exerciseMachineLatPulldownShort,
    ExerciseId.cableLatPulldown => l.exerciseCableLatPulldownShort,
    ExerciseId.legExtension => l.exerciseLegExtensionShort,
    ExerciseId.legCurl => l.exerciseLegCurlShort,
    ExerciseId.dumbbellRomanianDeadlift => l.exerciseDumbbellRomanianDeadliftShort,
    ExerciseId.barbellRomanianDeadlift => l.exerciseBarbellRomanianDeadliftShort,
    ExerciseId.cableTricepsPushdown => l.exerciseCableTricepsPushdownShort,
    ExerciseId.dumbbellKickback => l.exerciseDumbbellKickbackShort,
    ExerciseId.dumbbellCurl => l.exerciseDumbbellCurlShort,
    ExerciseId.cableCurl => l.exerciseCableCurlShort,
    ExerciseId.hipFlexorStretch => l.exerciseHipFlexorStretchShort,
    ExerciseId.hamstringStretch => l.exerciseHamstringStretchShort,
    ExerciseId.barbellBenchPress => l.exerciseBarbellBenchPressShort,
    ExerciseId.barbellOverheadPress => l.exerciseBarbellOverheadPressShort,
    ExerciseId.cableKneelingPulldown => l.exerciseCableKneelingPulldownShort,
    ExerciseId.bandAssistedPullUp => l.exerciseBandAssistedPullUpShort,
    ExerciseId.barbellHipThrust => l.exerciseBarbellHipThrustShort,
    ExerciseId.legExtensionBench => l.exerciseLegExtensionBenchShort,
    ExerciseId.legCurlBenchLying => l.exerciseLegCurlBenchLyingShort,
    ExerciseId.cableGluteKickback => l.exerciseCableGluteKickbackShort,
    ExerciseId.ezBarSkullCrusher => l.exerciseEzBarSkullCrusherShort,
    ExerciseId.cableKneelingCrunch => l.exerciseCableKneelingCrunchShort,
    ExerciseId.abWheelRolloutKneeling => l.exerciseAbWheelRolloutKneelingShort,
    ExerciseId.declineBenchCrunch => l.exerciseDeclineBenchCrunchShort,
    ExerciseId.declineBenchKneeRaise => l.exerciseDeclineBenchKneeRaiseShort,
    _ => name(l),
  };
}

/// „3 × 10” sau „3 × 30 s”.
String doseLabel(AppLocalizations l, Prescription p) => switch (p.dose) {
  RepsDose(:final reps) => l.planSetsReps(p.sets, reps),
  HoldDose(:final seconds) => l.planSetsHold(p.sets, seconds),
};

/// „20 kg”, „2 × 6 kg” (pe mână) sau „greutatea corpului”.
String loadLabel(AppLocalizations l, PlannedLoad load) => switch (load) {
  WeightLoad(:final kg, perHand: true) => l.weightKgPerHand(kg),
  WeightLoad(:final kg) => l.weightKg(kg),
  BodyweightLoad() => l.planBodyweight,
};

/// Textul de sub doză în rândurile planului: „2 × 6 kg · pe picior”, „2 × 6 kg · set de test”.
String plannedLoadCaption(AppLocalizations l, PlannedExercise e) {
  return [
    loadLabel(l, e.load),
    ?e.exercise.perSideLabel(l),
    if (e.testSetFirst) l.planTestSet,
  ].join(' · ');
}
