import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/json_document_store.dart';
import '../domain/health_sync.dart';

/// Contul cu care s-au sincronizat datele de pe acest telefon. Datele unui cont nu ajung în
/// alt cont, chiar dacă pe telefon intră altcineva. Tot aici: [SyncBase], amprentele planului și
/// ale programului din cont la ultima sincronizare (ale acestui cont).
abstract interface class HealthSyncOwnerRepository {
  Future<String?> load();

  /// Alt cont decât cel ținut minte: amprentele vechi se uită.
  Future<void> save(String userId);
  Future<void> clear();

  Future<SyncBase> loadBase();
  Future<void> saveBase(SyncBase base);
}

class InMemoryHealthSyncOwnerRepository implements HealthSyncOwnerRepository {
  InMemoryHealthSyncOwnerRepository([this._userId, this._base = SyncBase.none]);

  String? _userId;
  SyncBase _base;

  @override
  Future<String?> load() async => _userId;

  @override
  Future<void> save(String userId) async {
    if (userId != _userId) _base = SyncBase.none;
    _userId = userId;
  }

  @override
  Future<void> clear() async {
    _userId = null;
    _base = SyncBase.none;
  }

  @override
  Future<SyncBase> loadBase() async => _base;

  @override
  Future<void> saveBase(SyncBase base) async => _base = base;
}

/// În `sync.json`: `{"userId": "…", "base": {"plan": "…", "schedule": "…"}}`. `base` lipsește în
/// fișierele scrise înainte de Etapa 12 (atunci se compară ca la prima sincronizare).
class JsonHealthSyncOwnerRepository implements HealthSyncOwnerRepository {
  JsonHealthSyncOwnerRepository(this.store);

  static const int schemaVersion = 1;

  final JsonDocumentStore store;

  Future<JsonMap?> _read() => store.read<JsonMap>((data) => data);

  @override
  Future<String?> load() async => (await _read())?['userId'] as String?;

  @override
  Future<void> save(String userId) async {
    final data = await _read();
    if (data?['userId'] == userId) return;
    await store.write({'userId': userId});
  }

  @override
  Future<void> clear() => store.delete();

  @override
  Future<SyncBase> loadBase() async {
    final base = (await _read())?['base'];
    if (base is! Map) return SyncBase.none;
    final plan = base['plan'];
    final schedule = base['schedule'];
    return SyncBase(plan: plan is String ? plan : null, schedule: schedule is String ? schedule : null);
  }

  @override
  Future<void> saveBase(SyncBase base) async {
    final data = await _read();
    final userId = data?['userId'];
    // Fără cont ținut minte, amprentele n-ar avea al cui cont să fie.
    if (userId is! String) return;
    await store.write({
      'userId': userId,
      'base': {'plan': ?base.plan, 'schedule': ?base.schedule},
    });
  }
}

final healthSyncOwnerRepositoryProvider = Provider<HealthSyncOwnerRepository>(
  (ref) => InMemoryHealthSyncOwnerRepository(),
);
