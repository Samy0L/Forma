import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/storage/json_document_store.dart';
import 'package:forma/features/sync/data/health_sync_owner_repository.dart';
import 'package:forma/features/sync/domain/health_sync.dart';
import 'package:forma/features/sync/domain/nutrition_sync.dart';

void main() {
  late Directory directory;
  setUp(() async => directory = await Directory.systemTemp.createTemp('forma_sync_'));
  tearDown(() async => directory.delete(recursive: true));

  JsonHealthSyncOwnerRepository repository() => JsonHealthSyncOwnerRepository(
    JsonDocumentStore(directory: directory, name: 'sync', schemaVersion: JsonHealthSyncOwnerRepository.schemaVersion),
  );

  test('sync.json ține minte contul și se șterge la „Resetează datele”', () async {
    expect(await repository().load(), isNull);
    await repository().save('u1');
    expect(await repository().load(), 'u1');
    await repository().clear();
    expect(await repository().load(), isNull);
  });

  test('un sync.json stricat se citește ca „niciun cont”', () async {
    await File('${directory.path}${Platform.pathSeparator}sync.json').writeAsString('{stricat');
    expect(await repository().load(), isNull);
  });

  group('amprentele de la ultima sincronizare (Etapa 12F)', () {
    test('se țin minte lângă cont și se șterg cu el', () async {
      await repository().save('u1');
      expect(await repository().loadBase(), SyncBase.none);
      await repository().saveBase(const SyncBase(plan: 'p1', schedule: 's1'));
      expect(await repository().loadBase(), const SyncBase(plan: 'p1', schedule: 's1'));
      // Același cont din nou: amprentele rămân.
      await repository().save('u1');
      expect(await repository().loadBase(), const SyncBase(plan: 'p1', schedule: 's1'));
      await repository().clear();
      expect(await repository().loadBase(), SyncBase.none);
    });

    test('alt cont: amprentele vechi se uită', () async {
      await repository().save('u1');
      await repository().saveBase(const SyncBase(plan: 'p1'));
      await repository().save('u2');
      expect(await repository().load(), 'u2');
      expect(await repository().loadBase(), SyncBase.none);
    });

    test('un sync.json de dinainte (doar contul) se citește fără amprente; fără cont nu se scriu', () async {
      await File('${directory.path}${Platform.pathSeparator}sync.json').writeAsString('{"schemaVersion":1,"data":{"userId":"u1"}}');
      expect(await repository().load(), 'u1');
      expect(await repository().loadBase(), SyncBase.none);
      await repository().clear();
      await repository().saveBase(const SyncBase(plan: 'p1'));
      expect(await repository().loadBase(), SyncBase.none);
      expect(await repository().load(), isNull);
    });

    test('nutriția: dacă s-a sincronizat și ultima ștergere, lângă amprente, doar pentru contul ei', () async {
      final base = NutritionSyncBase(synced: true, deletedAt: DateTime.utc(2026, 12, 18, 9, 30, 0, 123, 456));
      await repository().saveNutritionBase(base);
      expect(await repository().loadNutritionBase(), NutritionSyncBase.none, reason: 'fără cont nu se scrie');

      await repository().save('u1');
      await repository().saveBase(const SyncBase(plan: 'p1'));
      await repository().saveNutritionBase(const NutritionSyncBase(synced: true));
      expect(await repository().loadNutritionBase(), const NutritionSyncBase(synced: true));
      await repository().saveNutritionBase(base);
      expect(await repository().loadNutritionBase(), base);
      expect(await repository().loadBase(), const SyncBase(plan: 'p1'));
      await repository().saveBase(const SyncBase(plan: 'p2'));
      expect(await repository().loadNutritionBase(), base, reason: 'amprentele planului n-o șterg');
      expect(await repository().load(), 'u1');
      await repository().save('u2');
      expect(await repository().loadNutritionBase(), NutritionSyncBase.none);
    });

    test('în memorie: la fel', () async {
      final memory = InMemoryHealthSyncOwnerRepository('u1', const SyncBase(plan: 'p1'));
      expect(await memory.loadBase(), const SyncBase(plan: 'p1'));
      await memory.save('u2');
      expect(await memory.loadBase(), SyncBase.none);
    });
  });
}
