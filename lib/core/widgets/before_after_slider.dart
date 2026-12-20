import 'package:flutter/widgets.dart';

import '../domain/body_figure.dart';

import '../theme/theme.dart';
import 'icons/app_icon.dart';

/// Comparator înainte / după: două imagini suprapuse; „după” e decupată de la poziția
/// slider-ului spre dreapta. Linie albă 2 px, buton rotund 44 cu umbră, etichete de dată sus.
///
/// Accesibil ca slider (creștere / scădere cu 5%).
class BeforeAfterSlider extends StatefulWidget {
  const BeforeAfterSlider({
    super.key,
    required this.before,
    required this.after,
    required this.beforeLabel,
    required this.afterLabel,
    required this.semanticLabel,
    this.height = 380,
    this.initialPosition = 0.5,
  });

  final Widget before;
  final Widget after;

  /// „1 octombrie” — etichetă închisă, stânga sus.
  final String beforeLabel;

  /// „1 decembrie” — etichetă `volt`, dreapta sus.
  final String afterLabel;
  final String semanticLabel;
  final double height;
  final double initialPosition;

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  static const double _step = 0.05;
  late double _pos = widget.initialPosition.clamp(0.0, 1.0);

  void _setFromDx(double dx, double width) {
    setState(() => _pos = (dx / width).clamp(0.0, 1.0));
  }

  void _nudge(double delta) {
    setState(() => _pos = (_pos + delta).clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    final percent = (_pos * 100).round();
    // Un singur nod: etichetele de dată fac parte din [semanticLabel], nu se mai citesc separat.
    return Semantics(
      container: true,
      excludeSemantics: true,
      slider: true,
      label: widget.semanticLabel,
      value: '$percent%',
      increasedValue: '${(((_pos + _step).clamp(0.0, 1.0)) * 100).round()}%',
      decreasedValue: '${(((_pos - _step).clamp(0.0, 1.0)) * 100).round()}%',
      onIncrease: () => _nudge(_step),
      onDecrease: () => _nudge(-_step),
      child: SizedBox(
        height: widget.height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final x = (w * _pos).roundToDouble();
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (d) => _setFromDx(d.localPosition.dx, w),
              onHorizontalDragUpdate: (d) => _setFromDx(d.localPosition.dx, w),
              onTapDown: (d) => _setFromDx(d.localPosition.dx, w),
              child: ClipRRect(
                borderRadius: AppRadii.circular(AppRadii.hero),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ExcludeSemantics(child: widget.before),
                    ClipRect(
                      clipper: _FromLeftClipper(x),
                      child: ExcludeSemantics(child: widget.after),
                    ),
                    Positioned(
                      left: AppSpacing.s12,
                      top: AppSpacing.s12,
                      child: PhotoDateLabel(text: widget.beforeLabel),
                    ),
                    Positioned(
                      right: AppSpacing.s12,
                      top: AppSpacing.s12,
                      child: PhotoDateLabel(text: widget.afterLabel, after: true),
                    ),
                    Positioned(
                      top: 0,
                      bottom: 0,
                      left: x - 1,
                      child: Container(width: 2, color: AppColors.surface),
                    ),
                    Positioned(
                      left: x - 22,
                      top: (widget.height - 44) / 2,
                      child: Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.surface,
                          boxShadow: [
                            BoxShadow(color: AppColors.knobShadow, offset: Offset(0, 2), blurRadius: 6),
                          ],
                        ),
                        child: const AppIcon(AppIcons.chevronsHorizontal, size: 20, color: AppColors.ink),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// `clip-path: inset(0 0 0 Xpx)`.
class _FromLeftClipper extends CustomClipper<Rect> {
  _FromLeftClipper(this.x);

  final double x;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(x, 0, size.width, size.height);

  @override
  bool shouldReclip(_FromLeftClipper old) => old.x != x;
}

/// Eticheta de dată peste o poză: închisă („înainte”) sau `volt` ([after]), 28 înălțime, rază 8.
class PhotoDateLabel extends StatelessWidget {
  const PhotoDateLabel({super.key, required this.text, this.after = false});

  final String text;
  final bool after;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: after ? AppColors.volt : AppColors.photoLabel,
        borderRadius: AppRadii.circular(8),
      ),
      child: Text(
        text,
        style: AppTypography.inter(
          size: 12,
          weight: after ? 700 : 600,
        ).withColor(after ? AppColors.ink : AppColors.onDark),
      ),
    );
  }
}

/// Siluetă placeholder pentru poze (PozeCorp, Comparator), viewBox 80×120.
class BodySilhouette extends StatelessWidget {
  const BodySilhouette({
    super.key,
    required this.color,
    this.filled = true,
    this.width = 54,
    this.variant = 0,
    this.figure = BodyFigure.neutral,
  });

  final Color color;

  /// Plină (Comparator) sau doar contur 2 px (sloturile din PozeCorp).
  final bool filled;
  final double width;

  /// 0 = „înainte”, 1 = „după” (silueta ușor mai subțire din Comparator).
  final int variant;

  /// Proporțiile figurii; conturul din design e cel neutru.
  final BodyFigure figure;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(width, width * 1.5),
        painter: _SilhouettePainter(color: color, filled: filled, variant: variant, figure: figure),
      ),
    );
  }
}

