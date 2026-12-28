import '../../plan/domain/exercise.dart';
import '../../plan/domain/exercise_catalog.dart';
import '../../plan/domain/start_weight.dart';
import '../../plan/domain/weekly_plan.dart';
import 'progression.dart';
import 'warmup_set.dart';
import 'workout_log.dart';

/// Unde e antrenamentul ghidat.
enum WorkoutPhase {
  /// Pasul de încălzire, înainte de primul exercițiu (6 min).
  warmup,

  /// Seriile exercițiului curent (cu pauza de 90 s între ele).
  exercise,

  /// Toate exercițiile sunt gata sau antrenamentul a fost încheiat.
  finished,
}

/// Antrenamentul ghidat (Ghidat.dc.html, DESIGN.md §5) ca mașină de stări.
///
/// Starea e imuabilă: fiecare acțiune întoarce o stare nouă. Ce s-a făcut stă în [log]
/// (se salvează în istoric); restul (exercițiul curent, stepperele, pauza) e starea ecranului.
/// Timpul vine din afară (`now`), deci pauza și cronometrele rămân corecte și după ce
/// aplicația a stat în fundal.
class GuidedWorkout {
  const GuidedWorkout._({
    required this.log,
    required this.current,
    required this.weightKg,
    required this.amount,
    required this.openedAt,
    this.restEndsAt,
    this.warmupSetDone,
    this.warmupSetSkipped = false,
  });

  /// Pornește un antrenament nou cu exercițiile din [session] (înlocuirile deja aplicate).
  /// Ținta fiecărui exercițiu vine din [Progression] și [history].
  factory GuidedWorkout.start({
    required String id,
    required PlannedSession session,
    required WorkoutHistory history,
    required DateTime now,
    int startAt = 0,
  }) {
    final exercises = [
      for (final planned in session.exercises)
        Progression.target(
          planned: planned,
          history: history.logsFor(planned.exercise.id),
        ).toLog(exercise: planned.exercise.id),
    ];
    final log = WorkoutLog(id: id, session: session.key, startedAt: now, exercises: exercises);
    return GuidedWorkout._fresh(log, startAt.clamp(0, exercises.isEmpty ? 0 : exercises.length - 1), now);
  }

  /// Continuă un antrenament deschis, de la primul exercițiu neterminat.
  factory GuidedWorkout.resume(WorkoutLog log, {required DateTime now}) =>
      GuidedWorkout._fresh(log, log.firstPendingIndex ?? 0, now);

  factory GuidedWorkout._fresh(WorkoutLog log, int current, DateTime now) {
    final probe = GuidedWorkout._(log: log, current: current, weightKg: null, amount: 0, openedAt: now);
    return probe._focus(current);
  }

  static const Duration restDuration = Duration(seconds: 90);
  static const Duration warmupDuration = Duration(minutes: 6);

  static const int minReps = 1;
  static const int maxReps = 50;
  static const int minSeconds = 5;
  static const int maxSeconds = 300;

  /// Ce s-a făcut (se salvează).
  final WorkoutLog log;

  /// Exercițiul de pe ecran, index în [WorkoutLog.exercises].
  final int current;

  /// Valorile stepper-elor pentru seria următoare.
  final double? weightKg;
  final int amount;

  /// Când s-a deschis ecranul (pentru încălzire și timpul activ).
  final DateTime openedAt;

  /// Sfârșitul pauzei dintre serii; `null` fără pauză.
  final DateTime? restEndsAt;

  /// Seria de încălzire făcută ([WarmupSet]). Doar pe ecran: nu intră în [log].
  final ({ExerciseId exercise, int amount, double weightKg})? warmupSetDone;
  final bool warmupSetSkipped;

  // ── Citire ────────────────────────────────────────────────────────────

  WorkoutPhase get phase {
    if (log.finishedAt != null || log.exercises.isEmpty) return WorkoutPhase.finished;
    if (log.warmup == WarmupStatus.pending) return WorkoutPhase.warmup;
    return WorkoutPhase.exercise;
  }

  ExerciseLog get exerciseLog => log.exercises[current];

  Exercise get exercise => ExerciseCatalog.byId(exerciseLog.exercise);

  bool get isHold => exercise.prescription.dose is HoldDose;

  bool get isWeighted => exercise.load.isWeighted;

  /// Seria următoare e setul de test.
  bool get isTestSetNext => exerciseLog.testPending;

