import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../telemetry/domain/telemetry_event.dart';
import '../../telemetry/presentation/telemetry_providers.dart';
import '../../workout/domain/workout_log.dart';
import '../../workout/presentation/workout_history_controller.dart';
import '../data/schedule_changes_repository.dart';
import '../domain/week_schedule.dart';
import '../domain/weekly_plan.dart';
import 'saved_plan_controller.dart';

/// Mutările și săriturile citite de pe disc la pornire.
final initialScheduleChangesProvider = Provider<ScheduleChanges?>((ref) => null);

/// „Mută pe altă zi” și „Sari peste”. Ecranele vin la pasul 7; aici e doar logica.
class ScheduleController extends Notifier<ScheduleChanges> {
  @override
  ScheduleChanges build() =>
      (ref.read(initialScheduleChangesProvider) ?? ScheduleChanges.none).prunedBefore(ref.read(clockProvider)());

  /// Mută ziua [slot] pe [to]. `false` dacă nu se poate (zi trecută, ocupată, altă săptămână,
  /// sesiune făcută).
  Future<bool> move(ScheduleSlot slot, DateTime to) async {
    final week = _week();
    if (week == null || !week.moveTargets(slot).contains(dateOnly(to))) return false;
    await _set(state.withMove(slot.plannedOn, to));
    _track(RescheduleAction.move, slot);
    return true;
  }

  /// „Sari peste” la ziua [slot]: sesiunea ei trece pe ziua următoare. `false` dacă nu se poate.
  Future<bool> skip(ScheduleSlot slot) async {
    final week = _week();
    if (week == null || !week.canChange(slot)) return false;
    await _set(state.withSkip(slot.plannedOn));
    _track(RescheduleAction.skip, slot);
    return true;
  }

  /// „Anulează” pe Azi: scoate săritura de azi, deci sesiunea revine pe azi și tot ce s-a decalat
  /// revine la loc (programul, seria, evenimentele din calendar, care urmează programul). `false`
  /// dacă azi nu e o zi sărită (de exemplu după miezul nopții).
  Future<bool> undoSkip() async {
    final slot = _week()?.skippedToday;
    if (slot == null) return false;
    await _set(state.withoutSkip(slot.plannedOn));
    return true;
  }

  void _track(RescheduleAction action, ScheduleSlot slot) {
    final kind = slot.session?.kind;
    if (kind == null) return;
    ref.read(telemetryProvider).track(TelemetryEvent.sessionRescheduled(action: action, sessionKind: kind));
  }

  /// Programul de acum, din [state] (nu din [currentWeekScheduleProvider], care depinde de acest
  /// controller).
  WeekSchedule? _week() {
    final plan = ref.read(savedWeeklyPlanProvider);
    if (plan == null) return null;
    return weekScheduleOf(
      plan: plan,
      changes: state,
      now: ref.read(clockProvider)(),
      history: ref.read(workoutHistoryProvider),
    );
  }

  /// După „Refă planul”: vezi [ScheduleChanges.forNewPlan].
  Future<void> startNewPlan() => _set(state.forNewPlan(ref.read(clockProvider)()));

  /// Programul adus din cont, odată cu planul (telefon nou).
  Future<void> restore(ScheduleChanges changes) => _set(changes.prunedBefore(ref.read(clockProvider)()));

  Future<void> clear() async {
    state = ScheduleChanges.none;
    await ref.read(scheduleChangesRepositoryProvider).clear();
  }

  Future<void> _set(ScheduleChanges changes) async {
    state = changes;
    try {
      await ref.read(scheduleChangesRepositoryProvider).save(changes);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'forma', context: ErrorDescription('salvarea programului')),
      );
    }
  }
}

final scheduleChangesProvider = NotifierProvider<ScheduleController, ScheduleChanges>(ScheduleController.new);

/// Programul săptămânii curente; `null` fără plan salvat.
final currentWeekScheduleProvider = Provider<WeekSchedule?>((ref) {
  final plan = ref.watch(savedWeeklyPlanProvider);
  if (plan == null) return null;
  ref.watch(currentDayProvider);
  return weekScheduleOf(
    plan: plan,
    changes: ref.watch(scheduleChangesProvider),
    now: ref.watch(clockProvider)(),
    history: ref.watch(workoutHistoryProvider),
  );
});

WeekSchedule weekScheduleOf({
  required WeeklyPlan plan,
  required ScheduleChanges changes,
  required DateTime now,
  required WorkoutHistory history,
}) => WeekSchedule.of(plan: plan, changes: changes, week: now, today: now, plannedDoneDays: history.plannedDoneDays);
