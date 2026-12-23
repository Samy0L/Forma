import '../../../core/time/clock.dart';
import '../../plan/domain/saved_plan.dart';
import '../../plan/domain/week_schedule.dart';
import '../../plan/domain/weekday.dart';
import '../../plan/domain/weekly_plan.dart';
import '../../workout/domain/personal_records.dart';
import '../../workout/domain/week_streak.dart';
import '../../workout/domain/workout_log.dart';

/// O zi din calendarul de pe Progres.
class CalendarDay {
  const CalendarDay({
    required this.date,
    required this.isToday,
    required this.isFuture,
    required this.planned,
    this.workoutId,
  });

  final DateTime date;
  final bool isToday;

  /// După azi.
  final bool isFuture;

  /// Zi de antrenament din plan, după azi („Planificat”), cu mutările și săriturile din săptămâna
  /// curentă. Zilele ratate din trecut nu se marchează.
  final bool planned;

  /// Ultimul antrenament din ziua asta care contează („Făcut”); îl deschide atingerea zilei.
  final String? workoutId;

  bool get done => workoutId != null;
}

/// Tot ce arată ecranul Progres (Progres.dc.html) pentru o lună, calculat din plan și istoric.
///
/// Titlul („Decembrie 2026”), antrenamentele și recordurile noi sunt ale lunii din calendar;
/// seria și recordurile personale sunt cele de azi.
class ProgressSummary {
  const ProgressSummary({
    required this.month,
    required this.today,
    required this.days,
    required this.workouts,
    required this.newRecords,
    required this.streakWeeks,
    required this.records,
    required this.firstMonth,
    required this.lastMonth,
  });

  /// [month] e luna cerută (orice zi din ea); se aduce între [firstMonth] și [lastMonth].
  factory ProgressSummary.compute({
    required SavedPlan saved,
    required WeeklyPlan plan,
    required WorkoutHistory history,
    required DateTime month,
    required DateTime now,
    ScheduleChanges? changes,
  }) {
    final today = dateOnly(now);
    final schedule = changes ?? ScheduleChanges.none;
    // Săptămâna curentă, cu mutările și săriturile; după ea, zilele din plan.
    final week = WeekSchedule.of(
      plan: plan,
      changes: schedule,
      week: today,
      today: today,
      plannedDoneDays: history.plannedDoneDays,
    );
    final first = firstMonthOf(saved: saved, history: history);
    final last = DateTime(today.year, today.month + 1);
    final shown = clampMonth(monthOf(month), first, last);

    final workoutByDay = <DateTime, String>{
      for (final w in history.counted) dateOnly(w.startedAt): w.id, // ultimul din zi rămâne
    };
    final trainingDays = plan.input.days;
    bool planned(DateTime date) {
      if (!date.isAfter(today)) return false;
      if (!date.isAfter(week.sunday)) return week.slotOn(date)?.status == SlotStatus.planned;
      return trainingDays.contains(Weekday.of(date));
    }

    final length = DateTime(shown.year, shown.month + 1, 0).day;
    final days = [
      for (var d = 1; d <= length; d++)
        _day(DateTime(shown.year, shown.month, d), today: today, planned: planned, workoutByDay: workoutByDay),
    ];

    final records = PersonalRecords.of(history);
    return ProgressSummary(
      month: shown,
      today: today,
      days: days,
      workouts: history.counted.where((w) => _inMonth(w.startedAt, shown)).length,
      newRecords: records.where((r) => _inMonth(r.on, shown)).length,
      streakWeeks: StreakStatus.of(doneDays: history.doneDays, skippedDays: schedule.skips, today: today).weeks,
      records: PersonalRecords.current(records),
      firstMonth: first,
      lastMonth: last,
    );
  }

  /// Prima zi a lunii din calendar.
  final DateTime month;
  final DateTime today;

  /// Zilele lunii, de la 1.
  final List<CalendarDay> days;

  /// „6 antrenamente” în luna din calendar (doar cele care contează).
  final int workouts;

  /// „3 recorduri noi” în luna din calendar.
  final int newRecords;

  /// „4 săpt. serie la rând”, de azi (nu depinde de luna din calendar).
  final int streakWeeks;

  /// Recordul actual al fiecărui exercițiu, cel mai recent primul (primele 3 pe ecran, toate în „Toate”).
  final List<PersonalRecord> records;

  /// Limitele navigării: luna în care a început planul (sau primul antrenament, dacă e mai vechi)
  /// și luna de după cea curentă.
  final DateTime firstMonth;
  final DateTime lastMonth;

  bool get hasPrevious => month.isAfter(firstMonth);
  bool get hasNext => month.isBefore(lastMonth);

  DateTime get previousMonth => DateTime(month.year, month.month - 1);
  DateTime get nextMonth => DateTime(month.year, month.month + 1);

  /// Câte celule goale sunt înainte de ziua 1 într-un calendar care începe lunea.
  int get leadingBlanks => month.weekday - DateTime.monday;

  /// Celulele calendarului, rând cu rând (Lu … Du): `null` = celulă goală. Ultimul rând se
  /// completează până la 7.
  List<CalendarDay?> get cells {
    final cells = <CalendarDay?>[for (var i = 0; i < leadingBlanks; i++) null, ...days];
    while (cells.length % DateTime.daysPerWeek != 0) {
      cells.add(null);
    }
    return cells;
  }

  static DateTime monthOf(DateTime date) => DateTime(date.year, date.month);

  static DateTime clampMonth(DateTime month, DateTime first, DateTime last) {
    if (month.isBefore(first)) return first;
    if (month.isAfter(last)) return last;
    return month;
  }

  /// Luna în care a început planul sau, dacă e mai vechi, luna primului antrenament.
  static DateTime firstMonthOf({required SavedPlan saved, required WorkoutHistory history}) {
    final start = monthOf(saved.startedOn);
    if (history.workouts.isEmpty) return start;
    final firstWorkout = monthOf(history.workouts.first.startedAt);
    return firstWorkout.isBefore(start) ? firstWorkout : start;
  }

  static bool _inMonth(DateTime moment, DateTime month) => moment.year == month.year && moment.month == month.month;

  static CalendarDay _day(
    DateTime date, {
    required DateTime today,
    required bool Function(DateTime) planned,
    required Map<DateTime, String> workoutByDay,
  }) {
    final isFuture = date.isAfter(today);
    return CalendarDay(
      date: date,
      isToday: date == today,
      isFuture: isFuture,
      planned: planned(date),
      workoutId: workoutByDay[date],
    );
  }
}
