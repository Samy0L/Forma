import '../../../l10n/app_localizations.dart';
import '../../exercise/presentation/exercise_l10n.dart';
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
    WarmupCardio.treadmillWalk => l.warmupTreadmill,
    WarmupCardio.highKneesMarch => l.warmupHighKnees,
    WarmupCardio.sideSteps => l.warmupSideSteps,
    WarmupCardio.easyMarch => l.warmupEasyMarch,
  },
  l.warmupShoulders,
  l.warmupHips,
  l.warmupSquats,
];

/// Numele din „Altă variantă”.
String warmupName(AppLocalizations l, WarmupCardio cardio) => switch (cardio) {
  WarmupCardio.exerciseBike => l.warmupBikeName,
  WarmupCardio.treadmillWalk => l.warmupTreadmillName,
  WarmupCardio.highKneesMarch => l.warmupHighKneesName,
  WarmupCardio.sideSteps => l.warmupSideStepsName,
  WarmupCardio.easyMarch => l.warmupEasyMarchName,
};

/// Ghidul variantei (ro/en, de verificat de un antrenor: LANSARE.md).
ExerciseGuide warmupGuide(AppLocalizations l, WarmupCardio cardio) => switch (cardio) {
  WarmupCardio.exerciseBike => ExerciseGuide(
    steps: [l.warmupBikeStep1, l.warmupBikeStep2, l.warmupBikeStep3],
    mistake: l.warmupBikeMistake,
  ),
  WarmupCardio.treadmillWalk => ExerciseGuide(
    steps: [l.warmupTreadmillStep1, l.warmupTreadmillStep2, l.warmupTreadmillStep3],
    mistake: l.warmupTreadmillMistake,
  ),
  WarmupCardio.highKneesMarch => ExerciseGuide(
    steps: [l.warmupHighKneesStep1, l.warmupHighKneesStep2, l.warmupHighKneesStep3],
    mistake: l.warmupHighKneesMistake,
  ),
  WarmupCardio.sideSteps => ExerciseGuide(
    steps: [l.warmupSideStepsStep1, l.warmupSideStepsStep2, l.warmupSideStepsStep3],
    mistake: l.warmupSideStepsMistake,
  ),
  WarmupCardio.easyMarch => ExerciseGuide(
    steps: [l.warmupEasyMarchStep1, l.warmupEasyMarchStep2, l.warmupEasyMarchStep3],
    mistake: l.warmupEasyMarchMistake,
  ),
};

/// „12:48”, „01:30”; peste o oră „1:02:05”.
String clockText(Duration d) {
  final total = d.isNegative ? 0 : d.inSeconds;
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}
