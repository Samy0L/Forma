import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/photos/data/photo_file_codec.dart';
import 'package:forma/features/photos/data/photo_key_store.dart';
import 'package:forma/features/photos/data/photo_repository.dart';
import 'package:forma/features/photos/domain/body_photo.dart';
import 'package:image/image.dart' as img;

/// Un JPEG adevărat, cu zgomot (ca să nu se comprime într-un tipar repetitiv).
Uint8List _jpeg(int seed) {
  final image = img.Image(width: 64, height: 48);
  var value = seed;
  for (final pixel in image) {
    value = (value * 1103515245 + 12345) & 0x7fffffff;
    pixel
      ..r = value & 0xff
      ..g = (value >> 8) & 0xff
      ..b = (value >> 16) & 0xff;
  }
  return img.encodeJpg(image, quality: 85);
}

bool _contains(List<int> haystack, List<int> needle) {
  outer:
  for (var i = 0; i <= haystack.length - needle.length; i++) {
    for (var j = 0; j < needle.length; j++) {
      if (haystack[i + j] != needle[j]) continue outer;
    }
    return true;
  }
  return false;
}

/// Seif care nu poate fi citit (ex. Keystore stricat după o restaurare).
class _BrokenKeyStore implements PhotoKeyStore {
  int creates = 0;

  @override
  Future<SecretKey?> read() async => throw const PhotoKeyUnavailableException('seif blocat');

  @override
  Future<SecretKey> obtain(Future<SecretKey> Function() create) async {
    await read();
    creates++;
    return create();
  }

  @override
  Future<void> delete() async {}
}

