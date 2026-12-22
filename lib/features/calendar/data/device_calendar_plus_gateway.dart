import 'package:device_calendar_plus/device_calendar_plus.dart';

import '../domain/calendar_events.dart';
import '../domain/free_days.dart';
import 'calendar_gateway.dart';

/// Calendarul telefonului prin `device_calendar_plus` (EventKit pe iOS, Calendar Provider pe
/// Android). Cere mereu accesul complet: cu „doar adăugare”, evenimentele n-ar putea fi mutate
/// sau șterse.
class DeviceCalendarPlusGateway implements CalendarGateway {
  DeviceCalendarPlusGateway([DeviceCalendar? plugin]) : _plugin = plugin ?? DeviceCalendar.instance;

  final DeviceCalendar _plugin;

  static CalendarAccess _access(CalendarPermissionStatus status) => switch (status) {
    CalendarPermissionStatus.granted => CalendarAccess.granted,
    CalendarPermissionStatus.denied => CalendarAccess.denied,
    CalendarPermissionStatus.writeOnly => CalendarAccess.writeOnly,
    CalendarPermissionStatus.restricted => CalendarAccess.restricted,
    CalendarPermissionStatus.notDetermined => CalendarAccess.notDetermined,
  };

  /// Erorile pluginului, traduse. [eventId]: pentru `notFound` la un eveniment.
  Future<T> _guard<T>(Future<T> Function() call, {String? eventId}) async {
    try {
      return await call();
    } on DeviceCalendarException catch (e) {
      throw switch (e.errorCode) {
        DeviceCalendarError.notFound when eventId != null => CalendarEventMissing(eventId),
        DeviceCalendarError.notFound || DeviceCalendarError.calendarUnavailable => CalendarUnavailable(
          CalendarProblem.calendarMissing,
          e,
        ),
        DeviceCalendarError.permissionDenied ||
        DeviceCalendarError.permissionsNotDeclared => CalendarUnavailable(CalendarProblem.noAccess, e),
        DeviceCalendarError.readOnly => CalendarUnavailable(CalendarProblem.readOnly, e),
        _ => CalendarUnavailable(CalendarProblem.failed, e),
      };
    }
  }

  @override
  Future<CalendarAccess> access() async => _access(await _guard(_plugin.hasPermissions));

  @override
  Future<CalendarAccess> requestAccess() async =>
      _access(await _guard(() => _plugin.requestPermissions(level: CalendarAccessLevel.full)));

  @override
  Future<void> openSettings() => _guard(_plugin.openAppSettings);

  @override
  Future<List<DeviceCalendarInfo>> calendars() async => [
    for (final c in await _guard(_plugin.listCalendars))
      if (!c.hidden)
        DeviceCalendarInfo(
          id: c.id,
          name: c.name,
          account: c.accountName,
          colorHex: c.colorHex,
          readOnly: c.readOnly,
          isPrimary: c.isPrimary,
        ),
  ];

  @override
  Future<String> create(String calendarId, CalendarEventSpec spec, String title) => _guard(
    () => _plugin.createEvent(calendarId: calendarId, title: title, startDate: spec.start, endDate: spec.end),
  );

  @override
  Future<void> update(String eventId, CalendarEventSpec spec, String title) => _guard(
    () => _plugin.updateEvent(instanceId: eventId, title: title, startDate: spec.start, endDate: spec.end),
    eventId: eventId,
  );

  @override
  Future<void> delete(String eventId) => _guard(() => _plugin.deleteEvent(instanceId: eventId), eventId: eventId);

  /// Titlurile și celelalte detalii ale evenimentelor citite nu ies din această funcție:
  /// se păstrează doar începutul și sfârșitul.
  @override
  Future<List<TimeRange>> busy(DateTime from, DateTime to, {Set<String> ownEventIds = const {}}) async {
    final visible = [for (final c in await calendars()) c.id];
    if (visible.isEmpty) return const [];
    final events = await _guard(() => _plugin.listEvents(from, to, calendarIds: visible));
    return [
      for (final e in events)
        if (!e.isAllDay &&
            !ownEventIds.contains(e.eventId) &&
            e.status != EventStatus.canceled &&
            e.availability != EventAvailability.free)
          TimeRange(e.startDate, e.endDate.isBefore(e.startDate) ? e.startDate : e.endDate),
    ];
  }
}
