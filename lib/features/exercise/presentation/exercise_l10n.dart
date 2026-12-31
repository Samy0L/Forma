// Legăturile dintre datele exercițiilor și textele din ARB. Ghidurile (pașii și greșeala
// frecventă) sunt scrise prudent, fără sfaturi medicale; înainte de publicare le verifică un
// antrenor (TODO.md, prioritate mare).
import '../../../core/domain/muscle.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/domain/catalog_corrections.dart';
import '../../plan/domain/exercise.dart';
import '../domain/exercise_media.dart';

/// „Cum se face”: trei pași și greșeala frecventă (fără eticheta „Greșeală frecventă:”).
class ExerciseGuide {
  const ExerciseGuide({required this.steps, required this.mistake});

  final List<String> steps;
  final String mistake;
}

extension ExerciseGuideL10n on ExerciseId {
  /// Ghidul de pe server pentru limba aplicației, dacă a venit unul valid; altfel cel din ARB.
  ExerciseGuide correctedGuide(AppLocalizations l, CatalogCorrections corrections) {
    final remote = corrections.guide(this, l.localeName);
    return remote == null ? guide(l) : ExerciseGuide(steps: remote.steps, mistake: remote.mistake);
  }

  ExerciseGuide guide(AppLocalizations l) => switch (this) {
    ExerciseId.machineChestPress => ExerciseGuide(
      steps: [l.guideMachineChestPressStep1, l.guideMachineChestPressStep2, l.guideMachineChestPressStep3],
      mistake: l.guideMachineChestPressMistake,
    ),
    ExerciseId.dumbbellBenchPress => ExerciseGuide(
      steps: [l.guideDumbbellBenchPressStep1, l.guideDumbbellBenchPressStep2, l.guideDumbbellBenchPressStep3],
      mistake: l.guideDumbbellBenchPressMistake,
    ),
    ExerciseId.inclineDumbbellPress => ExerciseGuide(
      steps: [l.guideInclineDumbbellPressStep1, l.guideInclineDumbbellPressStep2, l.guideInclineDumbbellPressStep3],
      mistake: l.guideInclineDumbbellPressMistake,
    ),
    ExerciseId.cableChestPress => ExerciseGuide(
      steps: [l.guideCableChestPressStep1, l.guideCableChestPressStep2, l.guideCableChestPressStep3],
      mistake: l.guideCableChestPressMistake,
    ),
    ExerciseId.dumbbellFloorPress => ExerciseGuide(
      steps: [l.guideDumbbellFloorPressStep1, l.guideDumbbellFloorPressStep2, l.guideDumbbellFloorPressStep3],
      mistake: l.guideDumbbellFloorPressMistake,
    ),
    ExerciseId.pushUp => ExerciseGuide(
      steps: [l.guidePushUpStep1, l.guidePushUpStep2, l.guidePushUpStep3],
      mistake: l.guidePushUpMistake,
    ),
    ExerciseId.cableFly => ExerciseGuide(
      steps: [l.guideCableFlyStep1, l.guideCableFlyStep2, l.guideCableFlyStep3],
      mistake: l.guideCableFlyMistake,
    ),
    ExerciseId.machineShoulderPress => ExerciseGuide(
      steps: [l.guideMachineShoulderPressStep1, l.guideMachineShoulderPressStep2, l.guideMachineShoulderPressStep3],
      mistake: l.guideMachineShoulderPressMistake,
    ),
    ExerciseId.dumbbellShoulderPress => ExerciseGuide(
      steps: [l.guideDumbbellShoulderPressStep1, l.guideDumbbellShoulderPressStep2, l.guideDumbbellShoulderPressStep3],
      mistake: l.guideDumbbellShoulderPressMistake,
    ),
    ExerciseId.dumbbellLateralRaise => ExerciseGuide(
      steps: [l.guideDumbbellLateralRaiseStep1, l.guideDumbbellLateralRaiseStep2, l.guideDumbbellLateralRaiseStep3],
      mistake: l.guideDumbbellLateralRaiseMistake,
    ),
    ExerciseId.seatedCableRow => ExerciseGuide(
      steps: [l.guideSeatedCableRowStep1, l.guideSeatedCableRowStep2, l.guideSeatedCableRowStep3],
      mistake: l.guideSeatedCableRowMistake,
    ),
    ExerciseId.machineRow => ExerciseGuide(
      steps: [l.guideMachineRowStep1, l.guideMachineRowStep2, l.guideMachineRowStep3],
      mistake: l.guideMachineRowMistake,
    ),
    ExerciseId.oneArmDumbbellRow => ExerciseGuide(
      steps: [l.guideOneArmDumbbellRowStep1, l.guideOneArmDumbbellRowStep2, l.guideOneArmDumbbellRowStep3],
      mistake: l.guideOneArmDumbbellRowMistake,
    ),
    ExerciseId.barbellRow => ExerciseGuide(
      steps: [l.guideBarbellRowStep1, l.guideBarbellRowStep2, l.guideBarbellRowStep3],
      mistake: l.guideBarbellRowMistake,
    ),
    ExerciseId.proneYRaise => ExerciseGuide(
      steps: [l.guideProneYRaiseStep1, l.guideProneYRaiseStep2, l.guideProneYRaiseStep3],
      mistake: l.guideProneYRaiseMistake,
    ),
    ExerciseId.cableFacePull => ExerciseGuide(
      steps: [l.guideCableFacePullStep1, l.guideCableFacePullStep2, l.guideCableFacePullStep3],
      mistake: l.guideCableFacePullMistake,
    ),
    ExerciseId.machineLatPulldown => ExerciseGuide(
      steps: [l.guideMachineLatPulldownStep1, l.guideMachineLatPulldownStep2, l.guideMachineLatPulldownStep3],
      mistake: l.guideMachineLatPulldownMistake,
    ),
    ExerciseId.cableLatPulldown => ExerciseGuide(
      steps: [l.guideCableLatPulldownStep1, l.guideCableLatPulldownStep2, l.guideCableLatPulldownStep3],
      mistake: l.guideCableLatPulldownMistake,
    ),
    ExerciseId.legPress => ExerciseGuide(
      steps: [l.guideLegPressStep1, l.guideLegPressStep2, l.guideLegPressStep3],
      mistake: l.guideLegPressMistake,
    ),
    ExerciseId.gobletSquat => ExerciseGuide(
      steps: [l.guideGobletSquatStep1, l.guideGobletSquatStep2, l.guideGobletSquatStep3],
      mistake: l.guideGobletSquatMistake,
    ),
    ExerciseId.chairSquat => ExerciseGuide(
      steps: [l.guideChairSquatStep1, l.guideChairSquatStep2, l.guideChairSquatStep3],
      mistake: l.guideChairSquatMistake,
    ),
    ExerciseId.dumbbellLunge => ExerciseGuide(
      steps: [l.guideDumbbellLungeStep1, l.guideDumbbellLungeStep2, l.guideDumbbellLungeStep3],
      mistake: l.guideDumbbellLungeMistake,
    ),
    ExerciseId.bodyweightLunge => ExerciseGuide(
      steps: [l.guideBodyweightLungeStep1, l.guideBodyweightLungeStep2, l.guideBodyweightLungeStep3],
      mistake: l.guideBodyweightLungeMistake,
    ),
    ExerciseId.legExtension => ExerciseGuide(
      steps: [l.guideLegExtensionStep1, l.guideLegExtensionStep2, l.guideLegExtensionStep3],
      mistake: l.guideLegExtensionMistake,
    ),
    ExerciseId.legCurl => ExerciseGuide(
      steps: [l.guideLegCurlStep1, l.guideLegCurlStep2, l.guideLegCurlStep3],
      mistake: l.guideLegCurlMistake,
    ),
    ExerciseId.dumbbellRomanianDeadlift => ExerciseGuide(
      steps: [
        l.guideDumbbellRomanianDeadliftStep1,
        l.guideDumbbellRomanianDeadliftStep2,
        l.guideDumbbellRomanianDeadliftStep3,
      ],
      mistake: l.guideDumbbellRomanianDeadliftMistake,
    ),
    ExerciseId.barbellRomanianDeadlift => ExerciseGuide(
      steps: [
        l.guideBarbellRomanianDeadliftStep1,
        l.guideBarbellRomanianDeadliftStep2,
        l.guideBarbellRomanianDeadliftStep3,
      ],
      mistake: l.guideBarbellRomanianDeadliftMistake,
    ),
    ExerciseId.gluteBridge => ExerciseGuide(
      steps: [l.guideGluteBridgeStep1, l.guideGluteBridgeStep2, l.guideGluteBridgeStep3],
      mistake: l.guideGluteBridgeMistake,
    ),
    ExerciseId.calfRaise => ExerciseGuide(
      steps: [l.guideCalfRaiseStep1, l.guideCalfRaiseStep2, l.guideCalfRaiseStep3],
      mistake: l.guideCalfRaiseMistake,
    ),
    ExerciseId.cableTricepsPushdown => ExerciseGuide(
      steps: [l.guideCableTricepsPushdownStep1, l.guideCableTricepsPushdownStep2, l.guideCableTricepsPushdownStep3],
      mistake: l.guideCableTricepsPushdownMistake,
    ),
    ExerciseId.dumbbellKickback => ExerciseGuide(
      steps: [l.guideDumbbellKickbackStep1, l.guideDumbbellKickbackStep2, l.guideDumbbellKickbackStep3],
      mistake: l.guideDumbbellKickbackMistake,
    ),
    ExerciseId.dumbbellCurl => ExerciseGuide(
      steps: [l.guideDumbbellCurlStep1, l.guideDumbbellCurlStep2, l.guideDumbbellCurlStep3],
      mistake: l.guideDumbbellCurlMistake,
    ),
    ExerciseId.cableCurl => ExerciseGuide(
      steps: [l.guideCableCurlStep1, l.guideCableCurlStep2, l.guideCableCurlStep3],
      mistake: l.guideCableCurlMistake,
    ),
    ExerciseId.barbellCurl => ExerciseGuide(
      steps: [l.guideBarbellCurlStep1, l.guideBarbellCurlStep2, l.guideBarbellCurlStep3],
      mistake: l.guideBarbellCurlMistake,
    ),
    ExerciseId.plank => ExerciseGuide(
      steps: [l.guidePlankStep1, l.guidePlankStep2, l.guidePlankStep3],
      mistake: l.guidePlankMistake,
    ),
    ExerciseId.deadBug => ExerciseGuide(
      steps: [l.guideDeadBugStep1, l.guideDeadBugStep2, l.guideDeadBugStep3],
      mistake: l.guideDeadBugMistake,
    ),
    ExerciseId.sidePlank => ExerciseGuide(
      steps: [l.guideSidePlankStep1, l.guideSidePlankStep2, l.guideSidePlankStep3],
      mistake: l.guideSidePlankMistake,
    ),
    ExerciseId.catCow => ExerciseGuide(
      steps: [l.guideCatCowStep1, l.guideCatCowStep2, l.guideCatCowStep3],
      mistake: l.guideCatCowMistake,
    ),
    ExerciseId.hipFlexorStretch => ExerciseGuide(
      steps: [l.guideHipFlexorStretchStep1, l.guideHipFlexorStretchStep2, l.guideHipFlexorStretchStep3],
      mistake: l.guideHipFlexorStretchMistake,
    ),
    ExerciseId.thoracicRotation => ExerciseGuide(
      steps: [l.guideThoracicRotationStep1, l.guideThoracicRotationStep2, l.guideThoracicRotationStep3],
      mistake: l.guideThoracicRotationMistake,
    ),
    ExerciseId.hamstringStretch => ExerciseGuide(
      steps: [l.guideHamstringStretchStep1, l.guideHamstringStretchStep2, l.guideHamstringStretchStep3],
      mistake: l.guideHamstringStretchMistake,
    ),
    // Pasul 14E: ghiduri de verificat de un antrenor (TODO).
    ExerciseId.barbellBenchPress => ExerciseGuide(
      steps: [l.guideBarbellBenchPressStep1, l.guideBarbellBenchPressStep2, l.guideBarbellBenchPressStep3],
      mistake: l.guideBarbellBenchPressMistake,
    ),
    ExerciseId.barbellOverheadPress => ExerciseGuide(
      steps: [l.guideBarbellOverheadPressStep1, l.guideBarbellOverheadPressStep2, l.guideBarbellOverheadPressStep3],
      mistake: l.guideBarbellOverheadPressMistake,
    ),
    ExerciseId.cableKneelingPulldown => ExerciseGuide(
      steps: [l.guideCableKneelingPulldownStep1, l.guideCableKneelingPulldownStep2, l.guideCableKneelingPulldownStep3],
      mistake: l.guideCableKneelingPulldownMistake,
    ),
    ExerciseId.bandAssistedPullUp => ExerciseGuide(
      steps: [l.guideBandAssistedPullUpStep1, l.guideBandAssistedPullUpStep2, l.guideBandAssistedPullUpStep3],
      mistake: l.guideBandAssistedPullUpMistake,
    ),
    ExerciseId.barbellBackSquat => ExerciseGuide(
      steps: [l.guideBarbellBackSquatStep1, l.guideBarbellBackSquatStep2, l.guideBarbellBackSquatStep3],
      mistake: l.guideBarbellBackSquatMistake,
    ),
    ExerciseId.barbellHipThrust => ExerciseGuide(
      steps: [l.guideBarbellHipThrustStep1, l.guideBarbellHipThrustStep2, l.guideBarbellHipThrustStep3],
      mistake: l.guideBarbellHipThrustMistake,
    ),
    ExerciseId.backExtension45 => ExerciseGuide(
      steps: [l.guideBackExtension45Step1, l.guideBackExtension45Step2, l.guideBackExtension45Step3],
      mistake: l.guideBackExtension45Mistake,
    ),
    ExerciseId.legExtensionBench => ExerciseGuide(
      steps: [l.guideLegExtensionBenchStep1, l.guideLegExtensionBenchStep2, l.guideLegExtensionBenchStep3],
      mistake: l.guideLegExtensionBenchMistake,
    ),
    ExerciseId.legCurlBenchLying => ExerciseGuide(
      steps: [l.guideLegCurlBenchLyingStep1, l.guideLegCurlBenchLyingStep2, l.guideLegCurlBenchLyingStep3],
      mistake: l.guideLegCurlBenchLyingMistake,
    ),
    ExerciseId.cableGluteKickback => ExerciseGuide(
      steps: [l.guideCableGluteKickbackStep1, l.guideCableGluteKickbackStep2, l.guideCableGluteKickbackStep3],
      mistake: l.guideCableGluteKickbackMistake,
    ),
    ExerciseId.ezBarSkullCrusher => ExerciseGuide(
      steps: [l.guideEzBarSkullCrusherStep1, l.guideEzBarSkullCrusherStep2, l.guideEzBarSkullCrusherStep3],
      mistake: l.guideEzBarSkullCrusherMistake,
    ),
    ExerciseId.cableKneelingCrunch => ExerciseGuide(
      steps: [l.guideCableKneelingCrunchStep1, l.guideCableKneelingCrunchStep2, l.guideCableKneelingCrunchStep3],
      mistake: l.guideCableKneelingCrunchMistake,
    ),
    ExerciseId.abWheelRolloutKneeling => ExerciseGuide(
      steps: [
        l.guideAbWheelRolloutKneelingStep1,
        l.guideAbWheelRolloutKneelingStep2,
        l.guideAbWheelRolloutKneelingStep3,
      ],
      mistake: l.guideAbWheelRolloutKneelingMistake,
    ),
    ExerciseId.declineBenchCrunch => ExerciseGuide(
      steps: [l.guideDeclineBenchCrunchStep1, l.guideDeclineBenchCrunchStep2, l.guideDeclineBenchCrunchStep3],
      mistake: l.guideDeclineBenchCrunchMistake,
    ),
    ExerciseId.declineBenchKneeRaise => ExerciseGuide(
      steps: [l.guideDeclineBenchKneeRaiseStep1, l.guideDeclineBenchKneeRaiseStep2, l.guideDeclineBenchKneeRaiseStep3],
      mistake: l.guideDeclineBenchKneeRaiseMistake,
    ),
  };
}

