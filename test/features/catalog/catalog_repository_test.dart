import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/storage/json_document_store.dart';
import 'package:forma/features/catalog/data/catalog_repository.dart';
import 'package:forma/features/plan/domain/exercise.dart';

JsonMap _response(int version, {int sets = 2}) => {
  'version': version,
  'exercises': [
    {'id': 'leg_press', 'sets': sets},
  ],
};

void main() {
  group('CatalogUpdater', () {
    test('fără nimic salvat: cere de la versiunea 0 și salvează răspunsul', () async {
      final remote = InMemoryCatalogRemote(_response(3));
      final store = InMemoryCatalogStore();
      expect(await CatalogUpdater(remote: remote, store: store).refresh(), isTrue);
      expect(remote.requests, [0]);
      expect(store.saved, _response(3));
    });

    test('cu versiunea la zi nu salvează nimic', () async {
      final remote = InMemoryCatalogRemote(_response(3));
      final store = InMemoryCatalogStore(_response(3, sets: 4));
      expect(await CatalogUpdater(remote: remote, store: store).refresh(), isFalse);
      expect(remote.requests, [3]);
      expect(store.saved, _response(3, sets: 4));
    });

    test('o versiune diferită (și mai mică, de pe alt server) înlocuiește ce era salvat', () async {
      final store = InMemoryCatalogStore(_response(9));
      await CatalogUpdater(remote: InMemoryCatalogRemote(_response(2)), store: store).refresh();
      expect(store.saved, _response(2));
    });

    test('un răspuns cu forma greșită nu se salvează', () async {
      final store = InMemoryCatalogStore(_response(1));
      final updater = CatalogUpdater(remote: InMemoryCatalogRemote({'version': 2, 'exercises': 'x'}), store: store);
      await expectLater(updater.refresh(), throwsFormatException);
      expect(store.saved, _response(1));
    });

    test('fără internet rămâne ce era salvat', () async {
      final store = InMemoryCatalogStore(_response(1));
      final updater = CatalogUpdater(remote: InMemoryCatalogRemote(_response(2), fail: true), store: store);
      await expectLater(updater.refresh(), throwsException);
      expect(store.saved, _response(1));
    });
  });

  group('corecturile salvate', () {
    late Directory dir;
    setUp(() async => dir = await Directory.systemTemp.createTemp('forma_catalog'));
    tearDown(() async => dir.delete(recursive: true));

    JsonCatalogStore store() => JsonCatalogStore(
      JsonDocumentStore(directory: dir, name: 'catalog', schemaVersion: JsonCatalogStore.schemaVersion),
    );

    test('se salvează pe disc și se citesc validate', () async {
      await store().save(_response(4));
      final corrections = await loadCorrections(store());
      expect(corrections.version, 4);
      expect(corrections.exercises[ExerciseId.legPress]!.sets, 2);
    });

    test('fără fișier sau cu un fișier stricat: catalogul din cod, iar fișierul e pus deoparte', () async {
      expect((await loadCorrections(store())).version, 0);
      await File('${dir.path}/catalog.json').writeAsString('{"schemaVersion": 1, "data": {"version": 2}}');
      expect((await loadCorrections(store())).exercises, isEmpty);
      expect(await File('${dir.path}/catalog.json').exists(), isFalse);
    });
  });
}
