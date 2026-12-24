import 'package:flutter/foundation.dart';
import 'package:qr/qr.dart';

/// Modulele unui cod QR (pătratele negre), făcute de pachetul `qr` (BSD-3-Clause).
/// Desenarea e a noastră ([AdminQrCode]), cu culorile din temă.
@immutable
class QrMatrix {
  const QrMatrix._(this.size, this._dark);

  /// Linkul `otpauth://` al aplicației de autentificare, cu corecția de erori implicită, medie (~15%):
  /// codul se citește și de pe un ecran cu reflexii, fără să crească mult.
  factory QrMatrix.encode(String data) {
    final image = QrImage(QrCode(payload: QrPayload.fromString(data)));
    final size = image.moduleCount;
    return QrMatrix._(size, [
      for (var row = 0; row < size; row++)
        for (var col = 0; col < size; col++) image.isDark(row, col),
    ]);
  }

  /// Modulele pe o latură (21 la versiunea 1, +4 la fiecare versiune).
  final int size;
  final List<bool> _dark;

  /// Zona liberă din jur cerută de standard: 4 module pe fiecare latură.
  static const int quietZone = 4;

  bool isDark(int row, int col) => _dark[row * size + col];
}
