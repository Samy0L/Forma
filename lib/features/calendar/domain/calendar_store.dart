import 'calendar_events.dart';
import 'calendar_settings.dart';

/// Ce ține minte Forma despre calendar: setările și evenimentele puse de ea (doar id-urile și
/// orele, ca să le poată muta sau șterge). Doar pe telefon.
class CalendarStore {
  CalendarStore({this.settings = CalendarSettings.initial, List<SyncedEvent> events = const []})
    : events = List.unmodifiable(events);

  static final CalendarStore initial = CalendarStore();

  final CalendarSettings settings;
  final List<SyncedEvent> events;

  CalendarStore copyWith({CalendarSettings? settings, List<SyncedEvent>? events}) =>
      CalendarStore(settings: settings ?? this.settings, events: events ?? this.events);

  @override
  bool operator ==(Object other) =>
      other is CalendarStore &&
      other.settings == settings &&
      other.events.length == events.length &&
      [for (var i = 0; i < events.length; i++) other.events[i] == events[i]].every((same) => same);

  @override
  int get hashCode => Object.hash(settings, Object.hashAll(events));
}