extension CueTextL10n on CueText {
  /// `\n` separă rândurile; playerul le scrie cu MAJUSCULE.
  String label(AppLocalizations l) => switch (this) {
    CueText.elbowsUnderWrists => l.cueElbowsUnderWrists,
    CueText.armsNearlyVertical => l.cueArmsNearlyVertical,
    CueText.exhaleOnPush => l.cueExhaleOnPush,
    CueText.controlDown => l.cueControlDown,
    CueText.shoulderBladesBack => l.cueShoulderBladesBack,
    CueText.chestUp => l.cueChestUp,
    CueText.backStraight => l.cueBackStraight,
    CueText.coreTight => l.cueCoreTight,
    CueText.kneesOverToes => l.cueKneesOverToes,
    CueText.hipsBack => l.cueHipsBack,
    CueText.squeezeGlutes => l.cueSqueezeGlutes,
    CueText.elbowsStill => l.cueElbowsStill,
    CueText.pullElbows => l.cuePullElbows,
    CueText.shouldersDown => l.cueShouldersDown,
    CueText.breatheSteady => l.cueBreatheSteady,
    CueText.hipsLevel => l.cueHipsLevel,
    CueText.slowAndSmooth => l.cueSlowAndSmooth,
    CueText.heelsDown => l.cueHeelsDown,
    CueText.pauseAtTop => l.cuePauseAtTop,
    CueText.lowerBackDown => l.cueLowerBackDown,
    CueText.stretchNoPain => l.cueStretchNoPain,
  };
}

