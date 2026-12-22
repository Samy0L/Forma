import 'dart:convert';
import 'dart:typed_data';

import 'package:forma/core/device/file_saver.dart';

/// „Salvează ca” în memorie: ține minte fișierele salvate.
class FakeFileSaver implements FileSaver {
  /// `false`: utilizatorul închide dialogul fără să salveze.
  bool accept = true;

  /// Următoarea salvare eșuează.
  bool failNext = false;

  final List<({String fileName, Uint8List bytes, String mimeType})> saved = [];
  int opened = 0;

  @override
  Future<bool> save({required String fileName, required Uint8List bytes, required String mimeType}) async {
    opened++;
    if (failNext) {
      failNext = false;
      throw StateError('salvarea a eșuat');
    }
    if (!accept) return false;
    saved.add((fileName: fileName, bytes: bytes, mimeType: mimeType));
    return true;
  }

  /// Ultimul fișier, citit ca JSON.
  Map<String, Object?> get lastJson => (jsonDecode(utf8.decode(saved.last.bytes)) as Map).cast<String, Object?>();
}
