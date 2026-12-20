import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../domain/body_figure.dart';
import '../../theme/app_colors.dart';
import 'exercise_animation.dart';

/// Manechinul vectorial din ModelExercitiu.dc.html: împins umeri cu gantere.
///
/// Rotații (easing cubic, ca `keySplines` din SVG):
/// - brațul: 0° → 70° la umăr; antebrațul: 0° → −62° la cot, în faza „sus”, apoi înapoi;
/// - mușchii (umerii) pulsează 0.45 → 1 → 0.45, cu vârful la finalul fazei „sus”.
///
/// Manechinul din design e [BodyFigure.male]. [BodyFigure.female] are talia mai subțire, bazinul
/// mai lat și părul mai lung; [BodyFigure.neutral] e cel din design fără liniile abdomenului.
/// Umerii, brațele și picioarele rămân pe loc, ca indicațiile de pe scenă să cadă tot pe ele.
class ShoulderPressMannequin extends ExerciseAnimation {
  const ShoulderPressMannequin({this.figure = BodyFigure.male});

  final BodyFigure figure;

  @override
  Widget build(BuildContext context, ExerciseLoop loop) {
    return CustomPaint(size: kPlayerCanvasSize, painter: _MannequinPainter(loop, figure));
  }
}

/// `keySplines="0.45 0 0.2 1; 0.45 0 0.3 1"`.
const Cubic _easeUp = Cubic(0.45, 0, 0.2, 1);
const Cubic _easeDown = Cubic(0.45, 0, 0.3, 1);

/// 0 → 1 (sus) → 0 (jos), cu easing-ul din design.
double mannequinLift(double t, double upFraction) {
  if (t < upFraction) return _easeUp.transform(t / upFraction);
  return 1 - _easeDown.transform((t - upFraction) / (1 - upFraction));
}

/// 0.45 → 1 → 0.45, liniar.
double musclePulse(double t, double upFraction) {
  if (t < upFraction) return 0.45 + 0.55 * (t / upFraction);
  return 1 - 0.55 * ((t - upFraction) / (1 - upFraction));
}

class _MannequinPainter extends CustomPainter {
  _MannequinPainter(this.loop, this.figure) : super(repaint: loop.progress);

  final ExerciseLoop loop;
  final BodyFigure figure;
  bool get _female => figure == BodyFigure.female;

  static const double _armMaxDeg = 70;
  static const double _forearmMaxDeg = -62;

  static final ui.Gradient _holo = ui.Gradient.linear(
    const Offset(110, 120),
    const Offset(240, 170),
    AppColors.holoGradient,
    const [0, 0.5, 1],
  );

  static final ui.Gradient _skin = ui.Gradient.linear(
    const Offset(138, 0),
    const Offset(204, 0),
    const [AppColors.mannequinSkinEdge, AppColors.mannequinSkinMid, AppColors.mannequinSkinEdge],
    const [0, 0.5, 1],
  );

  @override
  void paint(Canvas canvas, Size size) {
    final t = loop.progress.value;
    final up = loop.tempo.upFraction;
    final lift = mannequinLift(t, up);
    final pulse = musclePulse(t, up);

    canvas.save();
    canvas.scale(size.width / kPlayerCanvasSize.width, size.height / kPlayerCanvasSize.height);
    canvas.translate(4, 0); // <g transform="translate(4 0)">

    _paintLegs(canvas);
    _paintBody(canvas);
    _paintShoulderGlow(canvas, pulse);

    final arm = lift * _armMaxDeg;
    final forearm = lift * _forearmMaxDeg;
    _paintArm(canvas, arm, forearm);
    // Brațul drept: matrix(-1 0 0 1 342 0).
    canvas.save();
    canvas.translate(342, 0);
    canvas.scale(-1, 1);
    _paintArm(canvas, arm, forearm);
    canvas.restore();

    canvas.restore();
  }

