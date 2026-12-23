import '../../../core/storage/json_document_store.dart';
import '../../../core/storage/json_read.dart';
import '../domain/week_schedule.dart';

/// [ScheduleChanges] ↔ JSON (`schedule.json`):
/// `{"moves": [{"from": "2026-12-14", "to": "2026-12-15"}], "skips": ["2026-12-16"]}`.
abstract final class ScheduleChangesCodec {
  /// Versiunea schemei documentului `schedule.json`.
  static const int schemaVersion = 1;

  static JsonMap encode(ScheduleChanges changes) => {
    'moves': [
      for (final e in (changes.moves.entries.toList()..sort((a, b) => a.key.compareTo(b.key))))
        {'from': formatDate(e.key), 'to': formatDate(e.value)},
    ],
    'skips': [for (final d in (changes.skips.toList()..sort())) formatDate(d)],
  };

  static ScheduleChanges decode(JsonMap json) => ScheduleChanges(
    moves: {
      for (final m in json.listOrEmpty('moves'))
        asObject(m).date('from'): asObject(m).date('to'),
    },
    skips: {
      for (final d in json.listOrEmpty('skips'))
        parseDate(d is String ? d : throw const StoreFormatException('se aștepta o dată')),
    },
  );
}