extension ExercisePositionL10n on ExercisePosition {
  String label(AppLocalizations l) => switch (this) {
    ExercisePosition.standing => l.positionStanding,
    ExercisePosition.seated => l.positionSeated,
    ExercisePosition.lying => l.positionLying,
    ExercisePosition.faceDown => l.positionFaceDown,
    ExercisePosition.plank => l.positionPlank,
    ExercisePosition.side => l.positionSide,
    ExercisePosition.allFours => l.positionAllFours,
    ExercisePosition.kneeling => l.positionKneeling,
    ExercisePosition.benchSupported => l.positionBenchSupported,
    ExercisePosition.handSupported => l.positionHandSupported,
    ExercisePosition.bentOver => l.positionBentOver,
    ExercisePosition.onKnees => l.positionOnKnees,
    ExercisePosition.hanging => l.positionHanging,
  };
}

extension MuscleL10n on Muscle {
  /// Cu literă mică („umeri (deltoid)”): se folosește în liste.
  String label(AppLocalizations l) => switch (this) {
    Muscle.shoulders => l.muscleShoulders,
    Muscle.chest => l.muscleChest,
    Muscle.biceps => l.muscleBiceps,
    Muscle.triceps => l.muscleTriceps,
    Muscle.forearms => l.muscleForearms,
    Muscle.abs => l.muscleAbs,
    Muscle.upperBack => l.muscleUpperBack,
    Muscle.lowerBack => l.muscleLowerBack,
    Muscle.glutes => l.muscleGlutes,
    Muscle.hips => l.muscleHips,
    Muscle.quads => l.muscleQuads,
    Muscle.hamstrings => l.muscleHamstrings,
    Muscle.calves => l.muscleCalves,
  };
}
