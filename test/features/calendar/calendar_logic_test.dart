import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/calendar/domain/calendar_events.dart';
import 'package:forma/features/calendar/domain/calendar_settings.dart';
import 'package:forma/features/calendar/domain/free_days.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/plan/domain/week_schedule.dart';

import '../../support/plan_fixtures.dart';

void main() {
  // Planul din design: luni, miercuri, vineri, 45 de minute. Vineri, 18 decembrie 2026.
  final plan = designSavedPlan().generate();
  final friday = DateTime(2026, 12, 18);
  DateTime at(int month, int day, int hour, [int minute = 0]) => DateTime(2026, month, day, hour, minute);

  group('CalendarSettings', () {
    test('ora: din 30 în 30 de minute, între 05:00 și 22:00', () {
      const s = CalendarSettings();
      expect(s.startMinutes, 18 * 60);
      expect(s.earlier().startMinutes, 17 * 60 + 30);
      expect(s.later().startMinutes, 18 * 60 + 30);
      const latest = CalendarSettings(startMinutes: 22 * 60);
      expect(latest.canStartLater, isFalse);
      expect(latest.later(), latest);
      const earliest = CalendarSettings(startMinutes: 5 * 60);
      expect(earliest.earlier(), earliest);
    });

    test('implicit: oprit, fără calendar, fără citirea orelor ocupate', () {
      expect((CalendarSettings.initial.enabled, CalendarSettings.initial.calendarId, CalendarSettings.initial.suggestFreeDays), (
        false,
        null,
        false,
      ));
    });
  });

  group('CalendarPlanner', () {
    List<CalendarEventSpec> events({ScheduleChanges? changes, DateTime? today, int start = 18 * 60}) =>
        CalendarPlanner.events(plan: plan, changes: changes ?? ScheduleChanges.none, today: today ?? friday, startMinutes: start);

    test('de azi până la sfârșitul celei de-a 4-a săptămâni, la ora din setări, cu durata din plan', () {
      final list = events();
      expect(list.first, CalendarEventSpec(date: friday, start: at(12, 18, 18), end: at(12, 18, 18, 45)));
      // Vineri din săptămâna curentă + 3 săptămâni × 3 zile.
      expect(list, hasLength(1 + 9));
      expect(list.last.date, DateTime(2027, 1, 8));
      expect(list.every((e) => e.date.isBefore(CalendarPlanner.horizonEnd(friday))), isTrue);
      expect(CalendarPlanner.horizonEnd(friday), DateTime(2027, 1, 11));
    });

    test('zilele trecute din săptămână nu au evenimente noi', () {
      final monday = events(today: DateTime(2026, 12, 14));
      expect(monday.take(3).map((e) => e.date), [DateTime(2026, 12, 14), DateTime(2026, 12, 16), friday]);
      expect(events(today: DateTime(2026, 12, 15)).first.date, DateTime(2026, 12, 16));
    });

    test('o zi sărită nu are eveniment; una mutată îl are în ziua nouă', () {
      final skipped = events(changes: ScheduleChanges(skips: {friday}));
      expect(skipped.first.date, DateTime(2026, 12, 21));
      final moved = events(changes: ScheduleChanges(moves: {friday: DateTime(2026, 12, 19)}));
      expect(moved.first.date, DateTime(2026, 12, 19));
    });

    test('durata vine din plan', () {
      final long = designSavedPlan(input: designInput(sessionLength: SessionLength.min60)).generate();
      final first = CalendarPlanner.events(plan: long, changes: ScheduleChanges.none, today: friday, startMinutes: 7 * 60).first;
      expect((first.start, first.end), (at(12, 18, 7), at(12, 18, 8)));
    });
  });

  group('CalendarDiff', () {
    const title = 'Forma · Antrenament';
    CalendarEventSpec spec(int month, int day, [int hour = 18]) =>
        CalendarEventSpec(date: DateTime(2026, month, day), start: at(month, day, hour), end: at(month, day, hour, 45));
    SyncedEvent synced(String id, int month, int day, {int hour = 18, String calendarId = 'c1', String t = title}) =>
        SyncedEvent(
          eventId: id,
          calendarId: calendarId,
          date: DateTime(2026, month, day),
          start: at(month, day, hour),
          end: at(month, day, hour, 45),
          title: t,
        );
    CalendarChanges diff(List<CalendarEventSpec> desired, List<SyncedEvent> existing) =>
        CalendarDiff.of(desired: desired, synced: existing, today: friday, calendarId: 'c1', title: title);

    test('prima dată: toate se creează', () {
      final changes = diff([spec(12, 18), spec(12, 21)], const []);
      expect(changes.creates, [spec(12, 18), spec(12, 21)]);
      expect(changes.updates, isEmpty);
      expect(changes.deletes, isEmpty);
    });

    test('nimic schimbat: nimic de făcut', () {
      expect(diff([spec(12, 18)], [synced('a', 12, 18)]).isEmpty, isTrue);
    });

    test('altă oră sau alt titlu (altă limbă): același eveniment, actualizat', () {
      final changes = diff([spec(12, 18, 19)], [synced('a', 12, 18)]);
      expect(changes.updates.single.$1.eventId, 'a');
      expect(changes.updates.single.$2, spec(12, 18, 19));
      expect(diff([spec(12, 18)], [synced('a', 12, 18, t: 'Forma · Workout')]).updates, hasLength(1));
    });

    test('ziua mutată: evenimentul se mută (rămâne același), nu se șterge și se creează', () {
      final changes = diff([spec(12, 19), spec(12, 21)], [synced('a', 12, 18), synced('b', 12, 21)]);
      expect(changes.updates.single.$1.eventId, 'a');
      expect(changes.updates.single.$2.date, DateTime(2026, 12, 19));
      expect(changes.creates, isEmpty);
      expect(changes.deletes, isEmpty);
    });

    test('ziua sărită: evenimentul ei se șterge', () {
      final changes = diff([spec(12, 21)], [synced('a', 12, 18), synced('b', 12, 21)]);
      expect(changes.deletes.single.eventId, 'a');
      expect(changes.updates, isEmpty);
    });

    test('evenimentele din zilele trecute nu se ating', () {
      expect(diff([spec(12, 21)], [synced('old', 12, 16), synced('b', 12, 21)]).isEmpty, isTrue);
    });

    test('alt calendar: se șterg din cel vechi și se creează în cel nou', () {
      final changes = diff([spec(12, 18)], [synced('a', 12, 18, calendarId: 'c0')]);
      expect(changes.deletes.single.eventId, 'a');
      expect(changes.creates, [spec(12, 18)]);
    });
  });

  group('DayAvailability', () {
    final saturday = DateTime(2026, 12, 19);
    DayAvailability availability(List<TimeRange> busy, {DateTime? day}) =>
        DayAvailability.of(date: day ?? saturday, busy: busy, startMinutes: 18 * 60, duration: const Duration(minutes: 45));

    test('liber: nimic ocupat', () {
      final a = availability(const []);
      expect((a.freeAtWorkoutTime, a.freeAllDay), (true, true));
      expect(a.workout, TimeRange(at(12, 19, 18), at(12, 19, 18, 45)));
    });

    test('„Ocupat 17:30–19:00 · liber dimineața”', () {
      final a = availability([TimeRange(at(12, 19, 17, 30), at(12, 19, 19))]);
      expect(a.freeAtWorkoutTime, isFalse);
      expect(a.conflicts, [TimeRange(at(12, 19, 17, 30), at(12, 19, 19))]);
      expect(a.freeParts, {DayPart.morning});
    });

    test('intervalele se taie la zi și se unesc', () {
      final a = availability([
        TimeRange(at(12, 18, 22), at(12, 19, 7)), // noaptea dinainte
        TimeRange(at(12, 19, 9), at(12, 19, 10)),
        TimeRange(at(12, 19, 9, 30), at(12, 19, 11)),
        TimeRange(at(12, 20, 9), at(12, 20, 10)), // altă zi
      ]);
      expect(a.busy, [
        TimeRange(saturday, at(12, 19, 7)),
        TimeRange(at(12, 19, 9), at(12, 19, 11)),
      ]);
      expect(a.freeParts, {DayPart.afternoon, DayPart.evening});
      expect(a.freeAtWorkoutTime, isTrue);
    });

    test('un eveniment care se termină exact la 18:00 nu se suprapune', () {
      expect(availability([TimeRange(at(12, 19, 17), at(12, 19, 18))]).freeAtWorkoutTime, isTrue);
    });
  });

  group('MoveSuggestions (MutaZi.dc.html)', () {
    final schedule = WeekSchedule.of(
      plan: plan,
      changes: ScheduleChanges.none,
      week: friday,
      today: friday,
      plannedDoneDays: {DateTime(2026, 12, 14), DateTime(2026, 12, 16)},
    );
    final slot = schedule.slotOn(friday)!;
    Map<DateTime, DayAvailability> busy(Map<DateTime, List<TimeRange>> byDay) => {
      for (var d = friday; !d.isAfter(DateTime(2026, 12, 20)); d = WeekSchedule.addDays(d, 1))
        d: DayAvailability.of(date: d, busy: byDay[d] ?? const [], startMinutes: 18 * 60, duration: const Duration(minutes: 45)),
    };

    test('azi (ziua planificată), sâmbătă RECOMANDAT, duminică ocupată', () {
      final options = MoveSuggestions.of(
        schedule: schedule,
        slot: slot,
        availability: busy({DateTime(2026, 12, 20): [TimeRange(at(12, 20, 17, 30), at(12, 20, 19))]}),
      );
      expect(options.map((o) => o.date), [friday, DateTime(2026, 12, 19), DateTime(2026, 12, 20)]);
      expect(options.map((o) => o.isPlannedDay), [true, false, false]);
      expect(options.map((o) => o.recommended), [false, true, false]);
      expect(options.last.availability!.freeAtWorkoutTime, isFalse);
    });

    test('fără orele ocupate: aceleași zile, nimic recomandat', () {
      final options = MoveSuggestions.of(schedule: schedule, slot: slot);
      expect(options, hasLength(3));
      expect(options.any((o) => o.recommended || o.availability != null), isFalse);
    });

    test('recomandarea preferă o zi fără antrenament înainte și după', () {
      // Marți: luni și miercuri au antrenamente; joi e liberă și are pauză doar înainte.
      final tuesday = DateTime(2026, 12, 15);
      final week = WeekSchedule.of(plan: plan, changes: ScheduleChanges.none, week: tuesday, today: tuesday, plannedDoneDays: {
        DateTime(2026, 12, 14),
      });
      final wednesday = week.slotOn(DateTime(2026, 12, 16))!;
      final options = MoveSuggestions.of(
        schedule: week,
        slot: wednesday,
        availability: {
          for (var d = tuesday; !d.isAfter(DateTime(2026, 12, 20)); d = WeekSchedule.addDays(d, 1))
            d: DayAvailability.of(date: d, busy: const [], startMinutes: 18 * 60, duration: const Duration(minutes: 45)),
        },
      );
      // Marți e lângă luni, joi lângă vineri, sâmbătă lângă vineri; duminica e liberă de ambele părți.
      expect(options.singleWhere((o) => o.recommended).date, DateTime(2026, 12, 20));
    });

    test('o sesiune făcută sau trecută nu se mută', () {
      final done = WeekSchedule.of(plan: plan, changes: ScheduleChanges.none, week: friday, today: friday, plannedDoneDays: {friday});
      expect(MoveSuggestions.of(schedule: done, slot: done.slotOn(friday)!), isEmpty);
    });
  });
}
