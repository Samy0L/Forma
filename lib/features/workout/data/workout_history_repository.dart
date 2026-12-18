import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/json_document_store.dart';
import '../domain/workout_log.dart';
import 'workout_history_codec.dart';

/// Istoricul antrenamentelor. Backend-ul vine mai târziu.
abstract interface class WorkoutHistoryRepository {
  /// `null` dacă nu există istoric salvat (sau documentul era stricat).
  Future<WorkoutHistory?> load();
  Future<void> save(WorkoutHistory history);
  Future<void> clear();
}

/// Ține istoricul doar în memorie, cât rulează aplicația (teste).
class InMemoryWorkoutHistoryRepository implements WorkoutHistoryRepository {
  InMemoryWorkoutHistoryRepository([this._history]);

  WorkoutHistory? _history;

  @override
  Future<WorkoutHistory?> load() async => _history;

  @override
  Future<void> save(WorkoutHistory history) async => _history = history;

  @override
  Future<void> clear() async => _history = null;
}

/// Istoricul în `history.json`, în folderul aplicației.
class JsonWorkoutHistoryRepository implements WorkoutHistoryRepository {
  JsonWorkoutHistoryRepository(this.store);

  final JsonDocumentStore store;

  @override
  Future<WorkoutHistory?> load() => store.read(WorkoutHistoryCodec.decode);

  @override
  Future<void> save(WorkoutHistory history) => store.write(WorkoutHistoryCodec.encode(history));

  @override
  Future<void> clear() => store.delete();
}

final workoutHistoryRepositoryProvider = Provider<WorkoutHistoryRepository>(
  (ref) => InMemoryWorkoutHistoryRepository(),
);
