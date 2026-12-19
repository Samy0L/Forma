import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Un fișier de poză nu are formatul așteptat sau nu poate fi decriptat (stricat sau altă cheie).
class PhotoFileException implements Exception {
  const PhotoFileException(this.message);

  final String message;

  @override
  String toString() => 'PhotoFileException: $message';
}

/// Formatul unui fișier de poză (`<id>.fph`):
///
/// ```text
/// "FPH1" | lungimea blocului de metadate (uint32, big-endian) | metadate | imagine
/// ```
///
/// Ambele blocuri sunt AES-256-GCM (`nonce 12 | text criptat | tag 16`), cu nonce-uri aleatoare
/// diferite. Metadatele (unghiul și data) stau într-un bloc separat, ca lista pozelor să se poată
/// citi fără să decriptăm imaginile. Fiecare bloc are alt AAD, deci nu pot fi schimbate între ele.
class PhotoFileCodec {
  PhotoFileCodec([AesGcm? algorithm]) : _aes = algorithm ?? AesGcm.with256bits();

  final AesGcm _aes;

  static const List<int> _magic = [0x46, 0x50, 0x48, 0x31]; // "FPH1"

  /// Câți octeți trebuie citiți de la începutul fișierului ca să aflăm lungimea metadatelor.
  static const int headerLength = 8;

  static final List<int> _metaAad = utf8.encode('forma/photo/v1/meta');
  static final List<int> _imageAad = utf8.encode('forma/photo/v1/image');

  /// O cheie AES-256 nouă (32 de octeți aleatori).
  Future<SecretKey> newKey() => _aes.newSecretKey();

  Future<Uint8List> encode({
    required SecretKey key,
    required Map<String, Object?> meta,
    required Uint8List image,
  }) async {
    final metaBox = await _aes.encrypt(utf8.encode(jsonEncode(meta)), secretKey: key, aad: _metaAad);
    final imageBox = await _aes.encrypt(image, secretKey: key, aad: _imageAad);
    final metaBytes = metaBox.concatenation();
    final imageBytes = imageBox.concatenation();
    final header = ByteData(headerLength);
    for (var i = 0; i < _magic.length; i++) {
      header.setUint8(i, _magic[i]);
    }
    header.setUint32(4, metaBytes.length);
    return (BytesBuilder(copy: false)
          ..add(header.buffer.asUint8List())
          ..add(metaBytes)
          ..add(imageBytes))
        .takeBytes();
  }

  /// Lungimea blocului de metadate, din primii [headerLength] octeți.
  int metaLength(Uint8List header) {
    if (header.length < headerLength) throw const PhotoFileException('fișier prea scurt');
    for (var i = 0; i < _magic.length; i++) {
      if (header[i] != _magic[i]) throw const PhotoFileException('nu e un fișier de poză');
    }
    final length = ByteData.sublistView(header, 4, headerLength).getUint32(0);
    if (length < _boxOverhead) throw const PhotoFileException('metadate prea scurte');
    return length;
  }

  /// Metadatele, din blocul care începe imediat după antet ([metaBlock] are exact [metaLength] octeți).
  Future<Map<String, Object?>> decodeMeta(Uint8List metaBlock, SecretKey key) async {
    final clear = await _open(metaBlock, key, _metaAad);
    final decoded = jsonDecode(utf8.decode(clear));
    if (decoded is! Map<String, Object?>) throw const PhotoFileException('metadate fără formă');
    return decoded;
  }

  /// Imaginea din tot fișierul.
  Future<Uint8List> decodeImage(Uint8List file, SecretKey key) async {
    final metaEnd = headerLength + metaLength(file);
    if (file.length < metaEnd + _boxOverhead) throw const PhotoFileException('imagine lipsă');
    final clear = await _open(Uint8List.sublistView(file, metaEnd), key, _imageAad);
    return Uint8List.fromList(clear);
  }

  int get _boxOverhead => _aes.nonceLength + 16;

  Future<List<int>> _open(Uint8List block, SecretKey key, List<int> aad) async {
    if (block.length < _boxOverhead) throw const PhotoFileException('bloc prea scurt');
    final box = SecretBox.fromConcatenation(block, nonceLength: _aes.nonceLength, macLength: 16, copy: false);
    try {
      return await _aes.decrypt(box, secretKey: key, aad: aad);
    } on SecretBoxAuthenticationError {
      throw const PhotoFileException('nu se poate decripta (fișier stricat sau altă cheie)');
    }
  }
}
