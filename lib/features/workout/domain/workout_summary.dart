import '../../plan/domain/exercise.dart';
import '../../plan/domain/exercise_catalog.dart';
import '../../plan/domain/start_weight.dart';
import '../../plan/domain/weekly_plan.dart';
import '../../today/domain/today_summary.dart';
import 'workout_log.dart';

/// Un record bătut în antrenamentul de azi, cu recordul de dinainte (pentru „+2,5 kg”).
class NewRecord {
  const NewRecord({
    required this.exercise,
    this.weightKg,
    required this.amount,
    this.previousWeightKg,
    required this.previousAmount,
  });

  final ExerciseId exercise;

  /// Pe mână la gantere; `null` la greutatea corpului (atunci recordul e [amount]).
  final double? weightKg;

  /// Repetări sau secunde.
  final int amount;

  final double? previousWeightKg;
  final int previousAmount;

  /// Cu cât e mai bun: kg dacă recordul are greutate, altfel repetări/secunde (vezi [amountDelta]).
  double? get weightDeltaKg => weightKg == null ? null : weightKg! - (previousWeightKg ?? 0);

  int get amountDelta => amount - previousAmount;
}

/// Rezumatul de la finalul antrenamentului: durata, seriile, volumul, recordurile noi
/// și antrenamentul următor din plan.
class WorkoutSummary {
  const WorkoutSummary({
    required this.log,
    required this.minutes,
    required this.sets,
    required this.volumeKg,
    required this.records,
    required this.next,
  });

  /// [history] conține deja antrenamentul terminat [log]; [today] e ziua în care se arată
  /// rezumatul (antrenamentul de azi e făcut, deci următorul e de mâine încolo).
  factory WorkoutSummary.of({
    required WorkoutLog log,
    required WorkoutHistory history,
    required WeeklyPlan plan,
    required DateTime today,
  }) {
    return WorkoutSummary(
      log: log,
      minutes: minutesOf(log.activeTime),
      sets: log.allLogs.fold(0, (sum, e) => sum + e.workSetCount),
      volumeKg: volumeOf(log),
      records: recordsOf(log, history),
      next: TodaySummary.nextSession(plan, today: today, doneToday: true),
    );
  }

  final WorkoutLog log;

  /// Timpul cât a stat deschis ecranul Ghidat, rotunjit la minut.
  final int minutes;

  /// Seriile de lucru făcute (fără setul de test), inclusiv la exercițiile înlocuite pe parcurs.
  final int sets;

  /// Greutate × repetări pe seriile de lucru, în kg.
  final double volumeKg;

  /// În ordinea exercițiilor din antrenament.
  final List<NewRecord> records;

  /// `null` dacă planul n-are nicio sesiune.
  final NextSession? next;

  static int minutesOf(Duration activeTime) => (activeTime.inSeconds / 60).round();

  /// Suma greutate × repetări pe seriile de lucru. La gantere pereche greutatea e pe mână,
  /// deci se numără ambele mâini; la exercițiile „pe fiecare parte”, ambele părți.
  /// Menținerile (plank) și greutatea corpului nu intră; nici setul de test.
  static double volumeOf(WorkoutLog log) {
    var total = 0.0;
    for (final e in log.allLogs) {
      final exercise = ExerciseCatalog.byId(e.exercise);
      if (exercise.prescription.dose is HoldDose) continue;
      final hands = exercise.load == LoadKind.dumbbellPair ? 2 : 1;
      final sides = exercise.prescription.perSide ? 2 : 1;
      for (final s in e.workSets) {
        final w = s.weightKg;
        if (w != null) total += w * hands * sides * s.amount;
      }
    }
    return total;
  }

  /// Exercițiile din [log] la care cea mai bună serie de lucru bate tot ce s-a făcut înainte.
  /// Ca pe Azi: prima dată la un exercițiu nu e record, iar cu greutate contează doar greutatea.
  static List<NewRecord> recordsOf(WorkoutLog log, WorkoutHistory history) {
    final records = <NewRecord>[];
    final seen = <ExerciseId>{};
    for (final e in log.allLogs) {
      if (!seen.add(e.exercise)) continue;
      final today = _best(log.allLogs.where((x) => x.exercise == e.exercise));
      final before = _best([
        for (final w in history.workouts)
          if (w.id != log.id && w.startedAt.isBefore(log.startedAt))
            for (final x in w.allLogs)
              if (x.exercise == e.exercise) x,
      ]);
      if (today == null || before == null || !TodaySummary.isBetter(today, before)) continue;
      records.add(
        NewRecord(
          exercise: e.exercise,
          weightKg: today.$1,
          amount: today.$2,
          previousWeightKg: before.$1,
          previousAmount: before.$2,
        ),
      );
    }
    return records;
  }

  /// Cea mai bună serie de lucru (greutate, repetări/secunde); `null` fără serii de lucru.
  static (double?, int)? _best(Iterable<ExerciseLog> logs) {
    (double?, int)? best;
    for (final e in logs) {
      for (final s in e.workSets) {
        final candidate = (s.weightKg, s.amount);
        if (best == null || TodaySummary.isBetter(candidate, best)) best = candidate;
      }
    }
    return best;
  }
}
