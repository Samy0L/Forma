import '../domain/calendar_events.dart';
import '../domain/calendar_store.dart';
import 'calendar_gateway.dart';

/// Rezultatul ultimei sincronizări (pentru „Setări calendar”).
enum CalendarSyncStatus {
  /// Sincronizarea e oprită.
  off,

  /// Calendarul e la zi.
  synced,

  /// Accesul la calendar a fost retras (sau e doar „adăugare”): evenimentele rămân cum erau.
  noAccess,

  /// Calendarul ales nu mai există pe telefon.
  calendarMissing,

  /// Calendarul ales nu se poate modifica.
  readOnly,

  /// Altă eroare a calendarului.
  failed,
}

/// Aduce calendarul la zi cu programul, prin [CalendarGateway]. Nu ține stare: primește ce știe
/// Forma ([CalendarStore]) și întoarce ce știe după.
class CalendarSyncer {
  const CalendarSyncer(this.gateway);

  final CalendarGateway gateway;

  /// [desired] vine din [CalendarPlanner]. La o eroare a calendarului, ce s-a făcut până atunci
  /// rămâne salvat, iar restul se reia la următoarea sincronizare.
  Future<(CalendarStore, CalendarSyncStatus)> sync({
    required CalendarStore store,
    required List<CalendarEventSpec> desired,
    required DateTime today,
    required String title,
  }) async {
    final settings = store.settings;
    final calendarId = settings.calendarId;
    if (!settings.enabled || calendarId == null) return (store, CalendarSyncStatus.off);
    if (await gateway.access() != CalendarAccess.granted) return (store, CalendarSyncStatus.noAccess);

    final events = {for (final e in store.events) e.eventId: e};
    CalendarStore result() => store.copyWith(events: _sorted(events.values));
    try {
      final calendar = (await gateway.calendars()).where((c) => c.id == calendarId).firstOrNull;
      if (calendar == null) return (store, CalendarSyncStatus.calendarMissing);
      if (calendar.readOnly) return (store, CalendarSyncStatus.readOnly);

      final changes = CalendarDiff.of(
        desired: desired,
        synced: store.events,
        today: today,
        calendarId: calendarId,
        title: title,
      );
      for (final e in changes.deletes) {
        await _delete(e, events);
      }
      for (final (event, spec) in changes.updates) {
        try {
          await gateway.update(event.eventId, spec, title);
          events[event.eventId] = event.withSpec(spec, title);
        } on CalendarEventMissing {
          // Șters din calendar de utilizator: se pune din nou.
          events.remove(event.eventId);
          await _create(calendarId, spec, title, events);
        }
      }
      for (final spec in changes.creates) {
        await _create(calendarId, spec, title, events);
      }
      return (result(), CalendarSyncStatus.synced);
    } on CalendarUnavailable catch (e) {
      return (result(), _status(e.problem));
    }
  }

  /// „Oprește și șterge evenimentele Forma”: toate evenimentele puse de Forma, și cele trecute.
  /// Cele care nu pot fi șterse acum (fără acces) rămân ținute minte, ca să fie șterse altă dată.
  Future<(CalendarStore, CalendarSyncStatus)> stop(CalendarStore store) async {
    final events = {for (final e in store.events) e.eventId: e};
    var status = CalendarSyncStatus.off;
    if (events.isNotEmpty) {
      if (await gateway.access() != CalendarAccess.granted) {
        status = CalendarSyncStatus.noAccess;
      } else {
        try {
          for (final e in [...events.values]) {
            await _delete(e, events);
          }
        } on CalendarUnavailable catch (e) {
          status = _status(e.problem);
        }
      }
    }
    return (
      store.copyWith(settings: store.settings.copyWith(enabled: false), events: _sorted(events.values)),
      status,
    );
  }

  Future<void> _delete(SyncedEvent event, Map<String, SyncedEvent> events) async {
    try {
      await gateway.delete(event.eventId);
    } on CalendarEventMissing {
      // Deja șters din calendar.
    } on CalendarUnavailable catch (e) {
      // Calendarul vechi nu mai există: evenimentele lui au dispărut odată cu el.
      if (e.problem != CalendarProblem.calendarMissing) rethrow;
    }
    events.remove(event.eventId);
  }

  Future<void> _create(String calendarId, CalendarEventSpec spec, String title, Map<String, SyncedEvent> events) async {
    final id = await gateway.create(calendarId, spec, title);
    events[id] = SyncedEvent(
      eventId: id,
      calendarId: calendarId,
      date: spec.date,
      start: spec.start,
      end: spec.end,
      title: title,
    );
  }

  static List<SyncedEvent> _sorted(Iterable<SyncedEvent> events) =>
      [...events]..sort((a, b) => a.start.compareTo(b.start));

  static CalendarSyncStatus _status(CalendarProblem problem) => switch (problem) {
    CalendarProblem.noAccess => CalendarSyncStatus.noAccess,
    CalendarProblem.calendarMissing => CalendarSyncStatus.calendarMissing,
    CalendarProblem.readOnly => CalendarSyncStatus.readOnly,
    CalendarProblem.failed => CalendarSyncStatus.failed,
  };
}
