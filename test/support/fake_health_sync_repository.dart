import 'package:forma/features/sync/data/health_sync_repository.dart';
import 'package:forma/features/sync/domain/health_sync.dart';
import 'package:forma/features/sync/domain/nutrition_sync.dart';

/// Copia din cont în memorie, pentru testele sincronizării.
class FakeHealthSyncRepository implements HealthSyncRepository {
  final Map<String, RemoteDocument> documents = {};
  final Map<String, RemoteWorkout> workouts = {};
  final Map<String, String> hashes = {};
  final Map<String, RemoteDocument> nutritionDays = {};
  final Map<String, String> nutritionHashes = {};

  /// `false`: un server fără tabela de nutriție.
  bool hasNutrition = true;

  /// Când s-au șters datele de nutriție din cont.
  DateTime? nutritionDeletedAt;

  /// Ora serverului la ștergere.
  DateTime Function() serverNow = DateTime.now;

  /// Următoarea cerere pentru nutriție eșuează.
  bool failNutrition = false;

  /// Rulează înainte ca zilele cerute să ajungă pe telefon.
  Future<void> Function()? whileFetchingDays;

  /// Ce s-a cerut, în ordine.
  final List<String> calls = [];

  /// Următoarea cerere eșuează.
  bool failNext = false;

  void _maybeFail() {
    if (!failNext) return;
    failNext = false;
    throw StateError('server indisponibil');
  }

  @override
  Future<RemoteSnapshot> fetch() async {
    calls.add('fetch');
    _maybeFail();
    return RemoteSnapshot(
      plan: documents[HealthDocumentKind.plan],
      schedule: documents[HealthDocumentKind.schedule],
      workoutHashes: Map.of(hashes),
    );
  }

  @override
  Future<List<RemoteWorkout>> fetchWorkouts(List<String> ids) async {
    calls.add('fetchWorkouts:${ids.length}');
    _maybeFail();
    return [for (final id in ids) ?workouts[id]];
  }

  @override
  Future<void> putDocument(String kind, int schemaVersion, JsonObject payload) async {
    calls.add('put:$kind');
    _maybeFail();
    documents[kind] = RemoteDocument(schemaVersion: schemaVersion, payload: payload);
  }

  @override
  Future<void> putWorkouts(int schemaVersion, List<WorkoutUpload> uploads) async {
    calls.add('putWorkouts:${uploads.length}');
    _maybeFail();
    for (final u in uploads) {
      workouts[u.log.id] = RemoteWorkout(id: u.log.id, schemaVersion: schemaVersion, payload: u.payload);
      hashes[u.log.id] = u.hash;
    }
  }

  // Citirea amprentelor de nutriție nu intră în [calls]: se face la fiecare sincronizare, după `fetch`.
  @override
  Future<RemoteNutrition?> fetchNutrition() async {
    if (failNutrition) {
      failNutrition = false;
      throw StateError('server indisponibil');
    }
    if (!hasNutrition) return null;
    return RemoteNutrition(
      settings: documents[HealthDocumentKind.nutrition],
      dayHashes: Map.of(nutritionHashes),
      deletedAt: nutritionDeletedAt,
    );
  }

  @override
  Future<Map<String, RemoteDocument>> fetchNutritionDays(List<String> days) async {
    calls.add('fetchNutritionDays:${days.join(',')}');
    final result = {for (final day in days) day: ?nutritionDays[day]};
    await whileFetchingDays?.call();
    return result;
  }

  @override
  Future<void> putNutritionDays(int schemaVersion, List<NutritionDayUpload> days) async {
    calls.add('putNutritionDays:${days.map((d) => d.day).join(',')}');
    for (final d in days) {
      nutritionDays[d.day] = RemoteDocument(schemaVersion: schemaVersion, payload: d.payload);
      nutritionHashes[d.day] = d.hash;
    }
  }

  @override
  Future<DateTime?> deleteNutrition() async {
    calls.add('deleteNutrition');
    if (failNutrition) {
      failNutrition = false;
      throw StateError('server indisponibil');
    }
    if (!hasNutrition) return null;
    documents.remove(HealthDocumentKind.nutrition);
    nutritionDays.clear();
    nutritionHashes.clear();
    return nutritionDeletedAt = serverNow();
  }
}
