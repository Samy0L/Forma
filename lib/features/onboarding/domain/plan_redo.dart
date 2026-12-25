import '../../../core/time/clock.dart';
import '../../plan/domain/exercise.dart';
import '../../plan/domain/saved_plan.dart';
import '../../plan/domain/start_weight.dart';
import '../../plan/domain/weekly_plan.dart';
import '../../workout/domain/workout_log.dart';

/// „Refă planul” din Profil (RefaPlanul.dc.html, DESIGN-ajustari.md §2): pașii de la echipament se
/// reiau cu valorile de acum, iar planul vechi se încheie abia când cel nou e salvat.
abstract final class PlanRedo {
  /// Forța de pornire din Forță: greutatea și repetările ultimei serii de lucru din istoric („greutățile
  /// la care ai ajuns, ca punct de plecare”); unde nu există, ce era în planul de acum. Exercițiile cu
  /// greutatea corpului nu au greutate de start.
  static Map<ExerciseId, StrengthEntry> strength(PlanInput current, WorkoutHistory history) {
    final reached = <ExerciseId, StrengthEntry>{};
    for (final workout in history.workouts) {
      for (final log in workout.allLogs) {
        final last = log.lastWorkSet;
        final kg = last?.weightKg;
        if (last == null || kg == null) continue;
        // Istoricul e în ordinea datei: ultima serie de lucru rămâne.
        reached[log.exercise] = StrengthEntry(weightKg: kg, reps: last.amount);
      }
    }
    return {...current.strength, ...reached};
  }

  /// Planul nou, cu ce rămâne din cel vechi: setările pozelor de progres (reminderul, intervalul, ziua
  /// aleasă, „doar pe acest telefon”). Fără zi aleasă, ziua vine ca până acum din ultima sesiune foto
  /// (fără poze, din ziua de start, deci a planului nou). Înlocuirile de exerciții nu trec: noul plan
  /// vine din echipamentul nou.
  static SavedPlan next({
    required SavedPlan previous,
    required PlanInput input,
    required int variant,
    required DateTime today,
    required Set<ExerciseId> retired,
  }) => SavedPlan(
    input: input,
    variant: variant,
    startedOn: dateOnly(today),
    photoReminder: previous.photoReminder,
    photoInterval: previous.photoInterval,
    photoDay: previous.photoDay,
    photosLocalOnly: previous.photosLocalOnly,
    retired: retired,
  );
}
