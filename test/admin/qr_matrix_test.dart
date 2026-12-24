import 'package:flutter_test/flutter_test.dart';
import 'package:forma/admin/domain/qr_matrix.dart';
import 'package:forma/admin/presentation/admin_qr_code.dart';

/// Codul QR al linkului `otpauth://` din „Autentificarea în doi pași” (Etapa 9).
void main() {
  const uri = 'otpauth://totp/Forma%20Admin:sami?secret=JBSWY3DPEHPK3PXP&issuer=Forma%20Admin';

  /// Pătratul de reper din colț: inel negru 7×7, inel alb 5×5, centru negru 3×3.
  void expectFinder(QrMatrix matrix, int top, int left) {
    for (var r = 0; r < 7; r++) {
      for (var c = 0; c < 7; c++) {
        final ring = r == 0 || r == 6 || c == 0 || c == 6;
        final centre = r >= 2 && r <= 4 && c >= 2 && c <= 4;
        expect(matrix.isDark(top + r, left + c), ring || centre, reason: 'reperul ($top, $left), modulul ($r, $c)');
      }
    }
  }

  test('o versiune standard, cu cele trei repere și liniile de sincronizare', () {
    final matrix = QrMatrix.encode(uri);
    expect((matrix.size - 17) % 4, 0, reason: 'latura e 4 × versiune + 17');
    expect(matrix.size, greaterThanOrEqualTo(21));
    expectFinder(matrix, 0, 0);
    expectFinder(matrix, 0, matrix.size - 7);
    expectFinder(matrix, matrix.size - 7, 0);
    for (var i = 8; i < matrix.size - 8; i++) {
      expect(matrix.isDark(6, i), i.isEven, reason: 'sincronizarea orizontală, modulul $i');
      expect(matrix.isDark(i, 6), i.isEven, reason: 'sincronizarea verticală, modulul $i');
    }
  });

  test('același link dă același cod; alt link, alt cod', () {
    final a = QrMatrix.encode(uri);
    final b = QrMatrix.encode(uri);
    final other = QrMatrix.encode(uri.replaceFirst('JBSWY3DPEHPK3PXP', 'KRSXG5CTMVRXEZLU'));
    bool same(QrMatrix x, QrMatrix y) {
      if (x.size != y.size) return false;
      for (var r = 0; r < x.size; r++) {
        for (var c = 0; c < x.size; c++) {
          if (x.isDark(r, c) != y.isDark(r, c)) return false;
        }
      }
      return true;
    }

    expect(same(a, b), isTrue);
    expect(same(a, other), isFalse);
  });

  test('cheia lungă dată de Supabase (32 de caractere) încape, cu module de cel puțin 4 px', () {
    final matrix = QrMatrix.encode(
      'otpauth://totp/forma-dev.supabase.co:administrator.forma@example.com?secret=ABCDEFGHIJKLMNOPQRSTUVWXYZ234567&issuer=forma-dev.supabase.co',
    );
    expect(
      AdminQrCode.moduleSide(matrix, AdminQrCode(matrix: matrix, semanticLabel: '').side),
      greaterThanOrEqualTo(4),
    );
  });
}
