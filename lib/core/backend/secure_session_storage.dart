import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show GotrueAsyncStorage, LocalStorage;

/// Un seif mic de texte (Keychain / Keystore). Interfață ca testele să nu atingă telefonul.
abstract interface class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Keychain (iOS) / Keystore (Android), doar pe acest telefon: sesiunea nu intră în backup-ul
/// iCloud și nu trece pe alt telefon (acolo te autentifici din nou).
class KeychainSecretStore implements SecretStore {
  KeychainSecretStore([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
            // Seiful e comun cu cheia pozelor private: o eroare de citire nu trebuie să-l golească
            // (implicit, flutter_secure_storage șterge tot la eroare).
            aOptions: AndroidOptions(resetOnError: false),
          );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) => _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Seif doar în memorie (teste).
class InMemorySecretStore implements SecretStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// Sesiunea de autentificare (tokenurile) în seif, nu în SharedPreferences, unde ar sta
/// necriptată (varianta implicită a supabase_flutter).
///
/// Dacă seiful nu poate fi citit, sesiunea e considerată lipsă: utilizatorul se autentifică
/// din nou, iar aplicația pornește normal.
class SecureSessionStorage extends LocalStorage {
  SecureSessionStorage(this._store);

  final SecretStore _store;

  static const String key = 'forma.auth.session.v1';

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() async => await accessToken() != null;

  @override
  Future<String?> accessToken() async {
    try {
      return await _store.read(key);
    } on Object catch (error) {
      debugPrint('Forma: sesiunea nu poate fi citită: $error');
      return null;
    }
  }

  @override
  Future<void> persistSession(String persistSessionString) => _store.write(key, persistSessionString);

  @override
  Future<void> removePersistedSession() async {
    try {
      await _store.delete(key);
    } on Object catch (error) {
      debugPrint('Forma: sesiunea nu poate fi ștearsă: $error');
    }
  }
}

/// Codul temporar al autentificării PKCE (confirmarea emailului, parola uitată), tot în seif.
class SecurePkceStorage extends GotrueAsyncStorage {
  SecurePkceStorage(this._store);

  final SecretStore _store;

  static const String prefix = 'forma.auth.pkce.';

  @override
  Future<String?> getItem({required String key}) => _store.read('$prefix$key');

  @override
  Future<void> setItem({required String key, required String value}) => _store.write('$prefix$key', value);

  @override
  Future<void> removeItem({required String key}) => _store.delete('$prefix$key');
}