  void _paintLegs(Canvas canvas) {
    final left = Path()
      ..moveTo(161, 252)
      ..lineTo(158, 312)
      ..lineTo(157, 360);
    final right = Path()
      ..moveTo(181, 252)
      ..lineTo(184, 312)
      ..lineTo(185, 360);
    final outline = _stroke(AppColors.mannequinOutline, 21);
    final fill = _stroke(AppColors.mannequinLimb, 18);
    canvas
      ..drawPath(left, outline)
      ..drawPath(left, fill)
      ..drawPath(right, outline)
      ..drawPath(right, fill);
    final feet = Paint()..color = AppColors.mannequinFeet;
    canvas
      ..drawOval(_ellipse(153, 368, 11, 5), feet)
      ..drawOval(_ellipse(189, 368, 11, 5), feet);
  }

  void _paintBody(Canvas canvas) {
    final hips = _female ? 3.0 : 0.0;
    final shorts = Path()
      ..moveTo(148 - hips, 206)
      ..lineTo(194 + hips, 206)
      ..lineTo(200 + hips, 262)
      ..lineTo(176, 262)
      ..lineTo(171, 238)
      ..lineTo(166, 262)
      ..lineTo(142 - hips, 262)
      ..close();
    canvas
      ..drawPath(shorts, Paint()..color = AppColors.volt)
      ..drawPath(shorts, _stroke(AppColors.mannequinShortsLine, 1.5, round: false));

    final torso = _female
        ? (Path()
            ..moveTo(145, 132)
            ..quadraticBezierTo(171, 125, 197, 132)
            ..lineTo(200, 158)
            ..quadraticBezierTo(189, 182, 197, 208)
            ..lineTo(145, 208)
            ..quadraticBezierTo(153, 182, 142, 158)
            ..close())
        : (Path()
            ..moveTo(143, 132)
            ..quadraticBezierTo(171, 124, 199, 132)
            ..lineTo(204, 160)
            ..quadraticBezierTo(200, 190, 193, 208)
            ..lineTo(149, 208)
            ..quadraticBezierTo(142, 190, 138, 160)
            ..close());
    canvas
      ..drawPath(torso, Paint()..shader = _skin)
      ..drawPath(torso, _stroke(AppColors.mannequinOutline, 1.5, round: false));

    final details = switch (figure) {
      BodyFigure.female => Path()
        ..moveTo(150, 158)
        ..quadraticBezierTo(160, 167, 170, 161)
        ..moveTo(172, 161)
        ..quadraticBezierTo(182, 167, 192, 158),
      BodyFigure.neutral => Path()
        ..moveTo(146, 160)
        ..quadraticBezierTo(158, 167, 170, 160)
        ..moveTo(172, 160)
        ..quadraticBezierTo(184, 167, 196, 160),
      BodyFigure.male => Path()
        ..moveTo(146, 160)
        ..quadraticBezierTo(158, 167, 170, 160)
        ..moveTo(172, 160)
        ..quadraticBezierTo(184, 167, 196, 160)
        ..moveTo(171, 165)
      ..lineTo(171, 204)
      ..moveTo(162, 176)
      ..lineTo(180, 176)
      ..moveTo(162, 188)
      ..lineTo(180, 188)
      ..moveTo(163, 199)
      ..lineTo(179, 199),
    };
    canvas.drawPath(details, _stroke(AppColors.mannequinDetail, 1.3));

    final neck = RRect.fromRectAndRadius(const Rect.fromLTWH(164, 114, 14, 18), const Radius.circular(5));
    canvas
      ..drawRRect(neck, Paint()..color = AppColors.mannequinLimb)
      ..drawRRect(neck, _stroke(AppColors.mannequinOutline, 1.5, round: false));

    final head = _ellipse(171, 100, 15, 18);
    canvas
      ..drawOval(head, Paint()..color = AppColors.mannequinHead)
      ..drawOval(head, _stroke(AppColors.mannequinOutline, 1.5, round: false));

    final hair = _female
        // Păr până sub urechi.
        ? (Path()
            ..moveTo(154, 100)
            ..quadraticBezierTo(152, 77, 171, 77)
            ..quadraticBezierTo(190, 77, 188, 100)
            ..lineTo(189, 115)
            ..quadraticBezierTo(184, 111, 184, 99)
            ..quadraticBezierTo(181, 87, 171, 89)
            ..quadraticBezierTo(161, 87, 158, 99)
            ..quadraticBezierTo(158, 111, 153, 115)
            ..close())
        : (Path()
            ..moveTo(155, 98)
            ..quadraticBezierTo(154, 78, 171, 78)
            ..quadraticBezierTo(188, 78, 187, 98)
            ..quadraticBezierTo(181, 87, 171, 89)
            ..quadraticBezierTo(161, 87, 155, 98)
            ..close());
    canvas.drawPath(hair, Paint()..color = AppColors.darkLine);
  }