  /// Urmează seria de încălzire: la primul exercițiu cu greutate la care se ajunge, înainte de prima
  /// serie de lucru cu greutate. Nu apare într-un antrenament cu set de test.
  bool get isWarmupSetNext =>
      warmupSetDone == null &&
      !warmupSetSkipped &&
      !log.allLogs.any((e) => e.testSet || e.workSets.any((s) => s.weightKg != null)) &&
      _warmupWeightKg != null;

  /// Greutatea seriilor de lucru de acum, fără ce e în steppere.
  double? get workingWeightKg => exerciseLog.nextWeightKg(exercise.load.stepKg);

  double? get _warmupWeightKg => WarmupSet.weightKg(exercise, workingWeightKg);

  /// Toate seriile exercițiului curent sunt făcute („Exercițiu terminat”).
  bool get isExerciseDone => exerciseLog.isDone;

  /// „Seria [setNumber] din [ExerciseLog.targetSets]” (setul de test nu e numărat).
  int get setNumber {
    final n = exerciseLog.workSetCount + 1;
    return n > exerciseLog.targetSets ? exerciseLog.targetSets : n;
  }

  /// Alte exerciții neterminate, în afară de cel curent.
  bool get hasPendingAfterCurrent =>
      log.exercises.indexed.any((entry) => entry.$1 != current && !entry.$2.isDone);

  bool isResting(DateTime now) => restEndsAt != null && now.isBefore(restEndsAt!);

  /// Cât mai e din pauză; `null` fără pauză.
  Duration? restRemaining(DateTime now) {
    final end = restEndsAt;
    if (end == null || !now.isBefore(end)) return null;
    return end.difference(now);
  }

  /// Cronometrul încălzirii: 6:00 → 0:00.
  Duration warmupRemaining(DateTime now) {
    final left = warmupDuration - now.difference(openedAt);
    return left.isNegative ? Duration.zero : left;
  }

  /// Timpul antrenamentului („12:48”): ce s-a adunat înainte + de la deschiderea ecranului.
  Duration elapsed(DateTime now) {
    final since = now.difference(openedAt);
    return log.activeTime + (since.isNegative ? Duration.zero : since);
  }

  // ── Încălzire ─────────────────────────────────────────────────────────

  GuidedWorkout finishWarmup() => _withLog(log.copyWith(warmup: WarmupStatus.done));

  GuidedWorkout skipWarmup() => _withLog(log.copyWith(warmup: WarmupStatus.skipped));

  // ── Steppere ──────────────────────────────────────────────────────────

  /// ± pasul aparatului (2,5 kg; 5 kg; 2 kg la gantere). Nu coboară sub 0.
  GuidedWorkout adjustWeight(int steps) {
    final step = exercise.load.stepKg;
    final weight = weightKg;
    if (step == null || weight == null || steps == 0) return this;
    final next = steps > 0 ? weight + step * steps : StartWeight.decrement(weight, step * -steps);
    return _copy(weightKg: next);
  }

  /// ±1 repetare sau ±5 secunde.
  GuidedWorkout adjustAmount(int steps) {
    final next = isHold
        ? (amount + steps * Progression.holdStepSeconds).clamp(minSeconds, maxSeconds)
        : (amount + steps).clamp(minReps, maxReps);
    return _copy(amount: next);
  }

  // ── Serii ─────────────────────────────────────────────────────────────

  /// „Am terminat seria”: salvează seria cu valorile din steppere. După setul de test calculează
  /// greutatea de lucru. Între serii pornește pauza de 90 s; după ultima serie nu.
  /// Apăsat în timpul pauzei, o oprește și salvează seria.
  /// Seria de încălzire nu se salvează: după ea vine pauza, apoi seria 1 la greutatea de lucru.
  GuidedWorkout completeSet(DateTime now) {
    if (phase != WorkoutPhase.exercise || isExerciseDone) return this;
    if (isWarmupSetNext) {
      final done = (exercise: exercise.id, amount: amount, weightKg: weightKg!);
      return _copy(warmupSetDone: done)._focus(current)._copy(restEndsAt: now.add(restDuration));
    }
    final test = isTestSetNext;
    final set = SetLog(
      amount: amount,
      weightKg: isWeighted ? weightKg : null,
      kind: test ? SetKind.test : SetKind.work,
      completedAt: now,
    );
    final updated = exerciseLog.withSet(set);
    final next = _withLog(_replaceAt(current, updated));
    return next._copy(
      weightKg: updated.nextWeightKg(exercise.load.stepKg),
      amount: updated.targetAmount,
      restEndsAt: updated.isDone ? null : now.add(restDuration),
      clearRest: updated.isDone,
    );
  }

