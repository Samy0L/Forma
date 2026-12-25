import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/backend/backend.dart';
import '../../../core/storage/json_document_store.dart';
import '../../plan/data/saved_plan_codec.dart';
import '../../plan/data/schedule_changes_codec.dart';
import '../../plan/domain/saved_plan.dart';
import '../../plan/domain/week_schedule.dart';
import '../../workout/data/workout_history_codec.dart';
import '../../workout/domain/workout_log.dart';
import '../domain/health_sync.dart';

/// Un antrenament din cont, cu conținutul lui.
class RemoteWorkout {
  const RemoteWorkout({required this.id, required this.schemaVersion, required this.payload});

  final String id;
  final int schemaVersion;
  final JsonObject payload;
}

/// Copia din cont a datelor de antrenament (tabelele `health_documents` și `workouts`).
/// Serverul primește și dă date doar cât consimțământul pentru sănătate e în vigoare.
abstract interface class HealthSyncRepository {
  Future<RemoteSnapshot> fetch();
  Future<List<RemoteWorkout>> fetchWorkouts(List<String> ids);
  Future<void> putDocument(String kind, int schemaVersion, JsonObject payload);
  Future<void> putWorkouts(int schemaVersion, List<WorkoutUpload> workouts);
}

/// Documentele din `health_documents`.
abstract final class HealthDocumentKind {
  static const String plan = 'plan';
  static const String schedule = 'schedule';
}

class SupabaseHealthSyncRepository implements HealthSyncRepository {
  SupabaseHealthSyncRepository(this._client);

  final SupabaseClient _client;

  /// Câte rânduri pleacă într-o cerere.
  static const int _batch = 50;

  String get _userId {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('fără cont');
    return user.id;
  }

  @override
  Future<RemoteSnapshot> fetch() async {
    final documents = await _client.from('health_documents').select('kind, schema_version, payload, updated_at');
    final workouts = await _client.from('workouts').select('id, payload_hash');
    RemoteDocument? document(String kind) {
      for (final row in documents) {
        if (row['kind'] == kind) {
          final updatedAt = row['updated_at'];
          return RemoteDocument(
            schemaVersion: row['schema_version'] as int,
            payload: Map<String, Object?>.from(row['payload'] as Map),
            updatedAt: updatedAt is String ? DateTime.tryParse(updatedAt)?.toLocal() : null,
          );
        }
      }
      return null;
    }

    return RemoteSnapshot(
      plan: document(HealthDocumentKind.plan),
      schedule: document(HealthDocumentKind.schedule),
      workoutHashes: {for (final row in workouts) row['id'] as String: row['payload_hash'] as String},
    );
  }

  @override
  Future<List<RemoteWorkout>> fetchWorkouts(List<String> ids) async {
    final result = <RemoteWorkout>[];
    for (var i = 0; i < ids.length; i += _batch) {
      final chunk = ids.sublist(i, i + _batch > ids.length ? ids.length : i + _batch);
      final rows = await _client.from('workouts').select('id, schema_version, payload').inFilter('id', chunk);
      for (final row in rows) {
        result.add(
          RemoteWorkout(
            id: row['id'] as String,
            schemaVersion: row['schema_version'] as int,
            payload: Map<String, Object?>.from(row['payload'] as Map),
          ),
        );
      }
    }
    return result;
  }

  @override
  Future<void> putDocument(String kind, int schemaVersion, JsonObject payload) =>
      _client.from('health_documents').upsert({
        'user_id': _userId,
        'kind': kind,
        'schema_version': schemaVersion,
        'payload': payload,
      }, onConflict: 'user_id,kind');

  @override
  Future<void> putWorkouts(int schemaVersion, List<WorkoutUpload> workouts) async {
    final userId = _userId;
    for (var i = 0; i < workouts.length; i += _batch) {
      final chunk = workouts.sublist(i, i + _batch > workouts.length ? workouts.length : i + _batch);
      await _client.from('workouts').upsert([
        for (final w in chunk)
          {
            'user_id': userId,
            'id': w.log.id,
            'schema_version': schemaVersion,
            'payload': w.payload,
            'payload_hash': w.hash,
            'started_at': w.log.startedAt.toUtc().toIso8601String(),
          },
      ], onConflict: 'user_id,id');
    }
  }
}

/// Codecurile fișierelor de pe telefon, folosite și pentru copia din cont. Un document scris de
/// o versiune mai nouă a aplicației (sau stricat) nu se citește.
class AppHealthCodecs implements HealthCodecs {
  const AppHealthCodecs();

  @override
  int get planVersion => SavedPlanCodec.schemaVersion;

  @override
  int get scheduleVersion => ScheduleChangesCodec.schemaVersion;

  @override
  int get workoutVersion => WorkoutHistoryCodec.schemaVersion;

  @override
  JsonObject encodePlan(SavedPlan plan) => SavedPlanCodec.encode(plan);

  @override
  SavedPlan? decodePlan(RemoteDocument document) =>
      _decode(document, SavedPlanCodec.schemaVersion, SavedPlanCodec.migrations, SavedPlanCodec.decode);

  @override
  JsonObject encodeSchedule(ScheduleChanges changes) => ScheduleChangesCodec.encode(changes);

  @override
  ScheduleChanges? decodeSchedule(RemoteDocument document) =>
      _decode(document, ScheduleChangesCodec.schemaVersion, const {}, ScheduleChangesCodec.decode);

  @override
  JsonObject encodeWorkout(WorkoutLog log) => WorkoutHistoryCodec.encodeWorkout(log);

  WorkoutLog? decodeWorkout(RemoteWorkout workout) => _decode(
    RemoteDocument(schemaVersion: workout.schemaVersion, payload: workout.payload),
    WorkoutHistoryCodec.schemaVersion,
    const {},
    WorkoutHistoryCodec.decodeWorkout,
  );

  static T? _decode<T>(
    RemoteDocument document,
    int current,
    Map<int, JsonMigration> migrations,
    T Function(JsonMap) decode,
  ) {
    if (document.schemaVersion < 1 || document.schemaVersion > current) return null;
    try {
      var data = document.payload;
      for (var v = document.schemaVersion; v < current; v++) {
        final migration = migrations[v];
        if (migration == null) return null;
        data = migration(data);
      }
      return decode(data);
    } on Object {
      return null;
    }
  }
}

/// `null` când aplicația merge fără server.
final healthSyncRepositoryProvider = Provider<HealthSyncRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? null : SupabaseHealthSyncRepository(client);
});
