import '../../../core/time/clock.dart';
import '../../plan/domain/weekday.dart';
import '../../plan/domain/weekly_plan.dart';
import 'workout_log.dart';

/// Ce deschide ruta `/workout`: antrenamentul rămas deschis sau unul nou.
sealed class WorkoutLaunch {
  const WorkoutLaunch();

  /// - Cu [day] („Începe antrenamentul”, „Începe seria”): sesiunea din ziua respectivă. Dacă
  ///   aceeași sesiune a fost lăsată deschisă azi (butonul X), o continuă; altfel pornește una nouă
  ///   (cea rămasă deschisă se încheie la pornire).
  /// - Fără [day] („Continuă antrenamentul”): antrenamentul deschis.
  /// - Cu [extra] (AntrenamentInPlus → „Începe”): sesiunea în plus; dacă a fost lăsată deschisă
  ///   azi, o continuă.
  ///
  /// [start] e exercițiul arătat în Exercițiu (index în sesiune).
  static WorkoutLaunch resolve({
    required WeeklyPlan plan,
    required WorkoutHistory history,
    required DateTime now,
    Weekday? day,
    PlannedSession? extra,
    int? start,
  }) {
    final open = history.open;
    if (extra != null) {
      if (extra.exercises.isEmpty) return const NoWorkout();
      if (open != null && open.isExtra && dateOnly(open.startedAt) == dateOnly(now)) return ResumeWorkout(open);
      return StartWorkout(extra);
    }
    if (day == null) return open == null ? const NoWorkout() : ResumeWorkout(open, goTo: start);

    PlannedSession? session;
    for (final s in plan.sessions) {
      if (s.day == day) session = s;
    }
    if (session == null || session.exercises.isEmpty) return const NoWorkout();
    if (open != null && open.session == session.key && dateOnly(open.startedAt) == dateOnly(now)) {
      return ResumeWorkout(open, goTo: start);
    }
    final index = start == null || start < 0 || start >= session.exercises.length ? 0 : start;
    return StartWorkout(session, startAt: index);
  }
}

/// Continuă [log]; cu [goTo], de la exercițiul respectiv.
final class ResumeWorkout extends WorkoutLaunch {
  const ResumeWorkout(this.log, {this.goTo});

  final WorkoutLog log;
  final int? goTo;
}

/// Pornește [session] de la exercițiul [startAt].
final class StartWorkout extends WorkoutLaunch {
  const StartWorkout(this.session, {this.startAt = 0});

  final PlannedSession session;
  final int startAt;
}

/// Nimic de deschis (fără antrenament deschis sau fără sesiune în ziua cerută).
final class NoWorkout extends WorkoutLaunch {
  const NoWorkout();
}
