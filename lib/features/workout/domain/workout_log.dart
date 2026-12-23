import '../../../core/time/clock.dart';
import '../../plan/domain/exercise.dart';
import '../../plan/domain/session_key.dart';
import '../../plan/domain/split_planner.dart';
import '../../plan/domain/start_weight.dart';

/// O serie de lucru sau setul de test („Nu știu încă”).
enum SetKind { work, test }

/// O serie făcută.
class SetLog {
  const SetLog({required this.amount, this.weightKg, this.kind = SetKind.work, required this.completedAt});

  /// Repetări sau secunde, după doza exercițiului.
  final int amount;

  /// Pe mână la gantere; `null` la greutatea corpului.
  final double? weightKg;
  final SetKind kind;
  final DateTime completedAt;

  bool get isWork => kind == SetKind.work;
}

/// Un exercițiu dintr-un antrenament: ce trebuia făcut și ce s-a făcut.
class ExerciseLog {
  const ExerciseLog({
    required this.exercise,
    this.replacedFrom,
    required this.targetSets,
    required this.targetAmount,
    this.targetWeightKg,
    this.testSet = false,
    this.sets = const [],
  });

  final ExerciseId exercise;

  /// Exercițiul din plan, dacă a fost înlocuit pentru antrenamentul ăsta.
  final ExerciseId? replacedFrom;

  /// Serii de lucru × repetări (sau secunde) la greutatea de azi.
  final int targetSets;
  final int targetAmount;
  final double? targetWeightKg;

  /// Începe cu un set de test; [targetWeightKg] e greutatea setului de test.
  final bool testSet;

  final List<SetLog> sets;

  Iterable<SetLog> get workSets => sets.where((s) => s.isWork);

  int get workSetCount => workSets.length;

  bool get isDone => workSetCount >= targetSets;

  bool get testPending => testSet && !sets.any((s) => s.kind == SetKind.test);

  /// Toate seriile de lucru prevăzute, fiecare cu cel puțin repetările (secundele) țintă.
  bool get isComplete => isDone && workSets.every((s) => s.amount >= targetAmount);

  /// Greutatea la care s-a lucrat: cea mai mică dintre seriile de lucru.
  double? get workingWeightKg {
    double? lowest;
    for (final s in workSets) {
      final w = s.weightKg;
      if (w != null && (lowest == null || w < lowest)) lowest = w;
    }
    return lowest;
  }

  SetLog? get lastWorkSet => workSets.isEmpty ? null : workSets.last;

  /// Greutatea cu care începe seria următoare: cea a ultimei serii de lucru; după setul de test,
  /// greutatea de lucru calculată din el; altfel cea țintă.
  double? nextWeightKg(double? stepKg) {
    if (sets.isEmpty) return targetWeightKg;
    final last = sets.last;
    if (last.kind == SetKind.test && stepKg != null && last.weightKg != null) {
      return StartWeight.fromTestSet(weightKg: last.weightKg!, reps: last.amount, stepKg: stepKg);
    }
    return last.weightKg ?? targetWeightKg;
  }

  ExerciseLog withSet(SetLog set) => _copy(sets: [...sets, set]);

  ExerciseLog _copy({List<SetLog>? sets}) => ExerciseLog(
    exercise: exercise,
    replacedFrom: replacedFrom,
    targetSets: targetSets,
    targetAmount: targetAmount,
    targetWeightKg: targetWeightKg,
    testSet: testSet,
    sets: sets ?? this.sets,
  );
}

/// Încălzirea de la începutul antrenamentului ghidat.
enum WarmupStatus { pending, done, skipped }

/// Un antrenament: deschis cât timp nu e terminat sau încheiat.
class WorkoutLog {
  const WorkoutLog({
    required this.id,
    required this.session,
    required this.startedAt,
    this.finishedAt,
    this.activeTime = Duration.zero,
    this.warmup = WarmupStatus.pending,
    required this.exercises,
    this.abandoned = const [],
  });

  final String id;
  final SessionKey session;
  final DateTime startedAt;

  /// `null` cât timp antrenamentul e deschis („Continuă antrenamentul” pe Azi).
  final DateTime? finishedAt;

  /// Cât timp a stat deschis ecranul Ghidat (fără pauzele în care aplicația era închisă).
  final Duration activeTime;
  final WarmupStatus warmup;

  /// Exercițiile, în ordinea din plan (cu înlocuirile de azi aplicate).
  final List<ExerciseLog> exercises;

