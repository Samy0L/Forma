import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../plan/presentation/schedule_controller.dart';
import '../../workout/presentation/workout_history_controller.dart';
import '../domain/progress_summary.dart';

/// Luna din calendarul Progres; `null` = luna curentă.
///
/// Stă în afara ecranului ca Azi să poată readuce luna curentă: „Recorduri în decembrie”
/// trebuie să deschidă decembrie, chiar dacă utilizatorul răsfoise înainte altă lună.
class ProgressMonthController extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  void show(DateTime month) => state = ProgressSummary.monthOf(month);

  void showCurrent() => state = null;
}

final progressMonthProvider = NotifierProvider<ProgressMonthController, DateTime?>(ProgressMonthController.new);

/// Ce arată Progres pentru luna aleasă; `null` fără plan salvat.
final progressSummaryProvider = Provider<ProgressSummary?>((ref) {
  final saved = ref.watch(savedPlanProvider);
  final plan = ref.watch(savedWeeklyPlanProvider);
  if (saved == null || plan == null) return null;
  ref.watch(currentDayProvider);
  final now = ref.watch(clockProvider)();
  return ProgressSummary.compute(
    saved: saved,
    plan: plan,
    history: ref.watch(workoutHistoryProvider),
    month: ref.watch(progressMonthProvider) ?? now,
    now: now,
    changes: ref.watch(scheduleChangesProvider),
  );
});
