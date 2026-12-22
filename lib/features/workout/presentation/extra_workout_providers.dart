import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../plan/domain/weekly_plan.dart';

/// Sesiunea aleasă în AntrenamentInPlus, pe care o pornește Ghidat (`/workout?extra=1`).
class PendingExtraWorkout extends Notifier<PlannedSession?> {
  @override
  PlannedSession? build() => null;

  void choose(PlannedSession session) => state = session;
}

final pendingExtraWorkoutProvider = NotifierProvider<PendingExtraWorkout, PlannedSession?>(PendingExtraWorkout.new);
