import '../../../core/domain/muscle.dart';
import '../../../core/time/clock.dart';
import '../../plan/domain/exercise.dart';
import '../../plan/domain/saved_plan.dart';
import '../../plan/domain/week_schedule.dart';
import '../../plan/domain/weekday.dart';
import '../../plan/domain/weekly_plan.dart';
import '../../workout/domain/personal_records.dart';
import '../../workout/domain/week_streak.dart';
import '../../workout/domain/workout_log.dart';

export '../../../core/domain/muscle.dart' show MuscleGroup;

/// O zi din banda săptămânii (Lu … Du).
class WeekDayMark {
  const WeekDayMark({
    required this.day,
    required this.isToday,
    required this.done,
    required this.isTraining,
    this.skipped = false,
  });

  final Weekday day;
  final bool isToday;

  /// Un antrenament terminat în ziua respectivă (și unul în plus).
  final bool done;

  /// Zi de antrenament în program (după „Mută pe altă zi”; fără zilele sărite).
  final bool isTraining;

  /// „Sari peste”.
  final bool skipped;
}

/// Mușchii lucrați într-o sesiune: cardul de pe Azi („Picioare, spate” / „Umeri, abdomen”)
/// și harta corpului.
class SessionMuscles {
  SessionMuscles(Iterable<Exercise> exercises) : _exercises = List.unmodifiable(exercises);

  final List<Exercise> _exercises;

  /// Grupele lucrate ca mușchi principali: cele mai multe două.
  List<MuscleGroup> get primaryGroups => _ranked({
    for (final g in MuscleGroup.values)
      g: _exercises.where((e) => e.primaryMuscles.any((m) => MuscleGroup.of(m) == g)).length,
  }).take(2).toList();

  /// Următoarele două grupe (principale sau secundare) care nu sunt deja în [primaryGroups].
  List<MuscleGroup> get secondaryGroups {
    final primary = primaryGroups.toSet();
    return _ranked({
      for (final g in MuscleGroup.values.where((g) => !primary.contains(g)))
        g: _exercises
            .where((e) => [...e.primaryMuscles, ...e.secondaryMuscles].any((m) => MuscleGroup.of(m) == g))
            .length,
    }).take(2).toList();
  }

  /// Pentru harta corpului.
  Set<Muscle> get primaryMuscles => {for (final e in _exercises) ...e.primaryMuscles};

  Set<Muscle> get secondaryMuscles =>
      {for (final e in _exercises) ...e.secondaryMuscles}.difference(primaryMuscles);

  /// Grupele cu măcar un exercițiu, de la cele mai multe la cele mai puține (la egalitate,
  /// în ordinea din [MuscleGroup]).
  static List<MuscleGroup> _ranked(Map<MuscleGroup, int> counts) =>
      [for (final MapEntry(:key, :value) in counts.entries) if (value > 0) key]..sort((a, b) {
        final byCount = counts[b]!.compareTo(counts[a]!);
        return byCount != 0 ? byCount : a.index.compareTo(b.index);
      });
}

/// Sesiunea din cardul mare: azi sau următoarea zi de antrenament.
class NextSession {
  NextSession({required this.session, required this.on})
    : muscles = SessionMuscles([for (final p in session.exercises) p.exercise]);

  final PlannedSession session;

  /// Ziua în care e (azi sau o zi viitoare).
  final DateTime on;

  final SessionMuscles muscles;

  int get exerciseCount => session.exercises.length;
}

/// Tot ce arată ecranul Azi (Azi.dc.html), calculat din plan și istoric.
class TodaySummary {
  const TodaySummary({
    required this.today,
    required this.week,
    required this.streak,
    required this.recordsThisMonth,
    required this.lastRecord,
    required this.workoutsLast4Weeks,
    required this.plannedLast4Weeks,
    required this.next,
    required this.open,
    required this.photoReminder,
    this.todaySkipped = false,
  });

