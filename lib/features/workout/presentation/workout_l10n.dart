import '../../../l10n/app_localizations.dart';
import '../../plan/domain/warmup.dart';
import '../domain/workout_hint.dart';

/// O serie: „10 × 20 kg”, „12 rep.”, „30 s”. La gantere, greutatea e pe mână.
String setValue(AppLocalizations l, {required int amount, double? weightKg, required bool hold}) {
  if (weightKg != null) return l.workoutSetRepsWeight(amount, weightKg);
  return hold ? l.secondsShort(amount) : l.repsShort(amount);
}

/// Sfatul de sub steppere.
String hintText(AppLocalizations l, WorkoutHint hint, {required bool hold}) => switch (hint) {
  TestSetHint() => l.workoutHintTest,
  FromTestHint(:final weightKg) => l.workoutHintFromTest(l.weightKg(weightKg)),
  FirstTimeHint() => l.workoutHintFirst,
  LastTimeHint(:final last, :final increase, :final targetAmount, :final targetWeightKg) =>
    (increase ? l.workoutHintIncrease : l.workoutHintKeep)(
      setValue(l, amount: last.amount, weightKg: last.weightKg, hold: hold),
      targetWeightKg != null
          ? l.weightKg(targetWeightKg)
          : (hold ? l.secondsShort(targetAmount) : l.repsShort(targetAmount)),
    ),
};

/// Pașii încălzirii (6 min): cardio-ul ales, apoi mobilitatea.
List<String> warmupSteps(AppLocalizations l, WarmupCardio cardio) => [
  switch (cardio) {
    WarmupCardio.exerciseBike => l.warmupBike,
    WarmupCardio.highKneesMarch => l.warmupHighKnees,
    WarmupCardio.sideSteps => l.warmupSideSteps,
    WarmupCardio.easyMarch => l.warmupEasyMarch,
  },
  l.warmupShoulders,
  l.warmupHips,
  l.warmupSquats,
];

/// „12:48”, „01:30”; peste o oră „1:02:05”.
String clockText(Duration d) {
  final total = d.isNegative ? 0 : d.inSeconds;
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}
