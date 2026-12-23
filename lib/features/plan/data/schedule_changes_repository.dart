import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/json_document_store.dart';
import '../domain/week_schedule.dart';
import 'schedule_changes_codec.dart';

/// Mutările și săriturile din program. Doar pe telefon.
abstract interface class ScheduleChangesRepository {
  /// `null` dacă nu există nimic salvat (sau documentul era stricat).
  Future<ScheduleChanges?> load();
  Future<void> save(ScheduleChanges changes);
  Future<void> clear();
}

/// Doar în memorie, cât rulează aplicația (teste).
class InMemoryScheduleChangesRepository implements ScheduleChangesRepository {
  InMemoryScheduleChangesRepository([this._changes]);

  ScheduleChanges? _changes;

  @override
  Future<ScheduleChanges?> load() async => _changes;

  @override
  Future<void> save(ScheduleChanges changes) async => _changes = changes;

  @override
  Future<void> clear() async => _changes = null;
}

/// În `schedule.json`, în folderul aplicației.
class JsonScheduleChangesRepository implements ScheduleChangesRepository {
  JsonScheduleChangesRepository(this.store);

  final JsonDocumentStore store;

  @override
  Future<ScheduleChanges?> load() => store.read(ScheduleChangesCodec.decode);

  @override
  Future<void> save(ScheduleChanges changes) => store.write(ScheduleChangesCodec.encode(changes));

  @override
  Future<void> clear() => store.delete();
}

final scheduleChangesRepositoryProvider = Provider<ScheduleChangesRepository>(
  (ref) => InMemoryScheduleChangesRepository(),
);
