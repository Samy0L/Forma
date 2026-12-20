import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'buttons.dart';
import 'icons/app_icon.dart';

/// Scena desenată din Scanare.dc.html (presa de piept într-o sală): ține locul camerei
/// acolo unde nu există una (teste, desktop). Umple spațiul ca o imagine `cover`.
class ScanSceneIllustration extends StatelessWidget {
  const ScanSceneIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: ColoredBox(
        color: AppColors.scanScene,
        child: SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(width: 390, height: 844, child: CustomPaint(painter: _ScenePainter())),
          ),
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.scanScene);
    final floor = Path()
      ..moveTo(0, 560)
      ..lineTo(390, 520)
      ..lineTo(390, 844)
      ..lineTo(0, 844)
      ..close();
    canvas.drawPath(floor, Paint()..color = AppColors.scanTile);
    canvas.drawLine(
      const Offset(0, 560),
      const Offset(390, 520),
      Paint()
        ..color = AppColors.darkLine
        ..strokeWidth = 1,
    );

    final machine = Paint()
      ..color = AppColors.scanIllustration
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void rrect(double x, double y, double w, double h, double r, Paint paint) =>
        canvas.drawRRect(RRect.fromLTRBR(x, y, x + w, y + h, Radius.circular(r)), paint);
    void line(double x1, double y1, double x2, double y2, Paint paint) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);

    rrect(96, 210, 16, 330, 3, machine);
    rrect(120, 250, 58, 190, 4, machine);
    for (var y = 272.0; y <= 404; y += 22) {
      line(120, y, 178, y, machine);
    }
    canvas.drawPath(
      Path()
        ..moveTo(149, 250)
        ..lineTo(149, 222)
        ..lineTo(104, 222),
      machine,
    );
    rrect(250, 250, 22, 140, 8, machine);
    rrect(196, 410, 104, 18, 7, machine);
    line(248, 428, 248, 528, machine);
    line(214, 528, 286, 528, machine);
    line(112, 300, 178, 300, machine);
    canvas.drawPath(
      Path()
        ..moveTo(178, 300)
        ..lineTo(232, 330)
        ..lineTo(262, 330),
      machine,
    );
    line(232, 330, 226, 352, machine);
    line(232, 330, 238, 308, machine);
    canvas.drawCircle(const Offset(226, 356), 6, machine);
    line(70, 544, 320, 544, machine);

    final dumbbell = Paint()
      ..color = AppColors.ink2
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    rrect(24, 572, 10, 26, 2, dumbbell);
    line(34, 585, 64, 585, dumbbell);
    rrect(64, 572, 10, 26, 2, dumbbell);
  }

  @override
  bool shouldRepaint(_ScenePainter oldDelegate) => false;
}

/// Mesaj pe fundal închis în locul camerei (permisiune, cameră blocată sau lipsă):
/// iconiță `volt` în cerc de 64, titlu Archivo 32, text 15/22 `onDark2`, acțiunea principală
/// (`volt`) și una secundară opțională.
///
/// Trebuie să stea într-un `AppPaletteScope.dark`.
class CameraMessage extends StatelessWidget {
  const CameraMessage({
    super.key,
    required this.title,
    required this.body,
    this.icon = AppIcons.camera,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
    this.extraLabel,
    this.onExtra,
  });

  final AppIconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  /// O alternativă în plus, între acțiunea principală și [secondaryLabel] (ex. „Alege din galerie”).
  final String? extraLabel;
  final VoidCallback? onExtra;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageOnboarding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: AppColors.darkSurface, shape: BoxShape.circle),
              child: AppIcon(icon, size: 28, color: AppColors.volt),
            ),
          ),
          const SizedBox(height: AppSpacing.s20),
          Semantics(
            header: true,
            child: Text(
              title.toUpperCase(),
              textAlign: TextAlign.center,
              style: AppTypography.displaySheet.withColor(AppColors.onDark),
            ),
          ),
          const SizedBox(height: AppSpacing.s10),
          Text(body, textAlign: TextAlign.center, style: AppTypography.body.withColor(AppColors.onDark2)),
          if (actionLabel != null) ...[
            const SizedBox(height: AppSpacing.s24),
            PrimaryButton.centered(label: actionLabel!, onPressed: onAction),
          ],
          if (extraLabel != null) ...[
            const SizedBox(height: AppSpacing.s4),
            GhostLink(label: extraLabel!, onPressed: onExtra),
          ],
          if (secondaryLabel != null) ...[
            const SizedBox(height: AppSpacing.s4),
            GhostLink(label: secondaryLabel!, onPressed: onSecondary),
          ],
        ],
      ),
    );
  }
}
