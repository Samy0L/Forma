import '../../workout/domain/workout_log.dart';
import '../../workout/domain/workout_summary.dart';

/// Ce vede grupul din „Partajează ultimul antrenament”: sesiunea, câte exerciții au avut serii
/// făcute și câte recorduri noi. Fără greutăți, fără poze, fără locație.
class WorkoutShare {
  const WorkoutShare({required this.log, required this.exercises, required this.records});

  final WorkoutLog log;
  final int exercises;
  final int records;

  /// Cel mai recent antrenament terminat care contează (cu cel puțin o serie); `null` dacă nu e.
  static WorkoutShare? latest(WorkoutHistory history) {
    WorkoutLog? last;
    for (final w in history.counted) {
      if (last == null || w.startedAt.isAfter(last.startedAt)) last = w;
    }
    if (last == null) return null;
    return WorkoutShare(
      log: last,
      exercises: last.allLogs.where((e) => e.workSetCount > 0).length,
      records: WorkoutSummary.recordsOf(last, history).length,
    );
  }
}
