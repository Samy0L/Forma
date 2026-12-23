import 'package:forma/features/sync/data/health_sync_repository.dart';
import 'package:forma/features/sync/domain/health_sync.dart';

/// Copia din cont în memorie, pentru testele sincronizării.
class FakeHealthSyncRepository implements HealthSyncRepository {
  final Map<String, RemoteDocument> documents = {};
  final Map<String, RemoteWorkout> workouts = {};
  final Map<String, String> hashes = {};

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
}
