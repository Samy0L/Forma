import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Salvează un fișier unde alege utilizatorul (dialogul „Salvează ca” al sistemului).
abstract interface class FileSaver {
  /// `false` dacă utilizatorul a închis dialogul fără să salveze.
  Future<bool> save({required String fileName, required Uint8List bytes, required String mimeType});
}

/// Android: „Creează document” (Storage Access Framework, fără permisiuni). iOS: „Salvează în
/// Fișiere”. Pachetul `file_picker`.
class SystemFileSaver implements FileSaver {
  const SystemFileSaver();

  @override
  Future<bool> save({required String fileName, required Uint8List bytes, required String mimeType}) async =>
      await FilePicker.saveFile(fileName: fileName, bytes: bytes, mimeType: mimeType) != null;
}

final fileSaverProvider = Provider<FileSaver>((ref) => const SystemFileSaver());
