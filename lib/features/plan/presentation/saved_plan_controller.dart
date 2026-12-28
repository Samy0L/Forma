import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../photos/domain/photo_schedule.dart';
import '../../workout/presentation/workout_history_controller.dart';
import '../data/plan_repository.dart';
import '../domain/exercise_catalog.dart';
import '../domain/plan_replacements.dart';
import '../domain/saved_plan.dart';
import '../domain/weekday.dart';
import '../domain/weekly_plan.dart';

/// Planul citit de pe disc la pornire (`main` îl încarcă înainte de `runApp`).
final initialSavedPlanProvider = Provider<SavedPlan?>((ref) => null);

/// Planul salvat; `null` până la „Salvează și începe”.
class SavedPlanController extends Notifier<SavedPlan?> {
  @override
  SavedPlan? build() => ref.read(initialSavedPlanProvider);

  /// Planul devine activ imediat; dacă scrierea pe disc eșuează, eroarea e raportată,
  /// iar planul rămâne activ până la închiderea aplicației.
  ///
  /// Cu alt echipament decât înainte („Refă planul” sau planul adus din cont), antrenamentul rămas
  /// deschis se încheie dacă mai are de făcut exerciții care cer un aparat care lipsește acum;
  /// seriile făcute rămân în istoric.
  Future<void> save(SavedPlan plan) async {
    final before = state?.input.equipment;
    state = plan;
    if (before != null && !setEquals(before, plan.input.equipment)) await _endUnavailableWorkout(plan.input);
    try {
      await ref.read(planRepositoryProvider).save(plan);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'forma', context: ErrorDescription('salvarea planului')),
      );
    }
  }

  Future<void> _endUnavailableWorkout(PlanInput input) async {
    final open = ref.read(workoutHistoryProvider).open;
    if (open == null) return;
    final possible = open.exercises.every(
      (e) => e.isDone || ExerciseCatalog.byId(e.exercise).isAvailableWith(input.equipment),
    );
    if (!possible) await ref.read(workoutHistoryProvider.notifier).end(open.id);
  }

  /// Înlocuirile din Înlocuire („Permanent în plan”, „Doar azi”) sau consumarea celor de o dată.
  Future<void> setReplacements(PlanReplacements replacements) async {
    final current = state;
    if (current == null) return;
    await save(current.withReplacements(replacements));
  }

  /// „Setări reminder” din Comparator: reminderul pentru poze, intervalul, ziua și „doar pe acest telefon”.
  Future<void> setPhotoSettings({
    bool? photoReminder,
    PhotoInterval? photoInterval,
    Weekday? photoDay,
    bool? photosLocalOnly,
  }) async {
    final current = state;
    if (current == null) return;
    await save(
      current.copyWith(
        photoReminder: photoReminder,
        photoInterval: photoInterval,
        photoDay: photoDay,
        photosLocalOnly: photosLocalOnly,
      ),
    );
  }

  Future<void> clear() async {
    state = null;
    await ref.read(planRepositoryProvider).clear();
  }
}

final savedPlanProvider = NotifierProvider<SavedPlanController, SavedPlan?>(SavedPlanController.new);

/// Planul săptămânal refăcut din planul salvat.
final savedWeeklyPlanProvider = Provider<WeeklyPlan?>((ref) => ref.watch(savedPlanProvider)?.generate());