  factory TodaySummary.compute({
    required SavedPlan saved,
    required WeeklyPlan plan,
    required WorkoutHistory history,
    required DateTime now,
    DateTime? nextPhotos,
    ScheduleChanges? changes,
  }) {
    final today = dateOnly(now);
    final done = history.counted.toList();
    final doneDays = history.doneDays;
    final schedule = WeekSchedule.of(
      plan: plan,
      changes: changes ?? ScheduleChanges.none,
      week: today,
      today: today,
      plannedDoneDays: history.plannedDoneDays,
    );

    final week = [
      for (final day in Weekday.values)
        () {
          final date = _addDays(schedule.monday, day.index);
          final slot = schedule.slotOn(date);
          return WeekDayMark(
            day: day,
            isToday: day == Weekday.of(today),
            done: doneDays.contains(date),
            isTraining: slot != null && slot.status != SlotStatus.skipped,
            skipped: slot?.status == SlotStatus.skipped,
          );
        }(),
    ];

    final records = PersonalRecords.of(history);
    final thisMonth = [
      for (final r in records)
        if (r.on.year == today.year && r.on.month == today.month) r,
    ];

    final windowStart = _addDays(today, -(_windowDays - 1));
    final recent = done.where((w) => !dateOnly(w.startedAt).isBefore(windowStart)).length;

    return TodaySummary(
      today: today,
      week: week,
      streak: StreakStatus.of(
        doneDays: doneDays,
        skippedDays: (changes ?? ScheduleChanges.none).skips,
        today: today,
        sessionsLeftThisWeek: schedule.nextPlanned() != null,
      ),
      recordsThisMonth: thisMonth.length,
      lastRecord: thisMonth.isEmpty ? null : thisMonth.last,
      workoutsLast4Weeks: recent,
      plannedLast4Weeks: plan.input.days.length * 4,
      next: nextSession(plan, today: today, changes: changes, plannedDoneDays: history.plannedDoneDays),
      open: history.open,
      photoReminder: saved.photoReminder ? nextPhotos : null,
      todaySkipped: schedule.skippedToday != null,
    );
  }

  static const int _windowDays = 28;

  final DateTime today;

  /// Lu … Du, săptămâna curentă.
  final List<WeekDayMark> week;

  /// „4 săpt. la rând” și pauza („Pauză folosită · următoarea disponibilă din …”).
  final StreakStatus streak;

  int get streakWeeks => streak.weeks;

  /// Lunea de la care se poate folosi din nou o pauză; `null` dacă pauza e disponibilă.
  DateTime? get nextPauseFrom => streak.nextPauseFrom(today);

  /// „Recorduri în decembrie” și „ultimul: presă piept 20 kg”.
  final int recordsThisMonth;
  final PersonalRecord? lastRecord;

  /// „9 / 12 în ultimele 4 săptămâni”.
  final int workoutsLast4Weeks;
  final int plannedLast4Weeks;

  /// `null` dacă planul nu are nicio zi de antrenament.
  final NextSession? next;

  /// Antrenamentul neterminat („Continuă antrenamentul”).
  final WorkoutLog? open;

  /// Azi a fost „Sari peste” (AziSarit.dc.html): rândul cu „Anulează” și cardul „Azi · zi liberă”,
  /// cu [next] ca sesiunea cu care se reia. Doar azi, până la miezul nopții.
  final bool todaySkipped;

  /// Ziua următoarelor poze ([nextPhotos], vezi `PhotoSchedule`); `null` dacă reminderul e oprit
  /// sau dacă pozele încă se citesc.
  final DateTime? photoReminder;

  int? get daysToPhotos => photoReminder == null ? null : daysBetween(today, photoReminder!);

  /// Sesiunea de azi dacă azi are una nefăcută; altfel următoarea, din programul săptămânii
  /// (cu mutările și săriturile) sau din săptămâna următoare. [fromTomorrow]: după antrenamentul
  /// de azi (rezumatul de la final).
  static NextSession? nextSession(
    WeeklyPlan plan, {
    required DateTime today,
    ScheduleChanges? changes,
    Set<DateTime> plannedDoneDays = const {},
    bool fromTomorrow = false,
  }) {
    if (plan.sessions.isEmpty) return null;
    final day = dateOnly(today);
    final from = fromTomorrow ? _addDays(day, 1) : day;
    for (final week in [day, _addDays(day, 7)]) {
      final slot = WeekSchedule.of(
        plan: plan,
        changes: changes ?? ScheduleChanges.none,
        week: week,
        today: day,
        plannedDoneDays: plannedDoneDays,
      ).nextPlanned(from: from);
      if (slot != null) return NextSession(session: slot.session!, on: slot.date);
    }
    return null;
  }


  static DateTime _addDays(DateTime date, int days) => DateTime(date.year, date.month, date.day + days);
}
