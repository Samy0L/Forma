import '../../plan/domain/exercise.dart';
import '../../plan/domain/weekly_plan.dart';
import 'workout_log.dart';

/// De ce are exercițiul ținta de azi (pentru sfatul din Ghidat).
enum TargetReason {
  /// Prima dată la exercițiu: greutatea de start din plan.
  firstTime,

  /// „Nu știu încă”: începe cu setul de test.
  testSet,

  /// Toate repetările în ultimele 2 antrenamente: urcăm („Azi urcăm la 20 kg”).
  increase,

  /// Rămânem la ce a fost data trecută.
  keep,
}

/// Ce se face azi la un exercițiu.
class ExerciseTarget {
  const ExerciseTarget({
    required this.sets,
    required this.amount,
    this.weightKg,
    this.testSet = false,
    required this.reason,
    this.last,
  });

  final int sets;

  /// Repetări sau secunde.
  final int amount;

  /// Pe mână la gantere; `null` la greutatea corpului.
  final double? weightKg;
  final bool testSet;
  final TargetReason reason;

  /// Ultima serie de lucru de data trecută („Data trecută: 10 × 17,5 kg”).
  final SetLog? last;

  ExerciseLog toLog({ExerciseId? replacedFrom, required ExerciseId exercise}) => ExerciseLog(
    exercise: exercise,
    replacedFrom: replacedFrom,
    targetSets: sets,
    targetAmount: amount,
    targetWeightKg: weightKg,
    testSet: testSet,
  );
}

/// Progresia automată (DESIGN.md §5): toate repetările făcute în 2 antrenamente consecutive
/// cu aceeași greutate → următorul antrenament urcă cu pasul aparatului (+2,5 kg; 5 kg la presa
/// de picioare; 2 kg la gantere).
///
/// Fără greutăți, aceeași regulă crește ținta: +1 repetare sau +5 s la menținere.
/// Mobilitatea nu progresează.
abstract final class Progression {
  static const int consecutiveSessions = 2;
  static const int repStep = 1;
  static const int holdStepSeconds = 5;

  static ExerciseTarget target({required PlannedExercise planned, required List<ExerciseLog> history}) {
    final exercise = planned.exercise;
    final prescription = planned.prescription;
    final sets = prescription.sets;
    final baseAmount = switch (prescription.dose) {
      RepsDose(:final reps) => reps,
      HoldDose(:final seconds) => seconds,
    };
    final step = exercise.load.stepKg;
    final plannedKg = switch (planned.load) {
      WeightLoad(:final kg) => kg,
      BodyweightLoad() => null,
    };

    if (history.isEmpty) {
      final test = step != null && planned.testSetFirst;
      return ExerciseTarget(
        sets: sets,
        amount: baseAmount,
        weightKg: plannedKg,
        testSet: test,
        reason: test ? TargetReason.testSet : TargetReason.firstTime,
      );
    }

    final last = history.last;
    final previous = history.length >= consecutiveSessions ? history[history.length - 2] : null;
    final bothComplete = previous != null && last.isComplete && previous.isComplete;

    if (step == null) {
      // Greutatea corpului: ținta crește după 2 antrenamente complete la aceeași țintă.
      final increase = !exercise.isMobility && bothComplete && previous.targetAmount == last.targetAmount;
      final amountStep = prescription.dose is HoldDose ? holdStepSeconds : repStep;
      return ExerciseTarget(
        sets: sets,
        amount: increase ? last.targetAmount + amountStep : _atLeast(last.targetAmount, baseAmount),
        reason: increase ? TargetReason.increase : TargetReason.keep,
        last: last.lastWorkSet,
      );
    }

    final weight = last.workingWeightKg ?? plannedKg ?? 0;
    final increase = bothComplete && previous.workingWeightKg == weight;
    return ExerciseTarget(
      sets: sets,
      amount: baseAmount,
      weightKg: increase ? weight + step : weight,
      reason: increase ? TargetReason.increase : TargetReason.keep,
      last: last.lastWorkSet,
    );
  }

  /// Ținta nu scade sub prescripție (ex. dacă obiectivul s-a schimbat între timp).
  static int _atLeast(int amount, int minimum) => amount < minimum ? minimum : amount;
}
