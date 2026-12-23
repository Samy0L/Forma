import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/json_document_store.dart';

/// Contul cu care s-au sincronizat datele de pe acest telefon. Datele unui cont nu ajung în
/// alt cont, chiar dacă pe telefon intră altcineva.
abstract interface class HealthSyncOwnerRepository {
  Future<String?> load();
  Future<void> save(String userId);
  Future<void> clear();
}

class InMemoryHealthSyncOwnerRepository implements HealthSyncOwnerRepository {
  InMemoryHealthSyncOwnerRepository([this._userId]);

  String? _userId;

  @override
  Future<String?> load() async => _userId;

  @override
  Future<void> save(String userId) async => _userId = userId;

  @override
  Future<void> clear() async => _userId = null;
}

/// În `sync.json`: `{"userId": "…"}`.
class JsonHealthSyncOwnerRepository implements HealthSyncOwnerRepository {
  JsonHealthSyncOwnerRepository(this.store);

  static const int schemaVersion = 1;

  final JsonDocumentStore store;

  @override
  Future<String?> load() async => (await store.read<JsonMap>((data) => data))?['userId'] as String?;

  @override
  Future<void> save(String userId) => store.write({'userId': userId});

  @override
  Future<void> clear() => store.delete();
}

final healthSyncOwnerRepositoryProvider = Provider<HealthSyncOwnerRepository>(
  (ref) => InMemoryHealthSyncOwnerRepository(),
);
