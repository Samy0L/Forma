import '../../plan/domain/exercise.dart';
import 'workout_log.dart';

/// Un record: mai greu ca oricând la un exercițiu (la greutatea corpului: mai multe repetări
/// sau secunde), cu recordul de dinainte (pentru „+5 kg”). Prima dată la un exercițiu nu e record.
class PersonalRecord {
  const PersonalRecord({
    required this.exercise,
    required this.workoutId,
    required this.on,
    this.weightKg,
    required this.amount,
    this.previousWeightKg,
    required this.previousAmount,
  });

  final ExerciseId exercise;

  /// Antrenamentul în care a fost bătut.
  final String workoutId;

  /// Când a început antrenamentul respectiv.
  final DateTime on;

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

/// Recordurile din istoric (Azi, Progres, ecranul de final).
abstract final class PersonalRecords {
  /// Toate recordurile, în ordine cronologică (data antrenamentului). Doar seriile de lucru,
  /// cel mult unul pe exercițiu și antrenament; în același antrenament, în ordinea exercițiilor.
  /// Antrenamentele deschise contează și ele.
  static List<PersonalRecord> of(WorkoutHistory history) {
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
            records.add(
              PersonalRecord(
                exercise: id,
                workoutId: workout.id,
                on: workout.startedAt,
                weightKg: top.$1,
                amount: top.$2,
                previousWeightKg: previous.$1,
                previousAmount: previous.$2,
              ),
            );
          }
        }
      }
    }
    return records;
  }

  /// Recordul actual al fiecărui exercițiu (ultimul bătut), de la cel mai recent la cel mai vechi;
  /// în același antrenament, în ordinea exercițiilor. [records] e lista cronologică din [of].
  static List<PersonalRecord> current(List<PersonalRecord> records) {
    final latest = <ExerciseId, int>{};
    for (var i = 0; i < records.length; i++) {
      latest[records[i].exercise] = i;
    }
    final indices = latest.values.toList()
      ..sort((a, b) {
        final byDate = records[b].on.compareTo(records[a].on);
        return byDate != 0 ? byDate : a.compareTo(b);
      });
    return [for (final i in indices) records[i]];
  }

  /// [a] bate recordul [b]? Cu greutate: doar greutatea mai mare contează. Fără greutate:
  /// mai multe repetări/secunde.
  static bool isBetter((double?, int) a, (double?, int) b) {
    final (aw, aa) = a;
    final (bw, ba) = b;
    if (aw != null || bw != null) return (aw ?? 0) > (bw ?? 0);
    return aa > ba;
  }
}