  /// „Sari peste” seria de încălzire: direct la seria 1.
  GuidedWorkout skipWarmupSet() => isWarmupSetNext ? _copy(warmupSetSkipped: true)._focus(current) : this;

  /// „Sari peste” pauza.
  GuidedWorkout skipRest() => _copy(clearRest: true);

  // ── Exerciții ─────────────────────────────────────────────────────────

  /// „Următorul exercițiu”: primul neterminat după cel curent (apoi de la început).
  /// Fără exerciții rămase, antrenamentul se termină.
  GuidedWorkout nextExercise(DateTime now) {
    final count = log.exercises.length;
    for (var offset = 1; offset <= count; offset++) {
      final i = (current + offset) % count;
      if (!log.exercises[i].isDone) return _focus(i);
    }
    return finish(now);
  }

  /// Sare la exercițiul [index] (ex. „Începe seria” din ecranul Exercițiu).
  GuidedWorkout goTo(int index) {
    if (index < 0 || index >= log.exercises.length) return this;
    return _focus(index);
  }

  /// Înlocuiește exercițiul curent doar în antrenamentul ăsta. Seriile deja făcute rămân în
  /// istoric la exercițiul vechi; cel nou începe de la seria 1.
  GuidedWorkout replaceCurrent(ExerciseId replacement, ExerciseTarget target) {
    final old = exerciseLog;
    final fresh = target.toLog(exercise: replacement, replacedFrom: old.replacedFrom ?? old.exercise);
    final abandoned = old.sets.isEmpty ? log.abandoned : [...log.abandoned, old];
    final next = _withLog(log.copyWith(exercises: _replaceAt(current, fresh).exercises, abandoned: abandoned));
    return next._focus(current);
  }

  // ── Final ─────────────────────────────────────────────────────────────

  /// Antrenamentul se termină (toate exercițiile gata sau „Încheie”).
  GuidedWorkout finish(DateTime now) =>
      _withLog(_closedLog(now).copyWith(finishedAt: now))._copy(clearRest: true);

  /// Butonul X: seriile rămân salvate, antrenamentul rămâne deschis.
  WorkoutLog leave(DateTime now) => _closedLog(now);

  WorkoutLog _closedLog(DateTime now) => log.copyWith(activeTime: elapsed(now));

  // ── Intern ────────────────────────────────────────────────────────────

  GuidedWorkout _focus(int index) {
    final target = log.exercises[index];
    final step = ExerciseCatalog.byId(target.exercise).load.stepKg;
    final next = GuidedWorkout._(
      log: log,
      current: index,
      weightKg: target.nextWeightKg(step),
      amount: target.targetAmount,
      openedAt: openedAt,
      warmupSetDone: warmupSetDone,
      warmupSetSkipped: warmupSetSkipped,
    );
    return next.isWarmupSetNext ? next._copy(weightKg: next._warmupWeightKg, amount: WarmupSet.reps) : next;
  }

  WorkoutLog _replaceAt(int index, ExerciseLog exercise) =>
      log.copyWith(exercises: [...log.exercises]..[index] = exercise);

  GuidedWorkout _withLog(WorkoutLog log) => GuidedWorkout._(
    log: log,
    current: current,
    weightKg: weightKg,
    amount: amount,
    openedAt: openedAt,
    restEndsAt: restEndsAt,
    warmupSetDone: warmupSetDone,
    warmupSetSkipped: warmupSetSkipped,
  );

  GuidedWorkout _copy({
    double? weightKg,
    int? amount,
    DateTime? restEndsAt,
    bool clearRest = false,
    ({ExerciseId exercise, int amount, double weightKg})? warmupSetDone,
    bool? warmupSetSkipped,
  }) =>
      GuidedWorkout._(
        log: log,
        current: current,
        weightKg: weightKg ?? this.weightKg,
        amount: amount ?? this.amount,
        openedAt: openedAt,
        restEndsAt: clearRest ? null : (restEndsAt ?? this.restEndsAt),
        warmupSetDone: warmupSetDone ?? this.warmupSetDone,
        warmupSetSkipped: warmupSetSkipped ?? this.warmupSetSkipped,
      );
}
