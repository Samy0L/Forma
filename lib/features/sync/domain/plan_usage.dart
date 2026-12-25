import '../../../core/time/clock.dart';
import '../../plan/domain/saved_plan.dart';
import '../../workout/domain/personal_records.dart';
import '../../workout/domain/workout_log.dart';

/// Cât s-a folosit un plan, pentru cardurile din „Ai două planuri” (AduPlanul.dc.html): antrenamentele
/// terminate, recordurile și ultimul antrenament de la începutul planului. Istoricul e cel unit de pe
/// ambele telefoane (antrenamentele se unesc și cât timp alegerea așteaptă).
class PlanUsage {
  const PlanUsage({required this.workouts, required this.records, this.lastWorkout});

  factory PlanUsage.of(SavedPlan plan, WorkoutHistory history) {
    final from = dateOnly(plan.startedOn);
    bool since(DateTime at) => !dateOnly(at).isBefore(from);
    final counted = history.counted.where((w) => since(w.startedAt)).toList();
    return PlanUsage(
      workouts: counted.length,
      records: PersonalRecords.of(history).where((r) => since(r.on)).length,
      lastWorkout: counted.isEmpty ? null : dateOnly(counted.last.startedAt),
    );
  }

  final int workouts;
  final int records;
  final DateTime? lastWorkout;

  /// Implicit e selectat planul cu mai multe antrenamente; la egalitate, cel de pe telefon (nu se
  /// schimbă nimic pe telefon fără o alegere).
  static bool preferAccount(PlanUsage account, PlanUsage phone) => account.workouts > phone.workouts;
}
