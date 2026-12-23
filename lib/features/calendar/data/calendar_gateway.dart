import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/calendar_events.dart';
import '../domain/free_days.dart';

/// Accesul la calendarul telefonului.
enum CalendarAccess {
  /// Acces complet: Forma poate adăuga, muta și șterge evenimentele ei și citi orele ocupate.
  granted,

  /// Refuzat (se poate porni doar din Setările telefonului).
  denied,

  /// iOS: doar adăugare. Nu ajunge: evenimentele n-ar mai putea fi mutate sau șterse.
  writeOnly,

  /// Blocat de restricții (control parental, profil de companie).
  restricted,

  /// Încă necerut.
  notDetermined,
}

/// Un calendar de pe telefon („Google · andrei.p…@gmail.com”).
class DeviceCalendarInfo {
  const DeviceCalendarInfo({
    required this.id,
    required this.name,
    this.account,
    this.colorHex,
    this.readOnly = false,
    this.isPrimary = false,
  });

  final String id;
  final String name;
  final String? account;
  final String? colorHex;
  final bool readOnly;
  final bool isPrimary;
}

/// Evenimentul nu mai există (l-a șters utilizatorul din calendar).
class CalendarEventMissing implements Exception {
  const CalendarEventMissing(this.eventId);

  final String eventId;

  @override
  String toString() => 'CalendarEventMissing($eventId)';
}

/// De ce nu se poate scrie în calendar.
enum CalendarProblem { noAccess, calendarMissing, readOnly, failed }

class CalendarUnavailable implements Exception {
  const CalendarUnavailable(this.problem, [this.cause]);

  final CalendarProblem problem;
  final Object? cause;

  @override
  String toString() => 'CalendarUnavailable(${problem.name}${cause == null ? '' : ': $cause'})';
}

/// Calendarul telefonului, văzut de Forma. Implementarea reală e [DeviceCalendarPlusGateway];
/// testele folosesc [InMemoryCalendarGateway].
///
/// Forma atinge doar evenimentele create de ea (după id). Din celelalte citește doar
/// intervalele ocupate ([busy]), fără titluri.
abstract interface class CalendarGateway {
  Future<CalendarAccess> access();

  /// Arată dialogul sistemului (doar dacă accesul nu a fost cerut încă).
  Future<CalendarAccess> requestAccess();

  Future<void> openSettings();

  /// Calendarele vizibile de pe telefon.
  Future<List<DeviceCalendarInfo>> calendars();

  /// Întoarce id-ul evenimentului nou.
  Future<String> create(String calendarId, CalendarEventSpec spec, String title);

  /// Aruncă [CalendarEventMissing] dacă evenimentul nu mai există.
  Future<void> update(String eventId, CalendarEventSpec spec, String title);

  /// Aruncă [CalendarEventMissing] dacă evenimentul nu mai există.
  Future<void> delete(String eventId);

  /// Intervalele ocupate între [from] și [to] din calendarele vizibile, fără evenimentele
  /// [ownEventIds], fără cele „toată ziua”, anulate sau marcate „liber”.
  Future<List<TimeRange>> busy(DateTime from, DateTime to, {Set<String> ownEventIds = const {}});
}

/// Un calendar în memorie (teste; implicit până când `main` îl înlocuiește cu cel real).
class InMemoryCalendarGateway implements CalendarGateway {
  InMemoryCalendarGateway({
    this.accessState = CalendarAccess.notDetermined,
    this.grantOnRequest = CalendarAccess.granted,
    List<DeviceCalendarInfo>? calendars,
    List<TimeRange>? otherEvents,
  }) : _calendars = calendars ?? [const DeviceCalendarInfo(id: 'personal', name: 'Personal', isPrimary: true)],
       otherEvents = otherEvents ?? [];

  CalendarAccess accessState;
  final CalendarAccess grantOnRequest;
  final List<DeviceCalendarInfo> _calendars;

  /// Evenimentele altor aplicații (doar intervalele).
  final List<TimeRange> otherEvents;

  /// Evenimentele Forma: id → (calendar, eveniment, titlu).
  final Map<String, ({String calendarId, CalendarEventSpec spec, String title})> events = {};
  int _nextId = 1;
  int writes = 0;

  void removeCalendar(String id) => _calendars.removeWhere((c) => c.id == id);

  void _requireAccess() {
    if (accessState != CalendarAccess.granted) throw const CalendarUnavailable(CalendarProblem.noAccess);
  }

  @override
  Future<CalendarAccess> access() async => accessState;

  @override
  Future<CalendarAccess> requestAccess() async {
    if (accessState == CalendarAccess.notDetermined) accessState = grantOnRequest;
    return accessState;
  }

  @override
  Future<void> openSettings() async {}

  @override
  Future<List<DeviceCalendarInfo>> calendars() async {
    _requireAccess();
    return List.of(_calendars);
  }

  @override
  Future<String> create(String calendarId, CalendarEventSpec spec, String title) async {
    _requireAccess();
    final calendar = _calendars.where((c) => c.id == calendarId).firstOrNull;
    if (calendar == null) throw const CalendarUnavailable(CalendarProblem.calendarMissing);
    if (calendar.readOnly) throw const CalendarUnavailable(CalendarProblem.readOnly);
    final id = 'e${_nextId++}';
    events[id] = (calendarId: calendarId, spec: spec, title: title);
    writes++;
    return id;
  }

  @override
  Future<void> update(String eventId, CalendarEventSpec spec, String title) async {
    _requireAccess();
    final current = events[eventId];
    if (current == null) throw CalendarEventMissing(eventId);
    events[eventId] = (calendarId: current.calendarId, spec: spec, title: title);
    writes++;
  }

  @override
  Future<void> delete(String eventId) async {
    _requireAccess();
    if (events.remove(eventId) == null) throw CalendarEventMissing(eventId);
    writes++;
  }

  @override
  Future<List<TimeRange>> busy(DateTime from, DateTime to, {Set<String> ownEventIds = const {}}) async {
    _requireAccess();
    final window = TimeRange(from, to);
    return [
      for (final e in otherEvents)
        if (e.overlaps(window)) e,
      for (final e in events.entries)
        if (!ownEventIds.contains(e.key) && TimeRange(e.value.spec.start, e.value.spec.end).overlaps(window))
          TimeRange(e.value.spec.start, e.value.spec.end),
    ];
  }
}

final calendarGatewayProvider = Provider<CalendarGateway>((ref) => InMemoryCalendarGateway());
