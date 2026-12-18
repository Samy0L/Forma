import '../../plan/domain/start_weight.dart';
import 'progression.dart';
import 'workout_log.dart';

/// Sfatul de sub steppere în Ghidat („Data trecută: 10 × 17,5 kg. Azi urcăm la 20 kg.”).
sealed class WorkoutHint {
  const WorkoutHint();

  /// Sfatul pentru exercițiul [log], cu ținta [target] calculată la pornire.
  static WorkoutHint of({required ExerciseLog log, required ExerciseTarget target, required double? stepKg}) {
    if (log.testPending) return const TestSetHint();
    SetLog? test;
    for (final s in log.sets) {
      if (s.kind == SetKind.test) test = s;
    }
    final testKg = test?.weightKg;
    if (test != null && testKg != null && stepKg != null) {
      return FromTestHint(StartWeight.fromTestSet(weightKg: testKg, reps: test.amount, stepKg: stepKg));
    }
    final last = target.last;
    if (last == null) return const FirstTimeHint();
    return LastTimeHint(
      last: last,
      increase: target.reason == TargetReason.increase,
      targetAmount: target.amount,
      targetWeightKg: target.weightKg,
    );
  }
}

/// Setul de test e următorul: câte repetări poți, cu 1–2 în rezervă.
final class TestSetHint extends WorkoutHint {
  const TestSetHint();
}

/// După setul de test: greutatea de lucru calculată din el.
final class FromTestHint extends WorkoutHint {
  const FromTestHint(this.weightKg);

  final double weightKg;
}

/// Prima dată la exercițiu.
final class FirstTimeHint extends WorkoutHint {
  const FirstTimeHint();
}

/// Ce s-a făcut data trecută și ținta de azi (urcăm sau rămânem).
final class LastTimeHint extends WorkoutHint {
  const LastTimeHint({required this.last, required this.increase, required this.targetAmount, this.targetWeightKg});

  final SetLog last;
  final bool increase;
  final int targetAmount;

  /// `null` la greutatea corpului (ținta e în repetări sau secunde).
  final double? targetWeightKg;
}
