import '../../plan/domain/exercise.dart';

/// Poziția din eyebrow-ul ecranului Exercițiu („Umeri · Gantere · în picioare”).
enum ExercisePosition {
  standing,
  seated,
  lying,
  faceDown,
  plank,
  side,
  allFours,
  kneeling,
  benchSupported,

  /// Cu o mână pe bancă, pe scaun sau pe genunchi: banca nu e obligatorie.
  handSupported,
  bentOver,

  /// Pe ambii genunchi (tras din genunchi, abdomene la scripete, roata); [kneeling] e pe unul.
  onKnees,
  hanging,
}

/// De unde vine figura animată a unui exercițiu (stratul 1 al playerului, DESIGN.md §4).
///
/// Un clip real (video cu fundal transparent, Rive) va fi o subclasă nouă (ex. `VideoSource`)
/// cu implementarea ei de `ExerciseAnimation`; playerul și ecranele nu se schimbă.
sealed class AnimationSource {
  const AnimationSource();
}

/// Manechinul vectorial din ModelExercitiu.dc.html.
final class MannequinSource extends AnimationSource {
  const MannequinSource(this.kind);

  final MannequinKind kind;
}

enum MannequinKind { shoulderPress }

/// Silueta cu mușchii lucrați evidențiați (temporar, până la clipurile reale).
final class SilhouetteSource extends AnimationSource {
  const SilhouetteSource();
}

/// Faza repetării: concentrică (sus) sau excentrică (jos).
enum LoopPhase { up, down }

/// Când e vizibilă o indicație în buclă.
sealed class CueTiming {
  const CueTiming();
}

/// Pe toată durata unei faze (oricare ar fi tempo-ul).
final class PhaseTiming extends CueTiming {
  const PhaseTiming(this.phase);

  final LoopPhase phase;
}

/// Un interval exact în buclă; dacă [start] > [end], trece peste capătul buclei.
final class WindowTiming extends CueTiming {
  const WindowTiming(this.start, this.end);

  final Duration start;
  final Duration end;
}

/// Un punct pe scena playerului (350×380, ca în design).
class StagePoint {
  const StagePoint(this.x, this.y);

  final double x;
  final double y;
}

/// Textele indicațiilor (din ARB). Câteva sunt refolosite la mai multe exerciții.
enum CueText {
  elbowsUnderWrists,
  armsNearlyVertical,
  exhaleOnPush,
  controlDown,
  shoulderBladesBack,
  chestUp,
  backStraight,
  coreTight,
  kneesOverToes,
  hipsBack,
  squeezeGlutes,
  elbowsStill,
  pullElbows,
  shouldersDown,
  breatheSteady,
  hipsLevel,
  slowAndSmooth,
  heelsDown,
  pauseAtTop,
  lowerBackDown,
  stretchNoPain,
}

/// O indicație: text, când apare și, opțional, unde (cu linie spre un punct de pe corp).
/// Fără poziție, playerul o pune în stânga sus, doar ca text.
class MediaCue {
  const MediaCue(this.text, this.timing, {this.textOrigin, this.leaderStart, this.anchor});

  final CueText text;
  final CueTiming timing;
  final StagePoint? textOrigin;
  final StagePoint? leaderStart;
  final StagePoint? anchor;
}

/// Un arc de unghi cu etichetă („90°” la cot).
class MediaAngle {
  const MediaAngle({
    required this.degrees,
    required this.timing,
    required this.center,
    required this.radius,
    required this.startAngle,
    required this.sweepAngle,
    required this.labelOrigin,
  });

  final int degrees;
  final CueTiming timing;
  final StagePoint center;
  final double radius;

  /// În radiani, ca la `Canvas.drawArc`.
  final double startAngle;
  final double sweepAngle;
  final StagePoint labelOrigin;
}

/// Ce are nevoie playerul pentru un exercițiu (DESIGN.md §4): animația, poziția și indicațiile.
/// Tempo-ul și mușchii vin din [Exercise].
class ExerciseMedia {
  const ExerciseMedia({
    required this.exercise,
    required this.position,
    this.animation = const SilhouetteSource(),
    this.cues = const [],
    this.angles = const [],
  });

  final ExerciseId exercise;
  final ExercisePosition position;
  final AnimationSource animation;
  final List<MediaCue> cues;
  final List<MediaAngle> angles;
}
