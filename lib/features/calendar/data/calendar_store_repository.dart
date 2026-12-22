import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/json_document_store.dart';
import '../domain/calendar_store.dart';
import 'calendar_store_codec.dart';

abstract interface class CalendarStoreRepository {
  Future<CalendarStore?> load();
  Future<void> save(CalendarStore store);
  Future<void> clear();
}

class InMemoryCalendarStoreRepository implements CalendarStoreRepository {
  InMemoryCalendarStoreRepository([this._store]);

  CalendarStore? _store;

  @override
  Future<CalendarStore?> load() async => _store;

  @override
  Future<void> save(CalendarStore store) async => _store = store;

  @override
  Future<void> clear() async => _store = null;
}

/// În `calendar.json`, în folderul aplicației.
class JsonCalendarStoreRepository implements CalendarStoreRepository {
  JsonCalendarStoreRepository(this.store);

  final JsonDocumentStore store;

  @override
  Future<CalendarStore?> load() => store.read(CalendarStoreCodec.decode);

  @override
  Future<void> save(CalendarStore value) => store.write(CalendarStoreCodec.encode(value));

  @override
  Future<void> clear() => store.delete();
}

final calendarStoreRepositoryProvider = Provider<CalendarStoreRepository>((ref) => InMemoryCalendarStoreRepository());
