import 'dart:async';
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/photos/data/photo_key_store.dart';

/// Keychain / Keystore în memorie; poate fi „blocat” ca să arunce la citire.
class _FakeSecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> values = {};
  bool failReads = false;
  int writes = 0;

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (failReads) throw StateError('Keystore indisponibil');
    return values[key];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    writes++;
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => values.remove(key);
}

Future<SecretKey> _newKey() => AesGcm.with256bits().newSecretKey();

void main() {
  late _FakeSecureStorage storage;

  setUp(() => storage = _FakeSecureStorage());

  test('fără cheie salvată: read întoarce null și nu creează nimic', () async {
    expect(await SecurePhotoKeyStore(storage).read(), isNull);
    expect(storage.writes, 0);
  });

  test('obtain creează cheia o singură dată și o găsește după repornire', () async {
    final store = SecurePhotoKeyStore(storage);
    final first = await store.obtain(_newKey);
    final again = await store.obtain(() => fail('cheia există deja'));
    expect(await again.extractBytes(), await first.extractBytes());
    expect(storage.writes, 1);
    expect(base64Decode(storage.values.values.single), hasLength(32));

    final restarted = await SecurePhotoKeyStore(storage).read();
    expect(await restarted!.extractBytes(), await first.extractBytes());
  });

  test('două cereri simultane primesc aceeași cheie', () async {
    final store = SecurePhotoKeyStore(storage);
    final gate = Completer<void>();
    Future<SecretKey> slowKey() async {
      await gate.future;
      return _newKey();
    }

    final a = store.obtain(slowKey);
    final b = store.obtain(slowKey);
    gate.complete();
    expect(await (await a).extractBytes(), await (await b).extractBytes());
    expect(storage.writes, 1);
  });

  test('seiful blocat: eroare, fără o cheie nouă care ar face pozele ilizibile', () async {
    final store = SecurePhotoKeyStore(storage);
    final original = await store.obtain(_newKey);
    final saved = Map.of(storage.values);
    storage.failReads = true;

    final restarted = SecurePhotoKeyStore(storage);
    await expectLater(restarted.read(), throwsA(isA<PhotoKeyUnavailableException>()));
    await expectLater(
      restarted.obtain(() => fail('nu se creează altă cheie')),
      throwsA(isA<PhotoKeyUnavailableException>()),
    );
    expect(storage.values, saved);

    storage.failReads = false;
    expect(await (await SecurePhotoKeyStore(storage).read())!.extractBytes(), await original.extractBytes());
  });

  test('o valoare stricată în seif e o eroare, nu o cheie nouă', () async {
    storage.values['forma.photos.key.v1'] = base64Encode([1, 2, 3]);
    final store = SecurePhotoKeyStore(storage);
    await expectLater(store.read(), throwsA(isA<PhotoKeyUnavailableException>()));
    storage.values['forma.photos.key.v1'] = 'nu e base64 !!';
    await expectLater(SecurePhotoKeyStore(storage).read(), throwsA(isA<PhotoKeyUnavailableException>()));
    expect(storage.writes, 0);
  });

  test('delete uită cheia; următoarea poză primește o cheie nouă', () async {
    final store = SecurePhotoKeyStore(storage);
    final old = await store.obtain(_newKey);
    await store.delete();
    expect(await store.read(), isNull);
    expect(storage.values, isEmpty);
    final fresh = await store.obtain(_newKey);
    expect(await fresh.extractBytes(), isNot(await old.extractBytes()));
  });
}
