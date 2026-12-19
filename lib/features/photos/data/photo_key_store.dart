import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Seiful nu a putut fi citit. Nu se creează o cheie nouă: pozele existente ar deveni ilizibile.
class PhotoKeyUnavailableException implements Exception {
  const PhotoKeyUnavailableException(this.cause);

  final Object cause;

  @override
  String toString() => 'PhotoKeyUnavailableException: $cause';
}

/// Cheia AES-256 a pozelor private.
abstract interface class PhotoKeyStore {
  /// Cheia, dacă există; `null` dacă nu s-a creat încă. Aruncă [PhotoKeyUnavailableException]
  /// dacă seiful nu poate fi citit.
  Future<SecretKey?> read();

  /// Cheia existentă sau, doar dacă nu există, una nouă făcută de [create].
  Future<SecretKey> obtain(Future<SecretKey> Function() create);

  /// Uită cheia (la ștergerea tuturor pozelor): copiile vechi ale fișierelor devin ilizibile.
  Future<void> delete();
}

/// Cheia în Keychain (iOS) / Keystore (Android), doar pe acest telefon: nu intră în backup-ul
/// iCloud și nu trece pe alt telefon (DESIGN.md §6).
class SecurePhotoKeyStore implements PhotoKeyStore {
  SecurePhotoKeyStore([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
            // Implicit, o eroare de citire șterge tot seiful: am crea o cheie nouă și pozele
            // existente n-ar mai putea fi deschise. Preferăm eroarea.
            aOptions: AndroidOptions(resetOnError: false),
          );

  final FlutterSecureStorage _storage;

  static const String _name = 'forma.photos.key.v1';

  /// Cheia citită sau creată în sesiunea asta (Keychain / Keystore se citesc o singură dată).
  SecretKey? _cached;

  /// Crearea în curs sau terminată: un al doilea apel primește aceeași cheie, nu una nouă.
  Future<SecretKey>? _creating;

  @override
  Future<SecretKey?> read() async {
    if (_cached != null) return _cached;
    final String? encoded;
    try {
      encoded = await _storage.read(key: _name);
    } on Object catch (error) {
      throw PhotoKeyUnavailableException(error);
    }
    if (encoded == null) return null;
    try {
      final bytes = base64Decode(encoded);
      if (bytes.length != 32) throw const FormatException('cheia nu are 32 de octeți');
      return _cached = SecretKeyData(bytes);
    } on FormatException catch (error) {
      throw PhotoKeyUnavailableException(error);
    }
  }

  @override
  Future<SecretKey> obtain(Future<SecretKey> Function() create) async {
    final existing = await read();
    if (existing != null) return existing;
    return _creating ??= _create(create);
  }

  Future<SecretKey> _create(Future<SecretKey> Function() create) async {
    try {
      final bytes = await (await create()).extractBytes();
      try {
        await _storage.write(key: _name, value: base64Encode(bytes));
      } on Object catch (error) {
        throw PhotoKeyUnavailableException(error);
      }
      return _cached = SecretKeyData(bytes);
    } on Object {
      _creating = null;
      rethrow;
    }
  }

  @override
  Future<void> delete() async {
    _cached = null;
    _creating = null;
    await _storage.delete(key: _name);
  }
}

/// Cheia doar în memorie (teste).
class InMemoryPhotoKeyStore implements PhotoKeyStore {
  InMemoryPhotoKeyStore([this._key]);

  SecretKey? _key;

  /// Cheia curentă (teste: aceeași cheie în alt depozit sau o cheie greșită).
  SecretKey? get key => _key;

  @override
  Future<SecretKey?> read() async => _key;

  @override
  Future<SecretKey> obtain(Future<SecretKey> Function() create) async => _key ??= await create();

  @override
  Future<void> delete() async => _key = null;
}
