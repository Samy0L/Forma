import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/session_key.dart';
import 'package:forma/features/plan/domain/split_planner.dart';
import 'package:forma/features/plan/domain/week_schedule.dart';
import 'package:forma/features/plan/domain/weekday.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

import '../../support/plan_fixtures.dart';
import '../../support/workout_fixtures.dart';

void main() {
  // Planul din design: luni, miercuri, vineri. Săptămâna 14–20 decembrie 2026.
  final plan = designSavedPlan().generate();
  final mon = DateTime(2026, 12, 14);
  final tue = DateTime(2026, 12, 15);
  final wed = DateTime(2026, 12, 16);
  final thu = DateTime(2026, 12, 17);
  final fri = DateTime(2026, 12, 18);
  final sat = DateTime(2026, 12, 19);
  final sun = DateTime(2026, 12, 20);

  WeekSchedule schedule({
    ScheduleChanges? changes,
    DateTime? today,
    Set<DateTime> done = const {},
    DateTime? week,
  }) => WeekSchedule.of(
    plan: plan,
    changes: changes ?? ScheduleChanges.none,
    week: week ?? mon,
    today: today ?? mon,
    plannedDoneDays: done,
  );

  /// Ziua din plan a sesiunii fiecărei zile (ce sesiune a primit), `null` la cele sărite.
  List<(DateTime, Weekday?)> sessions(WeekSchedule s) => [for (final slot in s.slots) (slot.date, slot.session?.day)];

  test('fără schimbări: zilele din plan, cu sesiunile lor', () {
    final s = schedule();
    expect(sessions(s), [(mon, Weekday.monday), (wed, Weekday.wednesday), (fri, Weekday.friday)]);
    expect(s.slots.every((slot) => slot.status == SlotStatus.planned && !slot.isMoved), isTrue);
    expect(s.dropped, isEmpty);
    expect(s.nextPlanned()!.date, mon);
  });

  group('Sari peste', () {
    test('luni sărită: sesiunea de luni trece miercuri, a ei vineri; ultima rămâne fără zi', () {
      final s = schedule(changes: ScheduleChanges.none.withSkip(mon));
      expect(sessions(s), [(mon, null), (wed, Weekday.monday), (fri, Weekday.wednesday)]);
      expect(s.slotOn(mon)!.status, SlotStatus.skipped);
      expect(s.slotOn(mon)!.skippedSession!.day, Weekday.monday);
      expect([for (final d in s.dropped) d.day], [Weekday.friday]);
      expect(s.nextPlanned()!.session!.day, Weekday.monday);
    });

    test('sesiunea rămasă fără zi e sărită, nu ratată; săptămâna următoare începe normal', () {
      final s = schedule(changes: ScheduleChanges.none.withSkip(fri), today: fri);
      expect(s.slotOn(fri)!.status, SlotStatus.skipped);
      expect([for (final d in s.dropped) d.day], [Weekday.friday]);
      final next = schedule(changes: ScheduleChanges.none.withSkip(fri), today: fri, week: DateTime(2026, 12, 21));
      expect([for (final slot in next.slots) slot.session!.day], [Weekday.monday, Weekday.wednesday, Weekday.friday]);
      expect(next.dropped, isEmpty);
    });

    test('toate sărite: nicio sesiune de făcut', () {
      final s = schedule(changes: ScheduleChanges(skips: {mon, wed, fri}));
      expect(s.nextPlanned(), isNull);
      expect(s.dropped, hasLength(3));
    });
  });

  group('Anulează după Sari peste (Etapa 12D)', () {
    test('withoutSkip pune programul exact cum era, și cu o mutare a altei zile', () {
      final moved = ScheduleChanges.none.withMove(wed, thu);
      final skipped = moved.withSkip(mon);
      expect(skipped.withoutSkip(mon), moved);
      expect(sessions(schedule(changes: skipped.withoutSkip(mon))), sessions(schedule(changes: moved)));
    });

    test('withoutSkip păstrează celelalte sărituri (seria le folosește)', () {
      final changes = ScheduleChanges(skips: {DateTime(2026, 12, 7), mon});
      expect(changes.withoutSkip(mon).skips, {DateTime(2026, 12, 7)});
    });

    test('skippedToday: doar ziua sărită de azi, din săptămâna curentă', () {
      final changes = ScheduleChanges.none.withSkip(wed);
      expect(schedule(changes: changes, today: wed).skippedToday!.date, wed);
      expect(schedule(changes: changes, today: tue).skippedToday, isNull, reason: 'în ziua dinainte');
      expect(schedule(changes: changes, today: thu).skippedToday, isNull, reason: 'după miezul nopții');
      expect(schedule(changes: ScheduleChanges.none, today: wed).skippedToday, isNull);
      expect(schedule(changes: changes, today: wed, week: DateTime(2026, 12, 21)).skippedToday, isNull);
    });

    test('o zi mutată pe azi și sărită e tot „azi”', () {
      final changes = ScheduleChanges.none.withMove(wed, thu).withSkip(wed);
      final slot = schedule(changes: changes, today: thu).skippedToday!;
      expect((slot.plannedOn, slot.date), (wed, thu));
      expect(changes.withoutSkip(slot.plannedOn).moves, {wed: thu});
    });
  });

  group('Mută pe altă zi', () {
    test('luni pe marți: ordinea sesiunilor rămâne aceeași', () {
      final s = schedule(changes: ScheduleChanges.none.withMove(mon, tue));
      expect(sessions(s), [(tue, Weekday.monday), (wed, Weekday.wednesday), (fri, Weekday.friday)]);
      expect(s.slotOn(tue)!.isMoved, isTrue);
      expect(s.slotOn(tue)!.plannedOn, mon);
      expect(s.slotOn(mon), isNull);
    });

    test('miercuri după vineri: sesiunile se iau în ordinea zilelor', () {
      final s = schedule(changes: ScheduleChanges.none.withMove(wed, sat));
      expect(sessions(s), [(mon, Weekday.monday), (fri, Weekday.wednesday), (sat, Weekday.friday)]);
    });

    test('mutată înapoi pe ziua ei: mutarea dispare', () {
      final changes = ScheduleChanges.none.withMove(mon, tue).withMove(mon, mon);
      expect(changes.moves, isEmpty);
    });

    test('zilele posibile: de azi până duminică, fără zilele cu antrenament (nici cele sărite)', () {
      final s = schedule(changes: ScheduleChanges.none.withSkip(fri), today: tue);
      expect(s.moveTargets(s.slotOn(wed)!), [tue, thu, sat, sun]);
    });

    test('nu se pot schimba zilele trecute, făcute sau din altă săptămână', () {
      final s = schedule(today: wed, done: {mon});
      expect(s.slotOn(mon)!.status, SlotStatus.done);
      expect(s.canChange(s.slotOn(mon)!), isFalse);
      expect(s.moveTargets(s.slotOn(mon)!), isEmpty);
      expect(s.canChange(s.slotOn(wed)!), isTrue);
      final nextWeek = schedule(today: wed, week: DateTime(2026, 12, 21));
      expect(nextWeek.canChange(nextWeek.slots.first), isFalse);
    });

    test('mutările din săptămânile trecute se uită, săriturile rămân (pentru serie)', () {
      final changes = ScheduleChanges(moves: {mon: tue}, skips: {wed});
      final pruned = changes.prunedBefore(DateTime(2026, 12, 22));
      expect(pruned.moves, isEmpty);
      expect(pruned.skips, {wed});
      expect(changes.prunedBefore(thu), changes);
    });
  });

  group('stări', () {
    test('ziua trecută fără antrenament e ratată și își păstrează sesiunea (nu decalează)', () {
      final s = schedule(today: wed);
      expect(s.slotOn(mon)!.status, SlotStatus.missed);
      expect(s.slotOn(mon)!.session!.day, Weekday.monday);
      expect(s.slotOn(wed)!.session!.day, Weekday.wednesday);
      expect(s.nextPlanned()!.date, wed);
    });

    test('un antrenament în plus nu bifează ziua din program', () {
      final history = WorkoutHistory([
        workoutOn(mon, [exerciseLog(ExerciseId.plank)], session: const SessionKey(SessionKind.extra)),
      ]);
      expect(history.doneDays, {mon});
      final s = schedule(today: tue, done: history.plannedDoneDays);
      expect(s.slotOn(mon)!.status, SlotStatus.missed);
    });

    test('nextPlanned de mâine: azi făcut sau nu, se sare peste azi', () {
      final s = schedule(today: mon);
      expect(s.nextPlanned(from: tue)!.date, wed);
    });
  });
}
