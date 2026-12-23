import 'package:flutter/widgets.dart';

/// Dimensiunea scenei playerului din design (ModelExercitiu.dc.html). Toate coordonatele
/// din cue-uri și din animații sunt în acest spațiu; playerul se scalează la lățimea disponibilă.
const Size kPlayerCanvasSize = Size(350, 380);

/// Tempo-ul unei repetări: faza concentrică (sus) + faza excentrică (jos).
@immutable
class PlayerTempo {
  const PlayerTempo({required this.up, required this.down});

  final Duration up;
  final Duration down;

  Duration get total => up + down;

  /// Partea din buclă ocupată de faza „sus” (1 s din 3 s = 0.333).
  double get upFraction => up.inMicroseconds / total.inMicroseconds;

  @override
  bool operator ==(Object other) => other is PlayerTempo && other.up == up && other.down == down;

  @override
  int get hashCode => Object.hash(up, down);
}

/// Interval de timp în buclă în care o indicație e vizibilă.
/// Dacă [start] > [end], intervalul trece peste capătul buclei (ex. [2.7 s, 3 s) ∪ [0, 0.24 s)).
@immutable
class PlayerWindow {
  const PlayerWindow(this.start, this.end);

  final Duration start;
  final Duration end;

  bool contains(Duration t) => start <= end ? (t >= start && t < end) : (t >= start || t < end);
}

/// O indicație cu text și, opțional, linie de legătură (ex. „COATELE SUB ÎNCHEIETURI”).
/// Fără [leaderStart] și [anchor] e doar text (silueta nu are puncte pe corp).
@immutable
class PlayerCue {
  const PlayerCue({required this.text, required this.window, required this.textOrigin, this.leaderStart, this.anchor});

  /// Textul din ARB; `\n` separă rândurile. Se afișează cu MAJUSCULE.
  final String text;
  final PlayerWindow window;

  /// Stânga și linia de bază a primului rând.
  final Offset textOrigin;

  /// Începutul liniei de legătură.
  final Offset? leaderStart;

  /// Punctul de pe corp (bulină de 2.5).
  final Offset? anchor;
}

/// Un arc de unghi cu etichetă (ex. „90°” la cot).
@immutable
class PlayerAngleMarker {
  const PlayerAngleMarker({
    required this.label,
    required this.window,
    required this.center,
    required this.radius,
    required this.startAngle,
    required this.sweepAngle,
    required this.labelOrigin,
  });

  final String label;
  final PlayerWindow window;
  final Offset center;
  final double radius;

  /// În radiani, ca la `Canvas.drawArc`.
  final double startAngle;
  final double sweepAngle;

  /// Stânga și linia de bază a etichetei.
  final Offset labelOrigin;
}

/// Bucla unui clip: durează cât clipul și are [reps] repetări egal distanțate (8 s, 2 repetări =
/// câte 4 s). Fiecare repetare începe cu faza „sus” ([startsUp]) sau „jos”; după mișcare
/// (sus + jos) poate rămâne o pauză, în care repetarea e considerată încheiată.
@immutable
class PlayerClipLoop {
  const PlayerClipLoop({required this.duration, required this.reps, this.startsUp = true}) : assert(reps > 0);

  final Duration duration;
  final int reps;
  final bool startsUp;

  /// Repetarea în curs la momentul [now] din buclă: cât s-a făcut din mișcare (0–1) și dacă e
  /// faza „sus”.
  ({double progress, bool up}) repAt(Duration now, PlayerTempo tempo) {
    final slot = duration.inMicroseconds ~/ reps;
    final local = now.inMicroseconds.remainder(slot);
    final motion = tempo.total.inMicroseconds;
    final first = (startsUp ? tempo.up : tempo.down).inMicroseconds;
    if (local >= motion) return (progress: 1, up: !startsUp);
    return (progress: local / motion, up: local < first ? startsUp : !startsUp);
  }

  @override
  bool operator ==(Object other) =>
      other is PlayerClipLoop && other.duration == duration && other.reps == reps && other.startsUp == startsUp;

  @override
  int get hashCode => Object.hash(duration, reps, startsUp);
}

/// Starea buclei, dată animației.
@immutable
class ExerciseLoop {
  const ExerciseLoop({
    required this.progress,
    required this.tempo,
    this.clip,
    this.playing = true,
    this.onClipPosition,
  });

  /// 0 → 1 pe durata buclei (o repetare sau, cu [clip], tot clipul), liniar.
  final Animation<double> progress;
  final PlayerTempo tempo;

  /// Bucla clipului; `null` la animațiile desenate (bucla e o repetare).
  final PlayerClipLoop? clip;

  /// Playerul rulează (nu e pe pauză și nu e oprit de „Reduce Motion”).
  final bool playing;

  /// Clipul raportează poziția lui, ca indicațiile să rămână sincronizate cu imaginea.
  final ValueChanged<Duration>? onClipPosition;
}

/// Stratul 1 al playerului: figura animată.
///
/// Implementările de acum: un manechin desenat (`ShoulderPressMannequin`) și silueta cu mușchii
/// evidențiați (`MuscleSilhouette`) pentru celelalte exerciții; mai târziu pot veni
/// clipuri 3D (video cu fundal transparent, Rive, Lottie) sincronizate cu aceeași [ExerciseLoop],
/// fără să se schimbe restul playerului.
abstract class ExerciseAnimation {
  const ExerciseAnimation();

  /// Construiește figura în spațiul [kPlayerCanvasSize].
  Widget build(BuildContext context, ExerciseLoop loop);
}
