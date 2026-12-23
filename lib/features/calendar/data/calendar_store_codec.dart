import '../../../core/storage/json_document_store.dart';
import '../../../core/storage/json_read.dart';
import '../domain/calendar_events.dart';
import '../domain/calendar_settings.dart';
import '../domain/calendar_store.dart';

/// [CalendarStore] ↔ JSON (`calendar.json`).
abstract final class CalendarStoreCodec {
  static const int schemaVersion = 1;

  static JsonMap encode(CalendarStore store) => {
    'enabled': store.settings.enabled,
    if (store.settings.calendarId != null) 'calendarId': store.settings.calendarId,
    'startMinutes': store.settings.startMinutes,
    'suggestFreeDays': store.settings.suggestFreeDays,
    'events': [
      for (final e in store.events)
        {
          'id': e.eventId,
          'calendarId': e.calendarId,
          'date': formatDate(e.date),
          'start': formatInstant(e.start),
          'end': formatInstant(e.end),
          'title': e.title,
        },
    ],
  };

  static CalendarStore decode(JsonMap json) {
    final start = json.integer('startMinutes');
    if (start < CalendarSettings.earliestStart || start > CalendarSettings.latestStart) {
      throw const StoreFormatException('ora antrenamentului e în afara intervalului');
    }
    return CalendarStore(
      settings: CalendarSettings(
        enabled: json.boolean('enabled'),
        calendarId: json.containsKey('calendarId') ? json.string('calendarId') : null,
        startMinutes: start,
        suggestFreeDays: json.boolean('suggestFreeDays'),
      ),
      events: [
        for (final item in json.listOrEmpty('events'))
          () {
            final e = asObject(item);
            return SyncedEvent(
              eventId: e.string('id'),
              calendarId: e.string('calendarId'),
              date: e.date('date'),
              start: e.instant('start').toLocal(),
              end: e.instant('end').toLocal(),
              title: e.string('title'),
            );
          }(),
      ],
    );
  }
}