class _SilhouettePainter extends CustomPainter {
  _SilhouettePainter({required this.color, required this.filled, required this.variant, required this.figure});

  final Color color;
  final bool filled;
  final int variant;
  final BodyFigure figure;

  // Conturul: umerii (cu punctul de control al curbei), apoi punctele de la umărul drept, în jurul
  // corpului, până la brațul stâng. Coordonatele din PozeCorp.dc.html și Comparator.dc.html.
  static const _outline = [
    Offset(24, 34), Offset(40, 28), Offset(56, 34), //
    Offset(60, 70), Offset(54, 72), Offset(52, 52), Offset(50, 78), Offset(52, 116), Offset(44, 116),
    Offset(40, 84), Offset(36, 116), Offset(28, 116), Offset(30, 78), Offset(28, 52), Offset(26, 72),
    Offset(20, 70),
  ];
  static const _before = [
    Offset(21, 33), Offset(40, 26), Offset(59, 33), //
    Offset(63, 70), Offset(56, 72), Offset(54, 54), Offset(53, 78), Offset(54, 120), Offset(44, 120),
    Offset(40, 86), Offset(36, 120), Offset(26, 120), Offset(27, 78), Offset(26, 54), Offset(24, 72),
    Offset(17, 70),
  ];
  static const _after = [
    Offset(23, 33), Offset(40, 27), Offset(57, 33), //
    Offset(61, 70), Offset(55, 72), Offset(53, 53), Offset(51, 78), Offset(53, 120), Offset(44, 120),
    Offset(40, 86), Offset(36, 120), Offset(27, 120), Offset(29, 78), Offset(27, 53), Offset(25, 72),
    Offset(19, 70),
  ];

  /// Cât se mută spre exterior umerii și brațele (până la talie) și șoldurile, după figură.
  static (double shoulders, double hips) _shift(BodyFigure figure) => switch (figure) {
    BodyFigure.female => (-2, 2.5),
    BodyFigure.male => (2, -0.5),
    BodyFigure.neutral => (0, 0),
  };

  /// Punctul [p] adaptat figurii: peste talie (y < 75) se mișcă cu umerii, la șolduri (75–90)
  /// cu bazinul, iar picioarele rămân pe loc.
  static Offset _adapt(Offset p, BodyFigure figure) {
    final (shoulders, hips) = _shift(figure);
    final side = (p.dx - 40).sign;
    final dx = p.dy < 75 ? shoulders : (p.dy <= 90 ? hips : 0.0);
    return Offset(p.dx + side * dx, p.dy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 80, size.height / 120);
    final paint = Paint()
      ..color = color
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    final points = [
      for (final p in !filled ? _outline : (variant == 0 ? _before : _after)) _adapt(p, figure),
    ];
    final body = Path()
      ..moveTo(points[0].dx, points[0].dy)
      ..quadraticBezierTo(points[1].dx, points[1].dy, points[2].dx, points[2].dy);
    for (final p in points.skip(3)) {
      body.lineTo(p.dx, p.dy);
    }
    body.close();
    final headCenter = filled ? const Offset(40, 15) : const Offset(40, 16);
    final headRadius = filled ? 9.5 : 10.0;
    canvas.drawCircle(headCenter, headRadius, paint);
    canvas.drawPath(body, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SilhouettePainter old) =>
      old.color != color || old.filled != filled || old.variant != variant || old.figure != figure;
}
