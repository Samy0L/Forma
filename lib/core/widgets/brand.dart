import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'tags.dart';

/// Sigla: pătrat 14 `volt` cu contur 2 px în culoarea textului + „FORMA” (Archivo 22/900;
/// 20 în antetul din Autentificare, cu [small]).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, required this.name, this.small = false});

  final String name;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      header: true,
      label: name,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: AppColors.volt,
              border: Border.all(color: p.text, width: 2),
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Text(
            name.toUpperCase(),
            style: (small ? AppTypography.logoSmall : AppTypography.logo).withColor(p.text),
          ),
        ],
      ),
    );
  }
}

/// Cardul închis din Bun venit: ganteră încadrată de colțuri `volt`, eticheta
/// „Recunoaștere aparat” și tag-ul aparatului recunoscut. 176 înălțime, rază 20.
class RecognitionHero extends StatelessWidget {
  const RecognitionHero({super.key, required this.label, required this.result, this.resultDetail});

  /// „Recunoaștere aparat”.
  final String label;

  /// „Gantere reglabile”.
  final String result;

  /// „· 2–24 kg”.
  final String? resultDetail;

  static const double height = 176;

  /// Lățimea desenului din design; pe ecrane mai late desenul rămâne centrat.
  static const double _artWidth = 342;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.circular(AppRadii.hero)),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final dx = (constraints.maxWidth - _artWidth) / 2;
            return Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: _HeroPainter(dx))),
                Positioned(
                  left: AppSpacing.s16,
                  top: AppSpacing.s16,
                  right: AppSpacing.s16,
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(color: AppColors.volt, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: AppSpacing.s6),
                      Flexible(
                        child: Text(
                          label.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.inter(size: 12, weight: 600, letterSpacingEm: 0.04)
                              .withColor(AppColors.onDark3),
                        ),
                      ),
                    ],
                  ),
                ),
                // În design tag-ul e la top 24 și acoperă eticheta; la 32 stă lipit de colțurile
                // cadrului (care încep la 58) fără să o atingă.
                Positioned(
                  left: (dx + 92).clamp(AppSpacing.s16, double.infinity),
                  top: 32,
                  child: AppTag(label: result, detail: resultDetail, size: AppTagSize.xl),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeroPainter extends CustomPainter {
  _HeroPainter(this.dx);

  final double dx;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      const Offset(0, 132),
      Offset(size.width, 132),
      Paint()
        ..color = AppColors.welcomeHeroLine
        ..strokeWidth = 1,
    );

    canvas.save();
    canvas.translate(dx, 0);
    final figure = Paint()
      ..color = AppColors.welcomeHeroFigure
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void rrect(double x, double y, double w, double h, double r) =>
        canvas.drawRRect(RRect.fromLTRBR(x, y, x + w, y + h, Radius.circular(r)), figure);
    rrect(112, 86, 16, 44, 3);
    rrect(130, 94, 10, 28, 2);
    canvas.drawLine(const Offset(140, 108), const Offset(202, 108), figure);
    rrect(202, 94, 10, 28, 2);
    rrect(214, 86, 16, 44, 3);

    final corners = Paint()
      ..color = AppColors.volt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(92, 70)
      ..lineTo(92, 58)
      ..lineTo(104, 58)
      ..moveTo(238, 58)
      ..lineTo(250, 58)
      ..lineTo(250, 70)
      ..moveTo(92, 134)
      ..lineTo(92, 146)
      ..lineTo(104, 146)
      ..moveTo(238, 146)
      ..lineTo(250, 146)
      ..lineTo(250, 134);
    canvas.drawPath(path, corners);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeroPainter oldDelegate) => oldDelegate.dx != dx;
}

/// Lista numerotată din Bun venit: rânduri de 38 cu „01” (Archivo 14/700 `ink3`, 20 lățime),
/// text 15/600 la 14 px și separatoare `line` între rânduri.
class StepList extends StatelessWidget {
  const StepList({super.key, required this.steps});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < steps.length; i++)
            Container(
              constraints: const BoxConstraints(minHeight: 38),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
              decoration: BoxDecoration(
                border: i < steps.length - 1 ? Border(bottom: BorderSide(color: p.line)) : null,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    child: Text(
                      (i + 1).toString().padLeft(2, '0'),
                      style: AppTypography.index.withColor(p.text3),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s14),
                  Expanded(child: Text(steps[i], style: AppTypography.bodyStrong.withColor(p.text))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
