import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/json_document_store.dart';
import '../../../core/storage/json_read.dart';
import '../domain/health_sync.dart';
import '../domain/nutrition_sync.dart';

/// Contul cu care s-au sincronizat datele de pe acest telefon. Datele unui cont nu ajung în
/// alt cont, chiar dacă pe telefon intră altcineva. Tot aici: [SyncBase], amprentele planului și
/// ale programului din cont la ultima sincronizare, și [NutritionSyncBase] (ale acestui cont).
abstract interface class HealthSyncOwnerRepository {
  Future<String?> load();

  /// Alt cont decât cel ținut minte: amprentele vechi se uită.
  Future<void> save(String userId);
  Future<void> clear();

  Future<SyncBase> loadBase();
  Future<void> saveBase(SyncBase base);

  Future<NutritionSyncBase> loadNutritionBase();
  Future<void> saveNutritionBase(NutritionSyncBase base);
}

class InMemoryHealthSyncOwnerRepository implements HealthSyncOwnerRepository {
  InMemoryHealthSyncOwnerRepository([this._userId, this._base = SyncBase.none, this._nutrition = NutritionSyncBase.none]);

  String? _userId;
  SyncBase _base;
  NutritionSyncBase _nutrition;

  @override
  Future<String?> load() async => _userId;

  @override
  Future<void> save(String userId) async {
    if (userId != _userId) {
      _base = SyncBase.none;
      _nutrition = NutritionSyncBase.none;
    }
    _userId = userId;
  }

  @override
  Future<void> clear() async {
    _userId = null;
    _base = SyncBase.none;
    _nutrition = NutritionSyncBase.none;
  }

  @override
  Future<SyncBase> loadBase() async => _base;

  @override
  Future<void> saveBase(SyncBase base) async => _base = base;

  @override
  Future<NutritionSyncBase> loadNutritionBase() async => _nutrition;

  @override
  Future<void> saveNutritionBase(NutritionSyncBase base) async => _nutrition = base;
}

/// În `sync.json`: `{"userId": "…", "base": {"plan": "…", "schedule": "…"}, "nutrition": {"deletedAt": "…"}}`.
/// `base` lipsește în fișierele scrise înainte de Etapa 12 (atunci se compară ca la prima sincronizare);
/// `nutrition`, până la prima sincronizare a nutriției.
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
      ...?data,
      'base': {'plan': ?base.plan, 'schedule': ?base.schedule},
    });
  }

  @override
  Future<NutritionSyncBase> loadNutritionBase() async {
    final nutrition = (await _read())?['nutrition'];
    if (nutrition is! Map) return NutritionSyncBase.none;
    final deletedAt = nutrition['deletedAt'];
    return NutritionSyncBase(synced: true, deletedAt: deletedAt is String ? DateTime.tryParse(deletedAt) : null);
  }

  @override
  Future<void> saveNutritionBase(NutritionSyncBase base) async {
    final data = await _read();
    if (data?['userId'] is! String) return;
    final deletedAt = base.deletedAt;
    await store.write({
      ...?data,
      'nutrition': base.synced ? {'deletedAt': ?(deletedAt == null ? null : formatInstant(deletedAt))} : null,
    });
  }
}

final healthSyncOwnerRepositoryProvider = Provider<HealthSyncOwnerRepository>(
  (ref) => InMemoryHealthSyncOwnerRepository(),
);
