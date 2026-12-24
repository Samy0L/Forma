import 'package:flutter/widgets.dart';

import '../../core/theme/theme.dart';
import '../domain/qr_matrix.dart';

/// Codul QR al linkului `otpauth://`, pe alb, cu zona liberă de 4 module din standard.
/// Modulele au un număr întreg de pixeli logici, ca marginile să rămână nete.
class AdminQrCode extends StatelessWidget {
  const AdminQrCode({super.key, required this.matrix, required this.semanticLabel, this.side = 232});

  final QrMatrix matrix;
  final String semanticLabel;

  /// Latura maximă, cu tot cu zona liberă; codul se micșorează la un număr întreg de pixeli pe modul.
  final double side;

  /// Pixelii unui modul pentru [side] (cel puțin 2, ca un telefon să-l poată citi).
  static double moduleSide(QrMatrix matrix, double side) {
    final perModule = (side / (matrix.size + 2 * QrMatrix.quietZone)).floorToDouble();
    return perModule < 2 ? 2 : perModule;
  }

  @override
  Widget build(BuildContext context) {
    final module = moduleSide(matrix, side);
    final total = module * (matrix.size + 2 * QrMatrix.quietZone);
    return Semantics(
      label: semanticLabel,
      image: true,
      child: ExcludeSemantics(
        child: CustomPaint(size: Size.square(total), painter: _QrPainter(matrix, module)),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.matrix, this.module);

  final QrMatrix matrix;
  final double module;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.surface);
    final dark = Paint()
      ..color = AppColors.ink
      ..isAntiAlias = false;
    const quiet = QrMatrix.quietZone;
    for (var row = 0; row < matrix.size; row++) {
      for (var col = 0; col < matrix.size; col++) {
        if (!matrix.isDark(row, col)) continue;
        canvas.drawRect(Rect.fromLTWH((col + quiet) * module, (row + quiet) * module, module, module), dark);
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) => oldDelegate.matrix != matrix || oldDelegate.module != module;
}
