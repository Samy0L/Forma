import '../../../core/domain/muscle.dart';
import '../../../core/time/clock.dart';
import '../../plan/domain/exercise.dart';
import '../../plan/domain/saved_plan.dart';
import '../../plan/domain/weekday.dart';
import '../../plan/domain/weekly_plan.dart';
import '../../workout/domain/workout_log.dart';

/// Grupele din cardul de azi („Picioare, spate”).
enum MuscleGroup {
  legs,
  back,
  chest,
  shoulders,
  arms,
  abs;

  static MuscleGroup of(Muscle muscle) => switch (muscle) {
    Muscle.glutes || Muscle.hips || Muscle.quads || Muscle.hamstrings || Muscle.calves => legs,
    Muscle.upperBack || Muscle.lowerBack => back,
    Muscle.chest => chest,
    Muscle.shoulders => shoulders,
    Muscle.biceps || Muscle.triceps || Muscle.forearms => arms,
    Muscle.abs => abs,
  };
}

/// O zi din banda săptămânii (Lu … Du).
class WeekDayMark {
  const WeekDayMark({required this.day, required this.isToday, required this.done, required this.isTraining});

  final Weekday day;
  final bool isToday;

  /// Un antrenament terminat în ziua respectivă.
  final bool done;

  /// Zi de antrenament în plan.
  final bool isTraining;
}

/// Un record: mai greu ca oricând la un exercițiu (la greutatea corpului: mai multe repetări
/// sau secunde). Prima dată la un exercițiu nu e record.
class PersonalRecord {
  const PersonalRecord({required this.exercise, required this.on, this.weightKg, required this.amount});

  final ExerciseId exercise;
  final DateTime on;

  /// `null` la greutatea corpului; atunci recordul e [amount].
  final double? weightKg;
  final int amount;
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
    required this.streakWeeks,
    required this.recordsThisMonth,
    required this.lastRecord,
    required this.workoutsLast4Weeks,
    required this.plannedLast4Weeks,
    required this.next,
    required this.open,
    required this.photoReminder,
  });

  factory TodaySummary.compute({
    required SavedPlan saved,
    required WeeklyPlan plan,
    required WorkoutHistory history,
    required DateTime now,
  }) {
    final today = dateOnly(now);
    final done = [for (final w in history.workouts) if (w.counts) w];
    final doneDays = {for (final w in done) dateOnly(w.startedAt)};

    final monday = today.subtract(Duration(days: today.weekday - DateTime.monday));
    final week = [
      for (final day in Weekday.values)
        WeekDayMark(
          day: day,
          isToday: day == Weekday.of(today),
          done: doneDays.contains(_addDays(monday, day.index)),
          isTraining: plan.input.days.contains(day),
        ),
    ];

    final records = recordsIn(history);
    final thisMonth = [
      for (final r in records)
        if (r.on.year == today.year && r.on.month == today.month) r,
    ];

    final windowStart = _addDays(today, -(_windowDays - 1));
    final recent = done.where((w) => !dateOnly(w.startedAt).isBefore(windowStart)).length;

    return TodaySummary(
      today: today,
      week: week,
      streakWeeks: streak(doneDays, today),
      recordsThisMonth: thisMonth.length,
      lastRecord: thisMonth.isEmpty ? null : thisMonth.last,
      workoutsLast4Weeks: recent,
      plannedLast4Weeks: plan.input.days.length * 4,
      next: nextSession(plan, today: today, doneToday: doneDays.contains(today)),
      open: history.open,
      photoReminder: saved.monthlyReminder ? nextPhotoDay(today) : null,
    );
  }

  static const int _windowDays = 28;

  final DateTime today;

  /// Lu … Du, săptămâna curentă.
  final List<WeekDayMark> week;

  /// „4 săpt. la rând”.
  final int streakWeeks;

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

  /// Ziua pozelor lunare (1 ale lunii); `null` dacă reminderul e oprit.
  final DateTime? photoReminder;

  int? get daysToPhotos => photoReminder == null ? null : daysBetween(today, photoReminder!);

  /// Săptămâni consecutive (luni–duminică) cu măcar un antrenament. Săptămâna curentă nu rupe
  /// seria cât timp nu s-a terminat.
  static int streak(Set<DateTime> doneDays, DateTime today) {
    final weeks = {for (final d in doneDays) _weekIndex(d)};
    var week = _weekIndex(today);
    if (!weeks.contains(week)) week--;
    var count = 0;
    while (weeks.contains(week)) {
      count++;
      week--;
    }
    return count;
  }

  /// Recordurile, în ordine cronologică (data antrenamentului). Doar seriile de lucru, câte unul
  /// pe exercițiu și antrenament.
  static List<PersonalRecord> recordsIn(WorkoutHistory history) {
    final best = <ExerciseId, (double?, int)>{};
    final records = <PersonalRecord>[];
    for (final workout in history.workouts) {
      final perExercise = <ExerciseId, (double?, int)>{};
      for (final log in workout.allLogs) {
        for (final set in log.workSets) {
          final current = perExercise[log.exercise];
          final candidate = (set.weightKg, set.amount);
          if (current == null || isBetter(candidate, current)) perExercise[log.exercise] = candidate;
        }
      }
      for (final MapEntry(key: id, value: top) in perExercise.entries) {
        final previous = best[id];
        if (previous == null || isBetter(top, previous)) {
          best[id] = top;
          if (previous != null) {
            records.add(PersonalRecord(exercise: id, on: workout.startedAt, weightKg: top.$1, amount: top.$2));
          }
        }
      }
    }
    return records;
  }

  /// [a] bate recordul [b]? Cu greutate: doar greutatea mai mare contează. Fără greutate:
  /// mai multe repetări/secunde. Folosit și de rezumatul de la finalul antrenamentului.
  static bool isBetter((double?, int) a, (double?, int) b) {
    final (aw, aa) = a;
    final (bw, ba) = b;
    if (aw != null || bw != null) return (aw ?? 0) > (bw ?? 0);
    return aa > ba;
  }

  /// Sesiunea de azi dacă azi e zi de antrenament și nu e făcută; altfel următoarea.
  static NextSession? nextSession(WeeklyPlan plan, {required DateTime today, required bool doneToday}) {
    if (plan.sessions.isEmpty) return null;
    final byDay = {for (final s in plan.sessions) s.day: s};
    for (var offset = doneToday ? 1 : 0; offset <= 7; offset++) {
      final date = _addDays(today, offset);
      final session = byDay[Weekday.of(date)];
      if (session != null) return NextSession(session: session, on: date);
    }
    return null;
  }

  /// 1 ale lunii următoare; azi dacă azi e 1.
  static DateTime nextPhotoDay(DateTime today) =>
      today.day == 1 ? today : DateTime(today.year, today.month + 1);

  static DateTime _addDays(DateTime date, int days) => DateTime(date.year, date.month, date.day + days);

  /// Numărul săptămânii (luni–duminică) de la o dată fixă; nu depinde de ora de vară.
  static int _weekIndex(DateTime date) {
    final days = daysBetween(DateTime(2001), date); // 1 ian. 2001 a fost luni.
    return (days / 7).floor();
  }
}
