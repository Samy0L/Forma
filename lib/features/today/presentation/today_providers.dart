import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../photos/presentation/photo_reminder_sync.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../plan/presentation/schedule_controller.dart';
import '../../workout/presentation/workout_history_controller.dart';
import '../domain/today_summary.dart';

/// Ce arată Azi; `null` fără plan salvat. Se recalculează când se schimbă planul, programul
/// săptămânii sau istoricul.
final todaySummaryProvider = Provider<TodaySummary?>((ref) {
  // Și la schimbarea zilei (aplicația deschisă peste miezul nopții sau revenită a doua zi).
  ref.watch(currentDayProvider);
  final saved = ref.watch(savedPlanProvider);
  final plan = ref.watch(savedWeeklyPlanProvider);
  if (saved == null || plan == null) return null;
  return TodaySummary.compute(
    saved: saved,
    plan: plan,
    history: ref.watch(workoutHistoryProvider),
    now: ref.watch(clockProvider)(),
    nextPhotos: ref.watch(nextPhotoDayProvider),
    changes: ref.watch(scheduleChangesProvider),
  );
});
