import '../../../core/time/clock.dart';
import '../../plan/domain/week_schedule.dart';

/// Un interval de timp `[start, end)`. Din calendar se citesc doar intervalele ocupate, fără
/// titluri sau alte detalii.
class TimeRange {
  TimeRange(this.start, this.end) : assert(!end.isBefore(start));

  final DateTime start;
  final DateTime end;

  bool overlaps(TimeRange other) => start.isBefore(other.end) && other.start.isBefore(end);

  bool get isEmpty => !start.isBefore(end);

  @override
  bool operator ==(Object other) => other is TimeRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'TimeRange($start–$end)';
}

/// Părțile zilei din textele de la „Mută” („liber dimineața”, „liber toată după-amiaza”).
enum DayPart {
  /// 06:00–12:00.
  morning(6, 12),

  /// 12:00–18:00.
  afternoon(12, 18),

  /// 18:00–22:00.
  evening(18, 22);

  const DayPart(this.fromHour, this.toHour);

  final int fromHour;
  final int toHour;

  TimeRange on(DateTime date) =>
      TimeRange(DateTime(date.year, date.month, date.day, fromHour), DateTime(date.year, date.month, date.day, toHour));
}

/// Cât de liberă e o zi, din orele ocupate ale calendarului.
class DayAvailability {
  const DayAvailability._({required this.date, required this.busy, required this.workout});

  /// [busy] pot fi din orice zi și se pot suprapune: se păstrează doar ce cade în [date], unite.
  /// [workout] e intervalul antrenamentului în ziua respectivă (ora din setări, durata din plan).
  factory DayAvailability.of({
    required DateTime date,
    required Iterable<TimeRange> busy,
    required int startMinutes,
    required Duration duration,
  }) {
    final day = dateOnly(date);
    final dayRange = TimeRange(day, WeekSchedule.addDays(day, 1));
    final clipped = [
      for (final b in busy)
        if (b.overlaps(dayRange))
          TimeRange(b.start.isBefore(day) ? day : b.start, b.end.isAfter(dayRange.end) ? dayRange.end : b.end),
    ]..sort((a, b) => a.start.compareTo(b.start));
    final merged = <TimeRange>[];
    for (final b in clipped) {
      if (b.isEmpty) continue;
      final last = merged.isEmpty ? null : merged.last;
      if (last != null && !b.start.isAfter(last.end)) {
        merged[merged.length - 1] = TimeRange(last.start, b.end.isAfter(last.end) ? b.end : last.end);
      } else {
        merged.add(b);
      }
    }
    final start = DateTime(day.year, day.month, day.day, startMinutes ~/ 60, startMinutes % 60);
    return DayAvailability._(date: day, busy: List.unmodifiable(merged), workout: TimeRange(start, start.add(duration)));
  }

  final DateTime date;

  /// Intervalele ocupate din ziua respectivă, unite și în ordine.
  final List<TimeRange> busy;

  /// Intervalul antrenamentului.
  final TimeRange workout;

  /// „Liber la 18:00”.
  bool get freeAtWorkoutTime => conflicts.isEmpty;

  /// „Ocupat 17:30–19:00”: intervalele ocupate care se suprapun cu antrenamentul.
  List<TimeRange> get conflicts => [for (final b in busy) if (b.overlaps(workout)) b];

  bool isFree(TimeRange range) => busy.every((b) => !b.overlaps(range));

  /// Părțile zilei fără nimic ocupat.
  Set<DayPart> get freeParts => {for (final p in DayPart.values) if (isFree(p.on(date))) p};

  /// Nimic ocupat între 06:00 și 22:00.
  bool get freeAllDay => freeParts.length == DayPart.values.length;
}

/// O variantă din „Mută pe altă zi”.
class MoveOption {
  const MoveOption({required this.date, required this.isPlannedDay, this.availability, this.recommended = false});

  final DateTime date;

  /// Ziua pe care e acum sesiunea („Ziua planificată”, „Rămâne azi”).
  final bool isPlannedDay;

  /// `null` dacă „Sugerează zile libere” e oprit (sau calendarul nu poate fi citit).
  final DayAvailability? availability;

  /// „RECOMANDAT”.
  final bool recommended;
}

/// Variantele din „Mută pe altă zi”: ziua de acum și zilele libere din program (vezi
/// [WeekSchedule.moveTargets]), în ordinea datei.
///
/// Cu orele ocupate ([availability]), e recomandată o zi liberă la ora antrenamentului: întâi
/// una fără antrenament în ziua dinainte și în cea de după (pauza dintre antrenamente), altfel
/// prima liberă. Fără ore ocupate nu se recomandă nimic.
abstract final class MoveSuggestions {
  static List<MoveOption> of({
    required WeekSchedule schedule,
    required ScheduleSlot slot,
    Map<DateTime, DayAvailability>? availability,
  }) {
    if (!schedule.canChange(slot)) return const [];
    final targets = schedule.moveTargets(slot);
    final training = {
      for (final s in schedule.slots)
        if (s != slot && s.status != SlotStatus.skipped) s.date,
    };
    bool rested(DateTime d) =>
        !training.contains(WeekSchedule.addDays(d, -1)) && !training.contains(WeekSchedule.addDays(d, 1));
    bool free(DateTime d) => availability?[d]?.freeAtWorkoutTime ?? false;

    DateTime? recommended;
    if (availability != null) {
      final freeTargets = targets.where(free).toList();
      recommended = freeTargets.where(rested).firstOrNull ?? freeTargets.firstOrNull;
    }
    return [
      for (final d in [slot.date, ...targets]..sort())
        MoveOption(
          date: d,
          isPlannedDay: d == slot.date,
          availability: availability?[d],
          recommended: d == recommended,
        ),
    ];
  }
}
