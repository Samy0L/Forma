import '../../plan/domain/exercise.dart';
import '../../plan/domain/exercise_catalog.dart';
import '../../plan/domain/start_weight.dart';
import '../../plan/domain/week_schedule.dart';
import '../../plan/domain/weekly_plan.dart';
import '../../today/domain/today_summary.dart';
import 'personal_records.dart';
import 'workout_log.dart';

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
    ScheduleChanges? changes,
  }) {
    return WorkoutSummary(
      log: log,
      minutes: minutesOf(log.activeTime),
      sets: log.allLogs.fold(0, (sum, e) => sum + e.workSetCount),
      volumeKg: volumeOf(log),
      records: recordsOf(log, history),
      // După un antrenament în plus, sesiunea planificată de azi rămâne de făcut.
      next: TodaySummary.nextSession(
        plan,
        today: today,
        changes: changes,
        plannedDoneDays: history.plannedDoneDays,
        fromTomorrow: !log.isExtra,
      ),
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
  final List<PersonalRecord> records;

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

  /// Recordurile bătute în [log]: aceleași ca pe Azi și în Progres (prima dată la un exercițiu
  /// nu e record, iar cu greutate contează doar greutatea). Antrenamentele de după nu contează.
  /// [history] trebuie să conțină [log].
  static List<PersonalRecord> recordsOf(WorkoutLog log, WorkoutHistory history) => [
    for (final r in PersonalRecords.of(history))
      if (r.workoutId == log.id) r,
  ];
}
