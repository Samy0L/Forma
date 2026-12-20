import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/widgets.dart';

import '../domain/body_figure.dart';
import '../domain/muscle.dart';
import '../theme/theme.dart';

export '../domain/body_figure.dart';
export '../domain/muscle.dart';

enum BodyView { front, back }

/// Hartă schematică a corpului (cardul „Azi”): mușchi principali `muscle`, secundari `muscleSoft`,
/// restul în culoarea de bază a paletei (#33353B pe închis).
///
/// Geometria e cea din Azi.dc.html (viewBox 120×240, afișat 88×176). Designul are doar vederea
/// din față; vederea din spate refolosește aceeași siluetă, cu mușchii din spate pe zonele
/// corespunzătoare (de verificat cu designul).
class BodyMap extends StatelessWidget {
  const BodyMap({
    super.key,
    required this.semanticLabel,
    this.view = BodyView.front,
    this.primary = const {},
    this.secondary = const {},
    this.width = 88,
    this.figure = BodyFigure.neutral,
  });

  final String semanticLabel;
  final BodyView view;
  final Set<Muscle> primary;
  final Set<Muscle> secondary;
  final double width;
  final BodyFigure figure;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      image: true,
      label: semanticLabel,
      child: CustomPaint(
        size: Size(width, width * 2),
        painter: _BodyMapPainter(
          view: view,
          figure: figure,
          primary: primary,
          secondary: secondary,
          base: context.palette.bodyBase,
        ),
      ),
    );
  }
}

/// Partea corpului unei zone, pentru variantele de figură ([BodyFigure]).
enum _Part { head, shoulder, arm, chest, waist, hips, leg }

/// O zonă din siluetă și mușchii care o colorează în fiecare vedere.
class _Region {
  const _Region(this.part, this.front, this.back, this.shapes);

  final _Part part;
  final Muscle? front;
  final Muscle? back;
  final List<_Shape> shapes;
}

/// Diferențele unei figuri față de silueta din design (cea neutră): cât se mută spre exterior
/// perechile stânga/dreapta și cât se lățesc talia și bazinul.
class _FigureShape {
  const _FigureShape({this.shoulder = 0, this.chest = 0, this.leg = 0, this.waist = 1, this.hips = 1});

  final double shoulder;
  final double chest;
  final double leg;
  final double waist;
  final double hips;

  static const neutral = _FigureShape();

  /// Umeri mai înguști, talie mai subțire, bazin mai lat.
  static const female = _FigureShape(shoulder: -2, chest: -1, leg: 1.5, waist: 0.88, hips: 1.12);

  /// Umeri mai lați, bazin puțin mai îngust.
  static const male = _FigureShape(shoulder: 2.5, chest: 1, hips: 0.96);

  static _FigureShape of(BodyFigure figure) => switch (figure) {
    BodyFigure.female => female,
    BodyFigure.male => male,
    BodyFigure.neutral => neutral,
  };

  /// [path] din zona [part], adaptată figurii.
  Path apply(_Part part, Path path) {
    final outward = switch (part) {
      _Part.shoulder || _Part.arm => shoulder,
      _Part.chest => chest,
      _Part.leg => leg,
      _Part.head || _Part.waist || _Part.hips => 0.0,
    };
    final scale = switch (part) {
      _Part.waist => waist,
      _Part.hips => hips,
      _ => 1.0,
    };
    if (scale != 1) {
      final m = Matrix4.identity()
        ..translateByDouble(_midline, 0, 0, 1)
        ..scaleByDouble(scale, 1, 1, 1)
        ..translateByDouble(-_midline, 0, 0, 1);
      return path.transform(m.storage);
    }
    if (outward == 0) return path;
    final left = path.getBounds().center.dx < _midline;
    return path.shift(Offset(left ? -outward : outward, 0));
  }

  static const double _midline = 60;
}

sealed class _Shape {
  const _Shape();
  Path toPath();
}

class _RRect extends _Shape {
  const _RRect(this.x, this.y, this.w, this.h, this.r);
  final double x, y, w, h, r;

  @override
  Path toPath() =>
      Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)));
}

class _Ellipse extends _Shape {
  const _Ellipse(this.cx, this.cy, this.rx, this.ry);
  final double cx, cy, rx, ry;

  @override
  Path toPath() => Path()
    ..addOval(Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2));
}

class _Poly extends _Shape {
  const _Poly(this.build);
  final void Function(Path p) build;

  @override
  Path toPath() {
    final p = Path();
    build(p);
    return p..close();
  }
}