  /// Exerciții înlocuite după ce aveau deja serii: seriile rămân în istoric.
  final List<ExerciseLog> abandoned;

  bool get isOpen => finishedAt == null;

  /// „Antrenament în plus”: contează la serie, recorduri și progresie, dar nu bifează o zi
  /// din program.
  bool get isExtra => session.kind == SessionKind.extra;

  /// Toate exercițiile au toate seriile.
  bool get isComplete => exercises.isNotEmpty && exercises.every((e) => e.isDone);

  /// Are măcar o serie de lucru.
  bool get hasWork => allLogs.any((e) => e.workSetCount > 0);

  /// Terminat (sau încheiat) cu măcar o serie: ziua apare bifată și contează la serie și
  /// la statistici.
  bool get counts => !isOpen && hasWork;

  /// Primul exercițiu neterminat, de la care continuă antrenamentul; `null` dacă sunt toate gata.
  int? get firstPendingIndex {
    final i = exercises.indexWhere((e) => !e.isDone);
    return i < 0 ? null : i;
  }

  Iterable<ExerciseLog> get allLogs => [...exercises, ...abandoned];

  WorkoutLog copyWith({
    DateTime? finishedAt,
    Duration? activeTime,
    WarmupStatus? warmup,
    List<ExerciseLog>? exercises,
    List<ExerciseLog>? abandoned,
  }) => WorkoutLog(
    id: id,
    session: session,
    startedAt: startedAt,
    finishedAt: finishedAt ?? this.finishedAt,
    activeTime: activeTime ?? this.activeTime,
    warmup: warmup ?? this.warmup,
    exercises: exercises ?? this.exercises,
    abandoned: abandoned ?? this.abandoned,
  );
}

/// Toate antrenamentele, în ordinea în care au început.
class WorkoutHistory {
  WorkoutHistory(Iterable<WorkoutLog> workouts)
    : workouts = List.unmodifiable([...workouts]..sort((a, b) => a.startedAt.compareTo(b.startedAt)));

  static final WorkoutHistory empty = WorkoutHistory(const []);

  final List<WorkoutLog> workouts;

  /// Antrenamentul deschis (cel mult unul).
  WorkoutLog? get open {
    for (final w in workouts.reversed) {
      if (w.isOpen) return w;
    }
    return null;
  }

  /// Antrenamentele care contează la serie și la statistici (vezi [WorkoutLog.counts]).
  Iterable<WorkoutLog> get counted => workouts.where((w) => w.counts);

  /// Zilele cu măcar un antrenament care contează (ziua în care a început).
  Set<DateTime> get doneDays => {for (final w in counted) dateOnly(w.startedAt)};

  /// Ca [doneDays], fără antrenamentele în plus: zilele bifate în program.
  Set<DateTime> get plannedDoneDays => {
    for (final w in counted)
      if (!w.isExtra) dateOnly(w.startedAt),
  };

  WorkoutLog? byId(String id) {
    for (final w in workouts) {
      if (w.id == id) return w;
    }
    return null;
  }

  /// Adaugă sau înlocuiește antrenamentul cu același id.
  WorkoutHistory upsert(WorkoutLog log) => WorkoutHistory([
    for (final w in workouts)
      if (w.id != log.id) w,
    log,
  ]);

  /// Începe [log]: un antrenament rămas deschis se încheie (sau dispare, dacă n-are nicio serie).
  WorkoutHistory begin(WorkoutLog log, DateTime now) {
    final previous = open;
    final closed = previous == null || previous.id == log.id ? this : end(previous.id, now);
    return closed.upsert(log);
  }

  /// „Încheie” antrenamentul deschis [id]. Fără nicio serie făcută nu rămâne în istoric.
  WorkoutHistory end(String id, DateTime now) {
    final log = byId(id);
    if (log == null || !log.isOpen) return this;
    if (!log.allLogs.any((e) => e.sets.isNotEmpty)) {
      return WorkoutHistory([for (final w in workouts) if (w.id != id) w]);
    }
    return upsert(log.copyWith(finishedAt: now));
  }

  /// Ce s-a făcut la [exercise], în ordine cronologică: doar intrările cu serii de lucru,
  /// fără antrenamentul [except] (cel în curs).
  List<ExerciseLog> logsFor(ExerciseId exercise, {String? except}) => [
    for (final w in workouts)
      if (w.id != except)
        for (final e in w.allLogs)
          if (e.exercise == exercise && e.workSetCount > 0) e,
  ];
}
