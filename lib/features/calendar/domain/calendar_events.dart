import '../../../core/time/clock.dart';
import '../../plan/domain/week_schedule.dart';
import '../../plan/domain/weekly_plan.dart';

/// Un antrenament din program, ca eveniment în calendar: ziua, începutul și sfârșitul.
/// Titlul e mereu cel neutru („Forma · Antrenament”), fără exerciții sau alte detalii.
class CalendarEventSpec {
  CalendarEventSpec({required DateTime date, required this.start, required this.end}) : date = dateOnly(date);

  final DateTime date;
  final DateTime start;
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is CalendarEventSpec && other.date == date && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(date, start, end);

  @override
  String toString() => 'CalendarEventSpec($start–$end)';
}

/// Ce evenimente trebuie să fie în calendar: antrenamentele din program, de azi până la sfârșitul
/// celei de-a [weeks]-a săptămâni (cea curentă e prima), cu mutările și săriturile aplicate.
///
/// - zilele trecute nu se ating (evenimentele lor rămân cum erau);
/// - o zi sărită nu are eveniment, iar sesiunile decalate își păstrează ora;
/// - antrenamentul de azi rămâne și după ce e făcut;
/// - „Antrenament în plus” nu intră în calendar.
abstract final class CalendarPlanner {
  static const int weeks = 4;

  /// Ziua de după ultima zi sincronizată (lunea de după a 4-a săptămână).
  static DateTime horizonEnd(DateTime today) => WeekSchedule.addDays(WeekSchedule.mondayOf(today), weeks * 7);

  static List<CalendarEventSpec> events({
    required WeeklyPlan plan,
    required ScheduleChanges changes,
    required DateTime today,
    required int startMinutes,
  }) {
    final day = dateOnly(today);
    final duration = Duration(minutes: plan.input.sessionLength.minutes);
    final monday = WeekSchedule.mondayOf(day);
    return [
      for (var w = 0; w < weeks; w++)
        for (final slot in WeekSchedule.of(
          plan: plan,
          changes: changes,
          week: WeekSchedule.addDays(monday, w * 7),
          today: day,
          // Ce e făcut nu schimbă ce sesiune are fiecare zi, deci nici evenimentele.
          plannedDoneDays: const {},
        ).slots)
          if (!slot.date.isBefore(day) && slot.status != SlotStatus.skipped) _spec(slot.date, startMinutes, duration),
    ];
  }

  static CalendarEventSpec _spec(DateTime date, int startMinutes, Duration duration) {
    final start = DateTime(date.year, date.month, date.day, startMinutes ~/ 60, startMinutes % 60);
    return CalendarEventSpec(date: date, start: start, end: start.add(duration));
  }
}

/// Un eveniment pe care Forma l-a pus în calendar. Doar acestea sunt mutate sau șterse.
class SyncedEvent {
  SyncedEvent({
    required this.eventId,
    required this.calendarId,
    required DateTime date,
    required this.start,
    required this.end,
    required this.title,
  }) : date = dateOnly(date);

  final String eventId;
  final String calendarId;
  final DateTime date;
  final DateTime start;
  final DateTime end;
  final String title;

  SyncedEvent withSpec(CalendarEventSpec spec, String title) =>
      SyncedEvent(eventId: eventId, calendarId: calendarId, date: spec.date, start: spec.start, end: spec.end, title: title);

  bool matches(CalendarEventSpec spec, String title) =>
      date == spec.date && start == spec.start && end == spec.end && this.title == title;

  @override
  bool operator ==(Object other) =>
      other is SyncedEvent &&
      other.eventId == eventId &&
      other.calendarId == calendarId &&
      other.date == date &&
      other.start == start &&
      other.end == end &&
      other.title == title;

  @override
  int get hashCode => Object.hash(eventId, calendarId, date, start, end, title);

  @override
  String toString() => 'SyncedEvent($eventId, $start–$end)';
}

/// Ce trebuie schimbat în calendar.
class CalendarChanges {
  const CalendarChanges({this.creates = const [], this.updates = const [], this.deletes = const []});

  final List<CalendarEventSpec> creates;

  /// Evenimentul existent și cum trebuie să arate (altă oră, altă zi sau alt titlu).
  final List<(SyncedEvent, CalendarEventSpec)> updates;
  final List<SyncedEvent> deletes;

  bool get isEmpty => creates.isEmpty && updates.isEmpty && deletes.isEmpty;
}

/// Diferența dintre evenimentele dorite și cele puse deja de Forma.
///
/// Evenimentele din zilele trecute nu se ating. Unul din aceeași zi se actualizează dacă s-a
/// schimbat ora sau titlul. Cele rămase fără zi se mută pe zilele noi, în ordine (un eveniment
/// mutat rămâne același eveniment); ce rămâne după aceea se creează sau se șterge. Evenimentele
/// dintr-un calendar ales înainte se șterg și se creează în cel nou.
abstract final class CalendarDiff {
  static CalendarChanges of({
    required List<CalendarEventSpec> desired,
    required List<SyncedEvent> synced,
    required DateTime today,
    required String calendarId,
    required String title,
  }) {
    final day = dateOnly(today);
    final upcoming = [for (final e in synced) if (!e.date.isBefore(day)) e];
    final deletes = [for (final e in upcoming) if (e.calendarId != calendarId) e];
    final existing = [for (final e in upcoming) if (e.calendarId == calendarId) e]
      ..sort((a, b) => a.start.compareTo(b.start));

    final updates = <(SyncedEvent, CalendarEventSpec)>[];
    final unmatched = <CalendarEventSpec>[];
    final byDate = <DateTime, SyncedEvent>{};
    for (final e in existing) {
      byDate.putIfAbsent(e.date, () => e);
    }
    final used = <SyncedEvent>{};
    for (final spec in [...desired]..sort((a, b) => a.start.compareTo(b.start))) {
      final same = byDate[spec.date];
      if (same != null && !used.contains(same)) {
        used.add(same);
        if (!same.matches(spec, title)) updates.add((same, spec));
      } else {
        unmatched.add(spec);
      }
    }
    final leftover = [for (final e in existing) if (!used.contains(e)) e];
    final moved = leftover.length < unmatched.length ? leftover.length : unmatched.length;
    for (var i = 0; i < moved; i++) {
      updates.add((leftover[i], unmatched[i]));
    }
    return CalendarChanges(
      creates: unmatched.sublist(moved),
      updates: updates,
      deletes: [...deletes, ...leftover.sublist(moved)],
    );
  }
}
