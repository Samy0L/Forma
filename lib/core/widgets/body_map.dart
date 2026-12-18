import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/widgets.dart';

import '../domain/muscle.dart';
import '../theme/theme.dart';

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
  });

  final String semanticLabel;
  final BodyView view;
  final Set<Muscle> primary;
  final Set<Muscle> secondary;
  final double width;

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
          primary: primary,
          secondary: secondary,
          base: context.palette.bodyBase,
        ),
      ),
    );
  }
}

/// O zonă din siluetă și mușchii care o colorează în fiecare vedere.
class _Region {
  const _Region(this.front, this.back, this.shapes);

  final Muscle? front;
  final Muscle? back;
  final List<_Shape> shapes;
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
  _Region(null, null, [_Ellipse(60, 18, 12, 12), _RRect(54, 30, 12, 8, 3)]),
  _Region(Muscle.chest, Muscle.upperBack, [_Poly(_chestLeft), _Poly(_chestRight)]),
  _Region(Muscle.biceps, Muscle.triceps, [_RRect(24, 58, 12, 32, 6), _RRect(84, 58, 12, 32, 6)]),
  _Region(Muscle.forearms, Muscle.forearms, [_RRect(22, 93, 11, 32, 5), _RRect(87, 93, 11, 32, 5)]),
  _Region(Muscle.hips, Muscle.glutes, [_Poly(_hips)]),
  _Region(Muscle.calves, Muscle.calves, [_RRect(44, 182, 12, 44, 6), _RRect(64, 182, 12, 44, 6)]),
  _Region(Muscle.shoulders, Muscle.shoulders, [_Ellipse(36, 48, 10, 9), _Ellipse(84, 48, 10, 9)]),
  _Region(Muscle.abs, Muscle.lowerBack, [_RRect(49, 68, 22, 38, 6)]),
  _Region(Muscle.quads, Muscle.hamstrings, [_RRect(42, 124, 16, 54, 8), _RRect(62, 124, 16, 54, 8)]),
];

/// Spațiul siluetei (viewBox-ul din Azi.dc.html).
const Size kBodyCanvasSize = Size(120, 240);

/// Desenează zonele siluetei în spațiul [kBodyCanvasSize]; [paintFor] alege vopseaua fiecărei
/// zone după mușchiul ei în [view] (`null` = cap, gât).
void paintBodyRegions(Canvas canvas, BodyView view, Paint Function(Muscle? muscle) paintFor) {
  for (final region in _regions) {
    final paint = paintFor(view == BodyView.front ? region.front : region.back);
    for (final shape in region.shapes) {
      canvas.drawPath(shape.toPath(), paint);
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
    required this.primary,
    required this.secondary,
    required this.base,
  });

  final BodyView view;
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
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BodyMapPainter old) =>
      old.view != view ||
      old.base != base ||
      !setEquals(old.primary, primary) ||
      !setEquals(old.secondary, secondary);
}