// Coordonatele din Azi.dc.html (viewBox 120×240).
void _chestLeft(Path p) => p
  ..moveTo(46, 44)
  ..quadraticBezierTo(60, 42, 59, 46)
  ..lineTo(59, 64)
  ..quadraticBezierTo(50, 68, 42, 62)
  ..quadraticBezierTo(38, 52, 46, 44);

void _chestRight(Path p) => p
  ..moveTo(74, 44)
  ..quadraticBezierTo(60, 42, 61, 46)
  ..lineTo(61, 64)
  ..quadraticBezierTo(70, 68, 78, 62)
  ..quadraticBezierTo(82, 52, 74, 44);

void _hips(Path p) => p
  ..moveTo(45, 108)
  ..lineTo(75, 108)
  ..lineTo(77, 122)
  ..lineTo(43, 122);

const List<_Region> _regions = [
  // cap, gât — mereu în culoarea de bază
  _Region(_Part.head, null, null, [_Ellipse(60, 18, 12, 12), _RRect(54, 30, 12, 8, 3)]),
  _Region(_Part.chest, Muscle.chest, Muscle.upperBack, [_Poly(_chestLeft), _Poly(_chestRight)]),
  _Region(_Part.arm, Muscle.biceps, Muscle.triceps, [_RRect(24, 58, 12, 32, 6), _RRect(84, 58, 12, 32, 6)]),
  _Region(_Part.arm, Muscle.forearms, Muscle.forearms, [_RRect(22, 93, 11, 32, 5), _RRect(87, 93, 11, 32, 5)]),
  _Region(_Part.hips, Muscle.hips, Muscle.glutes, [_Poly(_hips)]),
  _Region(_Part.leg, Muscle.calves, Muscle.calves, [_RRect(44, 182, 12, 44, 6), _RRect(64, 182, 12, 44, 6)]),
  _Region(_Part.shoulder, Muscle.shoulders, Muscle.shoulders, [_Ellipse(36, 48, 10, 9), _Ellipse(84, 48, 10, 9)]),
  _Region(_Part.waist, Muscle.abs, Muscle.lowerBack, [_RRect(49, 68, 22, 38, 6)]),
  _Region(_Part.leg, Muscle.quads, Muscle.hamstrings, [_RRect(42, 124, 16, 54, 8), _RRect(62, 124, 16, 54, 8)]),
];

/// Spațiul siluetei (viewBox-ul din Azi.dc.html).
const Size kBodyCanvasSize = Size(120, 240);

/// Desenează zonele siluetei în spațiul [kBodyCanvasSize]; [paintFor] alege vopseaua fiecărei
/// zone după mușchiul ei în [view] (`null` = cap, gât). [figure] schimbă doar proporțiile.
void paintBodyRegions(
  Canvas canvas,
  BodyView view,
  Paint Function(Muscle? muscle) paintFor, {
  BodyFigure figure = BodyFigure.neutral,
}) {
  final shape = _FigureShape.of(figure);
  for (final region in _regions) {
    final paint = paintFor(view == BodyView.front ? region.front : region.back);
    for (final s in region.shapes) {
      canvas.drawPath(shape.apply(region.part, s.toPath()), paint);
    }
  }
}

/// Vederea în care se văd mai bine [primary]: din spate dacă mai mulți mușchi principali
/// sunt pe spate (spate, fesieri, ischiogambieri, triceps, gambe).
BodyView bodyViewFor(Set<Muscle> primary) {
  var front = 0;
  var back = 0;
  for (final region in _regions) {
    if (region.front != region.back) {
      if (primary.contains(region.front)) front++;
      if (primary.contains(region.back)) back++;
    }
  }
  return back > front ? BodyView.back : BodyView.front;
}

class _BodyMapPainter extends CustomPainter {
  _BodyMapPainter({
    required this.view,
    required this.figure,
    required this.primary,
    required this.secondary,
    required this.base,
  });

  final BodyView view;
  final BodyFigure figure;
  final Set<Muscle> primary;
  final Set<Muscle> secondary;
  final Color base;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / kBodyCanvasSize.width, size.height / kBodyCanvasSize.height);
    final paint = Paint()..isAntiAlias = true;
    paintBodyRegions(
      canvas,
      view,
      (muscle) => paint
        ..color = primary.contains(muscle)
            ? AppColors.muscle
            : secondary.contains(muscle)
            ? AppColors.muscleSoft
            : base,
      figure: figure,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BodyMapPainter old) =>
      old.view != view ||
      old.figure != figure ||
      old.base != base ||
      !setEquals(old.primary, primary) ||
      !setEquals(old.secondary, secondary);
}
