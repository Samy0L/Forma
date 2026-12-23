import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/storage/json_document_store.dart';
import 'package:forma/features/sync/data/health_sync_owner_repository.dart';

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
}
