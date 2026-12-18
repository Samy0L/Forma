import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';

/// Cutie cu contur punctat (`border: 1.5px dashed`): sloturile de poze, sugestiile din Scanare.
class DashedBox extends StatelessWidget {
  const DashedBox({
    super.key,
    required this.color,
    required this.radius,
    this.strokeWidth = 1.5,
    this.fill,
    this.child,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final Color? fill;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRRectPainter(color: color, radius: radius, strokeWidth: strokeWidth, fill: fill),
      child: child,
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter({required this.color, required this.radius, required this.strokeWidth, this.fill});

  final Color color;
  final double radius;
  final double strokeWidth;
  final Color? fill;

  /// Ca în capturile din design (Chrome, 1.5px dashed): liniuțe de ~2 × grosimea, cu spații egale.
  double get _dash => strokeWidth * 2;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(strokeWidth / 2),
      Radius.circular(radius),
    );
    if (fill != null) canvas.drawRRect(rrect, Paint()..color = fill!);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final path = Path()..addRRect(rrect);
    for (final PathMetric metric in path.computeMetrics()) {
      // Împarte conturul în liniuțe egale, ca să se închidă curat.
      final count = (metric.length / (_dash * 2)).floor().clamp(1, 1 << 20);
      final step = metric.length / count;
      for (var d = 0.0; d < metric.length; d += step) {
        canvas.drawPath(metric.extractPath(d, d + step / 2), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter old) =>
      old.color != color || old.radius != radius || old.strokeWidth != strokeWidth || old.fill != fill;
}
