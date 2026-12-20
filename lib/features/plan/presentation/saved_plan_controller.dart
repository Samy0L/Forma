import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../photos/domain/photo_schedule.dart';
import '../data/plan_repository.dart';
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
  Future<void> save(SavedPlan plan) async {
    state = plan;
    try {
      await ref.read(planRepositoryProvider).save(plan);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'forma', context: ErrorDescription('salvarea planului')),
      );
    }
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