  /// Strălucirea estompată (blur 7) a mușchilor, cu opacitate pulsantă.
  void _paintShoulderGlow(Canvas canvas, double opacity) {
    final glow = Paint()
      ..shader = _holo
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.saveLayer(null, Paint()..color = AppColors.ink.withValues(alpha: opacity));
    canvas
      ..drawOval(_ellipse(141, 141, 13, 12), glow)
      ..drawOval(_ellipse(201, 141, 13, 12), glow);
    canvas.restore();
  }

  void _paintArm(Canvas canvas, double armDeg, double forearmDeg) {
    canvas.save();
    _rotateAround(canvas, const Offset(143, 140), armDeg);
    // Brațul.
    canvas
      ..drawLine(const Offset(143, 140), const Offset(109, 140), _stroke(AppColors.mannequinOutline, 17))
      ..drawLine(const Offset(143, 140), const Offset(109, 140), _stroke(AppColors.mannequinLimb, 14));
    canvas.saveLayer(null, Paint()..color = AppColors.ink.withValues(alpha: AppOpacity.holoStroke));
    canvas.drawLine(const Offset(136, 144), const Offset(114, 144), _stroke(null, 5)..shader = _holo);
    canvas.restore();

    // Antebrațul și gantera.
    canvas.save();
    _rotateAround(canvas, const Offset(109, 140), forearmDeg);
    canvas
      ..drawLine(const Offset(109, 140), const Offset(109, 106), _stroke(AppColors.mannequinOutline, 14))
      ..drawLine(const Offset(109, 140), const Offset(109, 106), _stroke(AppColors.mannequinLimb, 11));
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(96, 96, 26, 5), const Radius.circular(2)),
      Paint()..color = AppColors.dumbbellBar,
    );
    for (final x in const [91.0, 119.0]) {
      final plate = RRect.fromRectAndRadius(Rect.fromLTWH(x, 88, 8, 21), const Radius.circular(2));
      canvas
        ..drawRRect(plate, Paint()..color = AppColors.dumbbellPlate)
        ..drawRRect(plate, _stroke(AppColors.ink2, 1, round: false));
    }
    canvas.restore();
    canvas.restore();

    // Articulația umărului (nu se rotește).
    final joint = _ellipse(141, 141, 11, 10);
    canvas
      ..drawOval(joint, Paint()..shader = _holo)
      ..drawOval(
        joint,
        _stroke(AppColors.onDark.withValues(alpha: AppOpacity.jointStroke), 1, round: false),
      );
  }

  static void _rotateAround(Canvas canvas, Offset pivot, double degrees) {
    canvas
      ..translate(pivot.dx, pivot.dy)
      ..rotate(degrees * math.pi / 180)
      ..translate(-pivot.dx, -pivot.dy);
  }

  static Rect _ellipse(double cx, double cy, double rx, double ry) =>
      Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2);

  static Paint _stroke(Color? color, double width, {bool round = true}) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = round ? StrokeCap.round : StrokeCap.butt;
    if (color != null) p.color = color;
    return p;
  }

  @override
  bool shouldRepaint(_MannequinPainter old) => old.loop != loop || old.figure != figure;
}
