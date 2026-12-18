import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:path_provider/path_provider.dart';

import '../core/storage/json_document_store.dart';
import '../features/plan/data/plan_repository.dart';
import '../features/plan/data/saved_plan_codec.dart';
import '../features/plan/presentation/saved_plan_controller.dart';

/// Datele salvate local, câte un document JSON în `<Application Support>/data/`.
class AppStorage {
  AppStorage(this.directory);

  final Directory directory;

  static Future<AppStorage> open() async {
    final base = await getApplicationSupportDirectory();
    return AppStorage(Directory('${base.path}${Platform.pathSeparator}data'));
  }

  late final JsonDocumentStore plan = _store('plan', SavedPlanCodec.schemaVersion);

  JsonDocumentStore _store(String name, int schemaVersion, [Map<int, JsonMigration> migrations = const {}]) =>
      JsonDocumentStore(
        directory: directory,
        name: name,
        schemaVersion: schemaVersion,
        migrations: migrations,
        onIssue: _report,
      );

  static void _report(StoreReadIssue issue) => debugPrint('Forma: $issue');

  /// Citește datele salvate și întoarce ce trebuie înlocuit în `ProviderScope`.
  Future<List<Override>> load() async {
    final planRepository = JsonPlanRepository(plan);
    final savedPlan = await planRepository.load();
    return [
      planRepositoryProvider.overrideWithValue(planRepository),
      initialSavedPlanProvider.overrideWithValue(savedPlan),
    ];
  }
}
