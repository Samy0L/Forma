import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../body_map.dart';
import 'exercise_animation.dart';
import 'shoulder_press_mannequin.dart' show musclePulse;

/// Animația temporară pentru exercițiile fără manechin: silueta din Azi, pe scena playerului,
/// cu mușchii principali în gradientul holografic (plus strălucire) și cei secundari în
/// `holoSecondary`. Mușchii pulsează 0.45 → 1 → 0.45 în ritmul repetării.
///
/// Se înlocuiește cu un clip real (video, Rive) prin altă [ExerciseAnimation], fără alte schimbări.
class MuscleSilhouette extends ExerciseAnimation {
  const MuscleSilhouette({
    required this.primary,
    this.secondary = const {},
    this.view,
    this.figure = BodyFigure.neutral,
  });

  final Set<Muscle> primary;
  final Set<Muscle> secondary;

  /// Implicit vederea în care se văd mai bine mușchii principali ([bodyViewFor]).
  final BodyView? view;
  final BodyFigure figure;

  @override
  Widget build(BuildContext context, ExerciseLoop loop) => CustomPaint(
    size: kPlayerCanvasSize,
    painter: _SilhouettePainter(
      loop: loop,
      primary: primary,
      secondary: secondary.difference(primary),
      view: view ?? bodyViewFor(primary),
      figure: figure,
    ),
  );
}

class _SilhouettePainter extends CustomPainter {
  _SilhouettePainter({
    required this.loop,
    required this.primary,
    required this.secondary,
    required this.view,
    required this.figure,
  }) : super(repaint: loop.progress);

  final ExerciseLoop loop;
  final Set<Muscle> primary;
  final Set<Muscle> secondary;
  final BodyView view;
  final BodyFigure figure;

  /// Silueta de 120×240 mărită la 150×300, centrată pe scenă (puțin spre dreapta, ca să lase
  /// loc indicațiilor din stânga sus).
  static const double _scale = 1.25;
  static const Offset _origin = Offset(110, 52);

  static final ui.Gradient _holo = ui.Gradient.linear(
    const Offset(20, 40),
    const Offset(100, 200),
    AppColors.holoGradient,
    const [0, 0.5, 1],
  );

  @override
  void paint(Canvas canvas, Size size) {
    final pulse = musclePulse(loop.progress.value, loop.tempo.upFraction);
    canvas.save();
    canvas.scale(size.width / kPlayerCanvasSize.width, size.height / kPlayerCanvasSize.height);
    canvas.translate(_origin.dx, _origin.dy);
    canvas.scale(_scale);

    final base = Paint()..color = AppColors.darkLineStrong;
    // Silueta întreagă, apoi mușchii lucrați peste ea, cu opacitatea pulsului.
    paintBodyRegions(canvas, view, (_) => base, figure: figure);

    canvas.saveLayer(null, Paint()..color = AppColors.ink.withValues(alpha: pulse));
    final glow = Paint()
      ..shader = _holo
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    final holo = Paint()..shader = _holo;
    final soft = Paint()..color = AppColors.holoSecondary.withValues(alpha: AppOpacity.secondaryMuscle);
    final clear = Paint()..color = AppColors.transparent;
    paintBodyRegions(canvas, view, (m) => primary.contains(m) ? glow : clear, figure: figure);
    paintBodyRegions(
      canvas,
      view,
      (m) => primary.contains(m)
          ? holo
          : secondary.contains(m)
          ? soft
          : clear,
      figure: figure,
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SilhouettePainter old) =>
      old.loop != loop ||
      old.view != view ||
      old.figure != figure ||
      !setEquals(old.primary, primary) ||
      !setEquals(old.secondary, secondary);
}
