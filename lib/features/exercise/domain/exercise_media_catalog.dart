import 'dart:math' as math;

import '../../plan/domain/exercise.dart';
import 'exercise_media.dart';

/// [ExerciseMedia] pentru fiecare exercițiu din catalog.
///
/// Împinsul de umeri are manechinul și indicațiile din ModelExercitiu.dc.html; celelalte au
/// silueta cu mușchii evidențiați și două indicații: una în faza „sus”, una în faza „jos”.
abstract final class ExerciseMediaCatalog {
  static ExerciseMedia of(ExerciseId id) => _byId[id]!;

  static final Map<ExerciseId, ExerciseMedia> _byId = {for (final m in _all) m.exercise: m};

  /// „COATELE SUB ÎNCHEIETURI” și arcul de 90°: t ∈ [2.7 s, 3 s) ∪ [0, 0.24 s).
  static const CueTiming _elbowsWindow = WindowTiming(Duration(milliseconds: 2700), Duration(milliseconds: 240));

  static ExerciseMedia _simple(ExerciseId id, ExercisePosition position, CueText up, CueText down) => ExerciseMedia(
    exercise: id,
    position: position,
    cues: [MediaCue(up, const PhaseTiming(LoopPhase.up)), MediaCue(down, const PhaseTiming(LoopPhase.down))],
  );

