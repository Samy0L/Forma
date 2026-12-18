import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:path_provider/path_provider.dart';

import '../core/storage/json_document_store.dart';
import '../features/plan/data/plan_repository.dart';
import '../features/plan/data/saved_plan_codec.dart';
import '../features/plan/presentation/saved_plan_controller.dart';
import '../features/workout/data/workout_history_codec.dart';
import '../features/workout/data/workout_history_repository.dart';
import '../features/workout/domain/workout_log.dart';
import '../features/workout/presentation/workout_history_controller.dart';
import 'data_loss_notice.dart';

/// Datele salvate local, câte un document JSON în `<Application Support>/data/`.
class AppStorage {
  AppStorage(this.directory);

  final Directory directory;

  /// Documentele care n-au putut fi citite de la pornire (copiile lor sunt păstrate).
  final List<StoreReadIssue> issues = [];

  static Future<AppStorage> open() async {
    final base = await getApplicationSupportDirectory();
    return AppStorage(Directory('${base.path}${Platform.pathSeparator}data'));
  }

  late final JsonDocumentStore plan = _store('plan', SavedPlanCodec.schemaVersion, SavedPlanCodec.migrations);
  late final JsonDocumentStore history = _store('history', WorkoutHistoryCodec.schemaVersion);

  JsonDocumentStore _store(String name, int schemaVersion, [Map<int, JsonMigration> migrations = const {}]) =>
      JsonDocumentStore(
        directory: directory,
        name: name,
        schemaVersion: schemaVersion,
        migrations: migrations,
        onIssue: _report,
      );

  void _report(StoreReadIssue issue) {
    issues.add(issue);
    debugPrint('Forma: $issue');
  }

  /// Citește datele salvate și întoarce ce trebuie înlocuit în `ProviderScope`.
  Future<List<Override>> load() async {
    final planRepository = JsonPlanRepository(plan);
    final historyRepository = JsonWorkoutHistoryRepository(history);
    final savedPlan = await planRepository.load();
    final savedHistory = await historyRepository.load();
    return [
      planRepositoryProvider.overrideWithValue(planRepository),
      initialSavedPlanProvider.overrideWithValue(savedPlan),
      workoutHistoryRepositoryProvider.overrideWithValue(historyRepository),
      initialWorkoutHistoryProvider.overrideWithValue(savedHistory ?? WorkoutHistory.empty),
      // Un document era stricat: mesajul despre datele pierdute apare o dată (pe Bun venit
      // dacă s-a pierdut planul, altfel pe Azi).
      initialDataLossProvider.overrideWithValue(issues.isNotEmpty),
    ];
  }
}
