import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../../../core/storage/json_read.dart';
import '../../onboarding/domain/onboarding_answers.dart' show PhotoAngle;
import '../domain/body_photo.dart';
import 'photo_file_codec.dart';
import 'photo_key_store.dart';

/// Pozele private ale corpului.
abstract interface class PhotoRepository {
  /// Pozele salvate (cea mai nouă pentru fiecare lună și unghi), după lună și unghi.
  /// Cele care nu pot fi citite sunt sărite.
  Future<List<BodyPhoto>> list();

  /// Imaginea unei poze; `null` dacă fișierul lipsește sau e stricat.
  Future<Uint8List?> read(BodyPhoto photo);

  /// Salvează [image] (deja pregătită: micșorată, fără EXIF). Înlocuiește ce acoperă poza nouă
  /// după regulile sesiunilor ([BodyPhotos]): poza aceluiași unghi din aceeași zi sau sesiunea
  /// precedentă, dacă a fost cu mai puțin de 7 zile în urmă.
  Future<BodyPhoto> save({required PhotoAngle angle, required DateTime takenAt, required Uint8List image});

  /// Șterge toate pozele și cheia lor.
  Future<void> deleteAll();
}

/// Pozele doar în memorie (teste).
class InMemoryPhotoRepository implements PhotoRepository {
  final Map<BodyPhoto, Uint8List> _photos = {};
  int _next = 0;

  @override
  Future<List<BodyPhoto>> list() async => BodyPhotos.latest(_photos.keys);

  @override
  Future<Uint8List?> read(BodyPhoto photo) async => _photos[photo];

  @override
  Future<BodyPhoto> save({required PhotoAngle angle, required DateTime takenAt, required Uint8List image}) async {
    final photo = BodyPhoto(id: 'p${_next++}', angle: angle, takenAt: BodyPhotos.saveTime(_photos.keys, takenAt));
    _photos[photo] = image;
    BodyPhotos.replaced(_photos.keys).forEach(_photos.remove);
    return photo;
  }

  @override
  Future<void> deleteAll() async => _photos.clear();
}

/// Pozele criptate pe disc (DESIGN.md §6): câte un fișier `<id>.fph` în [directory]
/// (vezi [PhotoFileCodec]), cu numele aleator; unghiul și data sunt și ele criptate.
///
/// - **Scriere atomică**: fișierul se scrie ca `<id>.fph.tmp` și apoi se redenumește.
/// - **Fișiere stricate** (sau criptate cu altă cheie): sunt sărite, [onIssue] e anunțat, iar
///   restul pozelor se văd normal.
/// - **Sesiuni foto** ([BodyPhotos]): poza nouă înlocuiește ce acoperă (același unghi în aceeași
///   zi, sau toată sesiunea precedentă dacă a fost cu mai puțin de 7 zile în urmă). Dacă salvarea
///   a fost întreruptă înainte de ștergerea celor vechi, curățarea se face la următoarea listare.
///
/// Operațiile se execută pe rând, în ordinea apelurilor.
class EncryptedPhotoRepository implements PhotoRepository {
  EncryptedPhotoRepository({
    required this.directory,
    required this.keys,
    PhotoFileCodec? codec,
    Random? random,
    this.onIssue,
  }) : _codec = codec ?? PhotoFileCodec(),
       _random = random ?? Random.secure();

  final Directory directory;
  final PhotoKeyStore keys;
  final PhotoFileCodec _codec;
  final Random _random;
  final void Function(String file, Object error)? onIssue;

  static const String _extension = '.fph';

  /// Pozele citite (după `id`); `null` până la prima listare.
  Map<String, BodyPhoto>? _index;

  Future<void> _tail = Future<void>.value();

  @override
  Future<List<BodyPhoto>> list() => _enqueue(() async => BodyPhotos.latest((await _load()).values));

  @override
  Future<Uint8List?> read(BodyPhoto photo) => _enqueue(() async {
    final file = _file(photo.id);
    try {
      final key = await keys.read();
      if (key == null) throw const PhotoFileException('lipsește cheia');
      return await _codec.decodeImage(await file.readAsBytes(), key);
    } on PhotoKeyUnavailableException {
      rethrow;
    } on Object catch (error) {
      onIssue?.call(file.path, error);
      return null;
    }
  });