  static final List<ExerciseMedia> _all = [
    _simple(ExerciseId.machineChestPress, ExercisePosition.seated, CueText.exhaleOnPush, CueText.controlDown),
    _simple(ExerciseId.dumbbellBenchPress, ExercisePosition.lying, CueText.exhaleOnPush, CueText.controlDown),
    _simple(ExerciseId.inclineDumbbellPress, ExercisePosition.lying, CueText.exhaleOnPush, CueText.controlDown),
    _simple(ExerciseId.cableChestPress, ExercisePosition.standing, CueText.exhaleOnPush, CueText.controlDown),
    _simple(ExerciseId.dumbbellFloorPress, ExercisePosition.lying, CueText.exhaleOnPush, CueText.controlDown),
    _simple(ExerciseId.pushUp, ExercisePosition.plank, CueText.coreTight, CueText.controlDown),
    _simple(ExerciseId.cableFly, ExercisePosition.standing, CueText.chestUp, CueText.controlDown),
    _simple(ExerciseId.machineShoulderPress, ExercisePosition.seated, CueText.exhaleOnPush, CueText.controlDown),
    ExerciseMedia(
      exercise: ExerciseId.dumbbellShoulderPress,
      position: ExercisePosition.standing,
      animation: MannequinSource(MannequinKind.shoulderPress),
      cues: [
        MediaCue(
          CueText.elbowsUnderWrists,
          _elbowsWindow,
          textOrigin: StagePoint(16, 186),
          leaderStart: StagePoint(70, 172),
          anchor: StagePoint(105, 149),
        ),
        MediaCue(
          CueText.armsNearlyVertical,
          WindowTiming(Duration(milliseconds: 750), Duration(milliseconds: 1500)),
          textOrigin: StagePoint(16, 62),
          leaderStart: StagePoint(104, 68),
          anchor: StagePoint(132, 74),
        ),
      ],
      angles: [
        MediaAngle(
          degrees: 90,
          timing: _elbowsWindow,
          center: StagePoint(113, 140),
          radius: 14,
          startAngle: 0,
          sweepAngle: -math.pi / 2,
          labelOrigin: StagePoint(126, 124),
        ),
      ],
    ),
    _simple(ExerciseId.dumbbellLateralRaise, ExercisePosition.standing, CueText.shouldersDown, CueText.controlDown),
    _simple(ExerciseId.seatedCableRow, ExercisePosition.seated, CueText.pullElbows, CueText.backStraight),
    _simple(ExerciseId.machineRow, ExercisePosition.standing, CueText.pullElbows, CueText.shouldersDown),
    _simple(ExerciseId.oneArmDumbbellRow, ExercisePosition.handSupported, CueText.pullElbows, CueText.backStraight),
    _simple(ExerciseId.barbellRow, ExercisePosition.bentOver, CueText.pullElbows, CueText.backStraight),
    _simple(ExerciseId.proneYRaise, ExercisePosition.faceDown, CueText.shoulderBladesBack, CueText.controlDown),
    _simple(ExerciseId.cableFacePull, ExercisePosition.standing, CueText.pullElbows, CueText.controlDown),
    _simple(ExerciseId.machineLatPulldown, ExercisePosition.seated, CueText.pullElbows, CueText.chestUp),
    _simple(ExerciseId.cableLatPulldown, ExercisePosition.seated, CueText.pullElbows, CueText.chestUp),
    _simple(ExerciseId.legPress, ExercisePosition.seated, CueText.kneesOverToes, CueText.controlDown),
    _simple(ExerciseId.gobletSquat, ExercisePosition.standing, CueText.heelsDown, CueText.chestUp),
    _simple(ExerciseId.chairSquat, ExercisePosition.standing, CueText.heelsDown, CueText.controlDown),
    _simple(ExerciseId.dumbbellLunge, ExercisePosition.standing, CueText.backStraight, CueText.controlDown),
    _simple(ExerciseId.bodyweightLunge, ExercisePosition.standing, CueText.backStraight, CueText.controlDown),
    _simple(ExerciseId.legExtension, ExercisePosition.seated, CueText.pauseAtTop, CueText.controlDown),
    _simple(ExerciseId.legCurl, ExercisePosition.seated, CueText.pauseAtTop, CueText.controlDown),
    _simple(ExerciseId.dumbbellRomanianDeadlift, ExercisePosition.standing, CueText.squeezeGlutes, CueText.hipsBack),
    _simple(ExerciseId.barbellRomanianDeadlift, ExercisePosition.standing, CueText.squeezeGlutes, CueText.hipsBack),
    _simple(ExerciseId.gluteBridge, ExercisePosition.lying, CueText.squeezeGlutes, CueText.controlDown),
    _simple(ExerciseId.calfRaise, ExercisePosition.standing, CueText.pauseAtTop, CueText.controlDown),
    _simple(ExerciseId.cableTricepsPushdown, ExercisePosition.standing, CueText.elbowsStill, CueText.controlDown),
    _simple(ExerciseId.dumbbellKickback, ExercisePosition.handSupported, CueText.elbowsStill, CueText.controlDown),
    _simple(ExerciseId.dumbbellCurl, ExercisePosition.standing, CueText.elbowsStill, CueText.controlDown),
    _simple(ExerciseId.cableCurl, ExercisePosition.standing, CueText.elbowsStill, CueText.controlDown),
    _simple(ExerciseId.barbellCurl, ExercisePosition.standing, CueText.elbowsStill, CueText.controlDown),
    _simple(ExerciseId.plank, ExercisePosition.plank, CueText.coreTight, CueText.breatheSteady),
    _simple(ExerciseId.deadBug, ExercisePosition.lying, CueText.lowerBackDown, CueText.slowAndSmooth),
    _simple(ExerciseId.sidePlank, ExercisePosition.side, CueText.hipsLevel, CueText.breatheSteady),
    _simple(ExerciseId.catCow, ExercisePosition.allFours, CueText.slowAndSmooth, CueText.breatheSteady),
    _simple(ExerciseId.hipFlexorStretch, ExercisePosition.kneeling, CueText.stretchNoPain, CueText.breatheSteady),
    _simple(ExerciseId.thoracicRotation, ExercisePosition.allFours, CueText.slowAndSmooth, CueText.breatheSteady),
    _simple(ExerciseId.hamstringStretch, ExercisePosition.seated, CueText.backStraight, CueText.stretchNoPain),
    // Pasul 14E: exercițiile din prompturile pentru clipuri.
    _simple(ExerciseId.barbellBenchPress, ExercisePosition.lying, CueText.exhaleOnPush, CueText.controlDown),
    _simple(ExerciseId.barbellOverheadPress, ExercisePosition.standing, CueText.coreTight, CueText.controlDown),
    _simple(ExerciseId.cableKneelingPulldown, ExercisePosition.onKnees, CueText.pullElbows, CueText.shouldersDown),
    _simple(ExerciseId.bandAssistedPullUp, ExercisePosition.hanging, CueText.pullElbows, CueText.controlDown),
    _simple(ExerciseId.barbellBackSquat, ExercisePosition.standing, CueText.chestUp, CueText.kneesOverToes),
    _simple(ExerciseId.barbellHipThrust, ExercisePosition.benchSupported, CueText.squeezeGlutes, CueText.controlDown),
    _simple(ExerciseId.backExtension45, ExercisePosition.benchSupported, CueText.squeezeGlutes, CueText.backStraight),
    _simple(ExerciseId.legExtensionBench, ExercisePosition.seated, CueText.pauseAtTop, CueText.controlDown),
    _simple(ExerciseId.legCurlBenchLying, ExercisePosition.faceDown, CueText.hipsLevel, CueText.controlDown),
    _simple(ExerciseId.cableGluteKickback, ExercisePosition.standing, CueText.squeezeGlutes, CueText.backStraight),
    _simple(ExerciseId.ezBarSkullCrusher, ExercisePosition.lying, CueText.elbowsStill, CueText.controlDown),
    _simple(ExerciseId.cableKneelingCrunch, ExercisePosition.onKnees, CueText.coreTight, CueText.slowAndSmooth),
    _simple(ExerciseId.abWheelRolloutKneeling, ExercisePosition.onKnees, CueText.coreTight, CueText.lowerBackDown),
    // Banca pentru abdomene (31.12.2026).
    _simple(ExerciseId.declineBenchCrunch, ExercisePosition.lying, CueText.coreTight, CueText.controlDown),
    _simple(ExerciseId.declineBenchKneeRaise, ExercisePosition.lying, CueText.coreTight, CueText.lowerBackDown),
  ];
}