void main() {
  late Directory root;
  late Directory dir;
  late InMemoryPhotoKeyStore keys;
  late List<String> issues;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('forma_photos_');
    dir = Directory('${root.path}${Platform.pathSeparator}photos');
    keys = InMemoryPhotoKeyStore();
    issues = [];
  });
  tearDown(() => root.delete(recursive: true));

  EncryptedPhotoRepository open({PhotoKeyStore? store}) => EncryptedPhotoRepository(
    directory: dir,
    keys: store ?? keys,
    onIssue: (file, error) => issues.add(file.split(Platform.pathSeparator).last),
  );

  List<File> filesOnDisk() =>
      dir.existsSync() ? dir.listSync(recursive: true).whereType<File>().toList() : const <File>[];

  final dec1 = DateTime(2026, 12, 1, 9);
  final dec4 = DateTime(2026, 12, 4, 9);
  final dec18 = DateTime(2026, 12, 18, 7, 30);
  final nov3 = DateTime(2026, 11, 3, 8);

  test('salvare, listare și citire: aceeași imagine, și după repornire', () async {
    final front = _jpeg(1);
    final side = _jpeg(2);
    final repo = open();
    final saved = await repo.save(angle: PhotoAngle.front, takenAt: dec18, image: front);
    await repo.save(angle: PhotoAngle.side, takenAt: dec18, image: side);

    expect(saved.angle, PhotoAngle.front);
    expect(saved.takenAt, dec18);
    expect(await repo.read(saved), front);

    final restarted = open();
    final photos = await restarted.list();
    expect(photos.map((p) => p.angle), [PhotoAngle.front, PhotoAngle.side]);
    expect(photos.first, saved);
    expect(await restarted.read(photos.first), front);
    expect(await restarted.read(photos.last), side);
    expect(issues, isEmpty);
  });

  test('imaginea și metadatele nu apar necriptate pe disc', () async {
    final image = _jpeg(3);
    await open().save(angle: PhotoAngle.front, takenAt: dec18, image: image);

    final files = filesOnDisk();
    expect(files, hasLength(1));
    final name = files.single.uri.pathSegments.last;
    expect(name, matches(RegExp(r'^[0-9a-f]{32}\.fph$')), reason: 'numele nu spune unghiul sau data');
    final bytes = files.single.readAsBytesSync();
    expect(bytes.sublist(0, 4), utf8.encode('FPH1'));
    expect(_contains(bytes, image.sublist(0, 32)), isFalse, reason: 'începutul JPEG-ului');
    expect(_contains(bytes, image.sublist(image.length ~/ 2, image.length ~/ 2 + 32)), isFalse);
    expect(_contains(bytes, const [0xFF, 0xD8, 0xFF]), isFalse, reason: 'marcajul de început JPEG');
    for (final text in ['front', 'takenAt', '2026-12']) {
      expect(_contains(bytes, utf8.encode(text)), isFalse, reason: text);
    }
  });

  test('sesiuni: în aceeași zi poza nouă o înlocuiește pe cea veche, și pe disc', () async {
    final repo = open();
    await repo.save(angle: PhotoAngle.front, takenAt: nov3, image: _jpeg(6));
    await repo.save(angle: PhotoAngle.front, takenAt: dec1, image: _jpeg(4));
    await repo.save(angle: PhotoAngle.back, takenAt: dec1, image: _jpeg(5));
    final newer = _jpeg(7);
    final replacement = await repo.save(angle: PhotoAngle.front, takenAt: dec1.add(const Duration(hours: 2)), image: newer);

    final photos = await repo.list();
    expect(photos.map((p) => (p.day, p.angle)), [
      (DateTime(2026, 11, 3), PhotoAngle.front),
      (DateTime(2026, 12, 1), PhotoAngle.front),
      (DateTime(2026, 12, 1), PhotoAngle.back),
    ]);
    expect(photos[1], replacement);
    expect(filesOnDisk(), hasLength(3));
    expect(await open().read((await open().list())[1]), newer);
  });

  test('o sesiune nouă la mai puțin de 7 zile o înlocuiește pe cea dinainte, cu tot cu fișiere', () async {
    final repo = open();
    await repo.save(angle: PhotoAngle.front, takenAt: dec1, image: _jpeg(4));
    await repo.save(angle: PhotoAngle.back, takenAt: dec1, image: _jpeg(5));
    final retake = await repo.save(angle: PhotoAngle.front, takenAt: dec4, image: _jpeg(6));

    expect(await repo.list(), [retake]);
    expect(filesOnDisk(), hasLength(1));
    expect(await open().list(), [retake]);
  });

  test('cu ceasul dat înapoi, poza nouă intră în sesiunea cea mai nouă și nu se pierde', () async {
    final repo = open();
    await repo.save(angle: PhotoAngle.front, takenAt: dec18, image: _jpeg(12));
    final back = await repo.save(angle: PhotoAngle.back, takenAt: dec1, image: _jpeg(13));

    expect(back.takenAt, dec18);
    final restarted = await open().list();
    expect(restarted.map((p) => (p.day, p.angle)), [
      (DateTime(2026, 12, 18), PhotoAngle.front),
      (DateTime(2026, 12, 18), PhotoAngle.back),
    ]);
  });

  test('o salvare întreruptă înainte de ștergerea pozei vechi se curăță la listare', () async {
    // Două depozite pe același folder: al doilea nu știe de poza primului, ca după o
    // salvare întreruptă între scrierea pozei noi și ștergerea celei vechi.
    final first = open();
    final second = open();
    await second.list();
    await first.save(angle: PhotoAngle.front, takenAt: dec1, image: _jpeg(8));
    final newer = await second.save(angle: PhotoAngle.front, takenAt: dec4, image: _jpeg(9));
    expect(filesOnDisk(), hasLength(2));

    expect(await open().list(), [newer]);
    expect(filesOnDisk(), hasLength(1));
  });

  test('fișierele temporare rămase de la o scriere întreruptă sunt șterse', () async {
    await open().save(angle: PhotoAngle.front, takenAt: dec18, image: _jpeg(10));
    File('${dir.path}${Platform.pathSeparator}0123.fph.tmp').writeAsBytesSync([1, 2, 3]);

    expect(await open().list(), hasLength(1));
    expect(filesOnDisk().map((f) => f.path), everyElement(endsWith('.fph')));
  });

  test('cu altă cheie pozele sunt sărite, fără să se strice aplicația', () async {
    final repo = open();
    final photo = await repo.save(angle: PhotoAngle.front, takenAt: dec18, image: _jpeg(11));
    final wrong = InMemoryPhotoKeyStore(await PhotoFileCodec().newKey());

    expect(await open(store: wrong).list(), isEmpty);
    expect(await open(store: wrong).read(photo), isNull);
    expect(issues, isNotEmpty);
    expect(filesOnDisk(), hasLength(1), reason: 'fișierul rămâne: poate fi deschis cu cheia bună');
    expect(await open().list(), [photo]);
  });

  test('fără cheie (seiful golit) pozele sunt sărite', () async {
    final photo = await open().save(angle: PhotoAngle.front, takenAt: dec18, image: _jpeg(12));
    expect(await open(store: InMemoryPhotoKeyStore()).list(), isEmpty);
    expect(await open(store: InMemoryPhotoKeyStore()).read(photo), isNull);
  });

  test('un fișier stricat e sărit, celelalte poze se văd normal', () async {
    final repo = open();
    final front = await repo.save(angle: PhotoAngle.front, takenAt: dec18, image: _jpeg(13));
    final side = await repo.save(angle: PhotoAngle.side, takenAt: dec18, image: _jpeg(14));
    final back = await repo.save(angle: PhotoAngle.back, takenAt: dec18, image: _jpeg(15));
    File path(BodyPhoto p) => File('${dir.path}${Platform.pathSeparator}${p.id}.fph');

    // Metadate stricate, imagine stricată, fișier tăiat și un fișier care nu e poză.
    final sideBytes = path(side).readAsBytesSync()..[12] ^= 0xFF;
    path(side).writeAsBytesSync(sideBytes);
    final backBytes = path(back).readAsBytesSync();
    path(back).writeAsBytesSync(backBytes..[backBytes.length - 5] ^= 0xFF);
    File('${dir.path}${Platform.pathSeparator}cut.fph').writeAsBytesSync(path(front).readAsBytesSync().sublist(0, 30));
    File('${dir.path}${Platform.pathSeparator}junk.fph').writeAsStringSync('nu sunt o poză');

    final restarted = open();
    final photos = await restarted.list();
    // Imaginea stricată se vede abia la deschidere: metadatele ei sunt bune.
    expect(photos, [front, back]);
    expect(await restarted.read(front), isNotNull);
    expect(await restarted.read(back), isNull);
    expect(issues, containsAll(['${side.id}.fph', 'cut.fph', 'junk.fph', '${back.id}.fph']));
  });

  test('o poză al cărei fișier a dispărut se citește ca lipsă', () async {
    final repo = open();
    final photo = await repo.save(angle: PhotoAngle.front, takenAt: dec18, image: _jpeg(16));
    File('${dir.path}${Platform.pathSeparator}${photo.id}.fph').deleteSync();
    expect(await repo.read(photo), isNull);
  });

  test('cheia se creează abia la prima poză salvată, o singură dată', () async {
    final repo = open();
    expect(await repo.list(), isEmpty);
    expect(keys.key, isNull, reason: 'listarea fără poze nu creează cheia');

    await repo.save(angle: PhotoAngle.front, takenAt: dec18, image: _jpeg(17));
    final key = keys.key;
    expect(key, isNotNull);
    await repo.save(angle: PhotoAngle.side, takenAt: dec18, image: _jpeg(18));
    expect(identical(keys.key, key), isTrue);
  });

  test('salvările simultane se fac pe rând, fără să se piardă vreuna', () async {
    final repo = open();
    await Future.wait([
      for (final angle in PhotoAngle.values) repo.save(angle: angle, takenAt: dec18, image: _jpeg(angle.index)),
    ]);
    expect((await open().list()).map((p) => p.angle), PhotoAngle.values);
  });

  test('dacă seiful nu poate fi citit, nu se creează altă cheie și nu se scrie nimic', () async {
    final broken = _BrokenKeyStore();
    final repo = open(store: broken);
    await expectLater(
      repo.save(angle: PhotoAngle.front, takenAt: dec18, image: _jpeg(19)),
      throwsA(isA<PhotoKeyUnavailableException>()),
    );
    expect(broken.creates, 0);
    expect(filesOnDisk(), isEmpty);
  });

  test('ștergerea tuturor pozelor golește folderul și uită cheia', () async {
    final repo = open();
    await repo.save(angle: PhotoAngle.front, takenAt: dec18, image: _jpeg(20));
    await repo.deleteAll();

    expect(dir.existsSync(), isFalse);
    expect(keys.key, isNull);
    expect(await repo.list(), isEmpty);
    expect(await open().list(), isEmpty);

    // După ștergere se poate începe din nou, cu o cheie nouă.
    await repo.save(angle: PhotoAngle.front, takenAt: dec18, image: _jpeg(21));
    expect(await open().list(), hasLength(1));
  });

  test('depozitul din memorie respectă aceleași reguli ale sesiunilor', () async {
    final repo = InMemoryPhotoRepository();
    await repo.save(angle: PhotoAngle.front, takenAt: dec1, image: _jpeg(22));
    await repo.save(angle: PhotoAngle.back, takenAt: dec1, image: _jpeg(24));
    final newer = await repo.save(angle: PhotoAngle.front, takenAt: dec4, image: _jpeg(23));
    expect(await repo.list(), [newer]);
    final later = await repo.save(angle: PhotoAngle.front, takenAt: dec18, image: _jpeg(25));
    expect(await repo.list(), [newer, later]);
    await repo.deleteAll();
    expect(await repo.list(), isEmpty);
  });
}