  @override
  Future<BodyPhoto> save({required PhotoAngle angle, required DateTime takenAt, required Uint8List image}) =>
      _enqueue(() async {
        final index = await _load();
        final key = await keys.obtain(_codec.newKey);
        final photo = BodyPhoto(id: _newId(), angle: angle, takenAt: BodyPhotos.saveTime(index.values, takenAt));
        final bytes = await _codec.encode(
          key: key,
          meta: {'angle': angle.name, 'takenAt': formatInstant(photo.takenAt)},
          image: image,
        );
        await directory.create(recursive: true);
        final target = _file(photo.id);
        final temp = File('${target.path}.tmp');
        try {
          await temp.writeAsBytes(bytes, flush: true);
          await temp.rename(target.path);
        } on Object {
          if (await temp.exists()) await temp.delete();
          rethrow;
        }
        // Abia acum, cu poza nouă pe disc, le ștergem pe cele înlocuite.
        index[photo.id] = photo;
        for (final old in BodyPhotos.replaced(index.values)) {
          await _deleteFile(old.id);
          index.remove(old.id);
        }
        return photo;
      });

  @override
  Future<void> deleteAll() => _enqueue(() async {
    if (await directory.exists()) await directory.delete(recursive: true);
    _index = {};
    await keys.delete();
  });

  /// Citește metadatele tuturor fișierelor (o singură dată) și face curățenie: fișiere temporare
  /// rămase de la o scriere întreruptă și poze înlocuite.
  Future<Map<String, BodyPhoto>> _load() async {
    final cached = _index;
    if (cached != null) return cached;
    final found = <String, BodyPhoto>{};
    if (await directory.exists()) {
      final files = await directory.list().where((e) => e is File).cast<File>().toList();
      final photos = files.where((f) => f.path.endsWith(_extension)).toList();
      // Fără poze nu citim cheia (și nici nu o creăm).
      final key = photos.isEmpty ? null : await keys.read();
      for (final file in files.where((f) => f.path.endsWith('$_extension.tmp'))) {
        await file.delete();
      }
      for (final file in photos) {
        try {
          if (key == null) throw const PhotoFileException('lipsește cheia');
          final photo = await _readMeta(file, key);
          found[photo.id] = photo;
        } on Object catch (error) {
          onIssue?.call(file.path, error);
        }
      }
      for (final old in BodyPhotos.replaced(found.values)) {
        await _deleteFile(old.id);
        found.remove(old.id);
      }
    }
    return _index = found;
  }

  Future<BodyPhoto> _readMeta(File file, SecretKey key) async {
    final handle = await file.open();
    try {
      final header = await handle.read(PhotoFileCodec.headerLength);
      final length = _codec.metaLength(header);
      final block = await handle.read(length);
      if (block.length != length) throw const PhotoFileException('metadate tăiate');
      final meta = await _codec.decodeMeta(block, key);
      final takenAt = meta['takenAt'];
      if (takenAt is! String) throw const PhotoFileException('lipsește data');
      final name = file.uri.pathSegments.last;
      return BodyPhoto(
        id: name.substring(0, name.length - _extension.length),
        angle: parseEnum(PhotoAngle.values, meta['angle']),
        takenAt: DateTime.parse(takenAt).toLocal(),
      );
    } finally {
      await handle.close();
    }
  }

  File _file(String id) => File('${directory.path}${Platform.pathSeparator}$id$_extension');

  Future<void> _deleteFile(String id) async {
    final file = _file(id);
    if (await file.exists()) await file.delete();
  }

  /// 16 octeți aleatori, în hex.
  String _newId() => [for (var i = 0; i < 16; i++) _random.nextInt(256).toRadixString(16).padLeft(2, '0')].join();

  Future<T> _enqueue<T>(Future<T> Function() operation) {
    final result = _tail.then((_) => operation());
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}
