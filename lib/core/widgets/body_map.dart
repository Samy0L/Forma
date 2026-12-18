import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// Grupele musculare afișate pe [BodyMap].
enum Muscle {
  shoulders,
  chest,
  biceps,
  triceps,
  forearms,
  abs,
  upperBack,
  lowerBack,
  glutes,
  hips,
  quads,
  hamstrings,
  calves,
}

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
    canvas.scale(size.width / 120, size.height / 240);
    final paint = Paint()..isAntiAlias = true;
    for (final region in _regions) {
      final muscle = view == BodyView.front ? region.front : region.back;
      paint.color = primary.contains(muscle)
          ? AppColors.muscle
          : secondary.contains(muscle)
          ? AppColors.muscleSoft
          : base;
      for (final shape in region.shapes) {
        canvas.drawPath(shape.toPath(), paint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BodyMapPainter old) =>
      old.view != view ||
      old.base != base ||
      !setEquals(old.primary, primary) ||
      !setEquals(old.secondary, secondary);
}
