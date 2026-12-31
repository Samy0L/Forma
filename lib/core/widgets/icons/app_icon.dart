import 'package:flutter/widgets.dart';

import '../../theme/app_palette.dart';
import 'app_icons.dart';

export 'app_icons.dart';

/// Desenează o [AppIconData]. E decorativă (ca `aria-hidden` din design): eticheta
/// accesibilă o pune butonul părinte.
class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size = 24, this.color, this.strokeWidth});

  final AppIconData icon;
  final double size;

  /// Implicit: culoarea textului din paleta curentă.
  final Color? color;

  /// În unitățile viewBox-ului, ca `stroke-width` din SVG. Implicit: cea a iconiței.
  final double? strokeWidth;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _AppIconPainter(
          icon: icon,
          color: color ?? context.palette.text,
          strokeWidth: strokeWidth ?? icon.strokeWidth,
        ),
      ),
    );
  }
}

class _AppIconPainter extends CustomPainter {
  _AppIconPainter({required this.icon, required this.color, required this.strokeWidth});

  final AppIconData icon;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / icon.viewBox;
    canvas.save();
    canvas.scale(scale);
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;
    if (icon.filled) {
      paint.style = PaintingStyle.fill;
      canvas.drawPath(icon.path, paint);
    } else {
      paint
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      // O grosime cerută din afară le schimbă pe toate în aceeași proporție.
      final ratio = strokeWidth / icon.strokeWidth;
      for (final (path, width) in icon.strokes) {
        canvas.drawPath(path, paint..strokeWidth = width * ratio);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AppIconPainter old) =>
      old.icon != icon || old.color != color || old.strokeWidth != strokeWidth;
}
