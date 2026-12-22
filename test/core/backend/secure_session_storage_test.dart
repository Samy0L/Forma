import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/backend/secure_session_storage.dart';

/// Un seif care nu poate fi citit (Keystore stricat, telefon blocat la pornire).
class BrokenSecretStore implements SecretStore {
  @override
  Future<String?> read(String key) async => throw StateError('seif blocat');

  @override
  Future<void> write(String key, String value) async => throw StateError('seif blocat');

  @override
  Future<void> delete(String key) async => throw StateError('seif blocat');
}

void main() {
  test('sesiunea se salvează, se citește și se șterge din seif', () async {
    final store = InMemorySecretStore();
    final sessions = SecureSessionStorage(store);
    await sessions.initialize();
    expect(await sessions.hasAccessToken(), isFalse);

    await sessions.persistSession('{"access_token":"t"}');
    expect(store.values[SecureSessionStorage.key], '{"access_token":"t"}');
    expect(await sessions.hasAccessToken(), isTrue);
    expect(await sessions.accessToken(), '{"access_token":"t"}');

    await sessions.removePersistedSession();
    expect(await sessions.hasAccessToken(), isFalse);
    expect(store.values, isEmpty);
  });

  test('un seif ilizibil înseamnă fără sesiune, nu o pornire blocată', () async {
    final sessions = SecureSessionStorage(BrokenSecretStore());
    expect(await sessions.hasAccessToken(), isFalse);
    expect(await sessions.accessToken(), isNull);
    await sessions.removePersistedSession();
  });

  test('codul PKCE stă în seif, separat de sesiune', () async {
    final store = InMemorySecretStore();
    final pkce = SecurePkceStorage(store);
    await pkce.setItem(key: 'verifier', value: 'abc');
    expect(store.values, {'${SecurePkceStorage.prefix}verifier': 'abc'});
    expect(await pkce.getItem(key: 'verifier'), 'abc');
    await pkce.removeItem(key: 'verifier');
    expect(await pkce.getItem(key: 'verifier'), isNull);
  });
}
