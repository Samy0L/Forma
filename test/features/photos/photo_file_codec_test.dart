import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/photos/data/photo_file_codec.dart';

void main() {
  final codec = PhotoFileCodec();
  final image = Uint8List.fromList(List.generate(2000, (i) => (i * 7) % 256));
  const meta = {'angle': 'front', 'takenAt': '2026-12-18T07:30:00.000Z'};
  late SecretKey key;
  late Uint8List file;

  setUp(() async {
    key = await codec.newKey();
    file = await codec.encode(key: key, meta: meta, image: image);
  });

  Uint8List metaBlock(Uint8List bytes) {
    final length = codec.metaLength(bytes);
    return Uint8List.sublistView(bytes, PhotoFileCodec.headerLength, PhotoFileCodec.headerLength + length);
  }

  final throwsPhotoFile = throwsA(isA<PhotoFileException>());

  test('criptare și decriptare: aceleași metadate și aceeași imagine', () async {
    expect(await codec.decodeMeta(metaBlock(file), key), meta);
    expect(await codec.decodeImage(file, key), image);
  });

  test('cheia are 32 de octeți (AES-256)', () async {
    expect(await key.extractBytes(), hasLength(32));
  });

  test('aceeași poză criptată de două ori dă fișiere diferite (nonce aleator)', () async {
    final again = await codec.encode(key: key, meta: meta, image: image);
    expect(again, isNot(file));
  });

  test('cu altă cheie nu se poate decripta nimic', () async {
    final other = await codec.newKey();
    await expectLater(codec.decodeMeta(metaBlock(file), other), throwsPhotoFile);
    await expectLater(codec.decodeImage(file, other), throwsPhotoFile);
  });

  test('un octet schimbat oriunde în blocurile criptate e respins', () async {
    final metaEnd = PhotoFileCodec.headerLength + codec.metaLength(file);
    for (final position in [PhotoFileCodec.headerLength + 3, metaEnd - 1, metaEnd + 20, file.length - 1]) {
      final broken = Uint8List.fromList(file)..[position] ^= 0x01;
      if (position < metaEnd) {
        await expectLater(codec.decodeMeta(metaBlock(broken), key), throwsPhotoFile, reason: 'octetul $position');
      } else {
        await expectLater(codec.decodeImage(broken, key), throwsPhotoFile, reason: 'octetul $position');
      }
    }
  });

  test('fișier tăiat, gol sau care nu e o poză Forma', () async {
    expect(() => codec.metaLength(Uint8List(3)), throwsPhotoFile);
    expect(() => codec.metaLength(Uint8List.fromList('JFIF0000'.codeUnits)), throwsPhotoFile);
    await expectLater(codec.decodeImage(Uint8List.sublistView(file, 0, file.length - 40), key), throwsPhotoFile);
    final metaEnd = PhotoFileCodec.headerLength + codec.metaLength(file);
    await expectLater(codec.decodeImage(Uint8List.sublistView(file, 0, metaEnd), key), throwsPhotoFile);
  });

  test('lungimea metadatelor modificată în antet e respinsă', () async {
    final broken = Uint8List.fromList(file);
    ByteData.sublistView(broken).setUint32(4, 5);
    expect(() => codec.metaLength(broken), throwsPhotoFile);
    ByteData.sublistView(broken).setUint32(4, codec.metaLength(file) + 4);
    await expectLater(codec.decodeImage(broken, key), throwsPhotoFile);
  });

  test('blocul de metadate nu poate fi pus în locul imaginii (AAD diferit)', () async {
    final metaBytes = metaBlock(file);
    final swapped = Uint8List.fromList([...file.sublist(0, PhotoFileCodec.headerLength), ...metaBytes, ...metaBytes]);
    await expectLater(codec.decodeImage(swapped, key), throwsPhotoFile);
  });
}
