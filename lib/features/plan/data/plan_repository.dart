import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/json_document_store.dart';
import '../domain/saved_plan.dart';
import 'saved_plan_codec.dart';

/// Planul salvat al utilizatorului. Backend-ul vine mai târziu.
abstract interface class PlanRepository {
  /// `null` dacă nu există un plan salvat (sau documentul era stricat).
  Future<SavedPlan?> load();
  Future<void> save(SavedPlan plan);
  Future<void> clear();
}

/// Ține planul doar în memorie, cât rulează aplicația (teste).
class InMemoryPlanRepository implements PlanRepository {
  InMemoryPlanRepository([this._plan]);

  SavedPlan? _plan;

  @override
  Future<SavedPlan?> load() async => _plan;

  @override
  Future<void> save(SavedPlan plan) async => _plan = plan;

  @override
  Future<void> clear() async => _plan = null;
}

/// Planul în `plan.json`, în folderul aplicației.
class JsonPlanRepository implements PlanRepository {
  JsonPlanRepository(this.store);

  final JsonDocumentStore store;

  @override
  Future<SavedPlan?> load() => store.read(SavedPlanCodec.decode);

  @override
  Future<void> save(SavedPlan plan) => store.write(SavedPlanCodec.encode(plan));

  @override
  Future<void> clear() => store.delete();
}

final planRepositoryProvider = Provider<PlanRepository>((ref) => InMemoryPlanRepository());
