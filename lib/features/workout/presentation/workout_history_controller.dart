import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../data/workout_history_repository.dart';
import '../domain/workout_log.dart';

/// Istoricul citit de pe disc la pornire (`main` îl încarcă înainte de `runApp`).
final initialWorkoutHistoryProvider = Provider<WorkoutHistory>((ref) => WorkoutHistory.empty);

/// Toate antrenamentele. Fiecare schimbare se scrie imediat pe disc (după fiecare serie),
/// ca nimic să nu se piardă dacă aplicația e închisă în timpul antrenamentului.
class WorkoutHistoryController extends Notifier<WorkoutHistory> {
  @override
  WorkoutHistory build() => ref.read(initialWorkoutHistoryProvider);

  /// Începe un antrenament nou (cel rămas deschis se încheie).
  Future<void> begin(WorkoutLog log) => _set(state.begin(log, ref.read(clockProvider)()));

  /// Salvează antrenamentul în curs (după fiecare serie, la X, la final).
  Future<void> save(WorkoutLog log) => _set(state.upsert(log));

  /// „Încheie” de pe Azi.
  Future<void> end(String id) => _set(state.end(id, ref.read(clockProvider)()));

  /// Antrenamentele aduse din cont (alt telefon): se adaugă doar cele care lipsesc.
  Future<void> addMissing(Iterable<WorkoutLog> logs) async {
    final missing = [for (final log in logs) if (state.byId(log.id) == null) log];
    if (missing.isEmpty) return;
    await _set(WorkoutHistory([...state.workouts, ...missing]));
  }

  Future<void> clear() async {
    state = WorkoutHistory.empty;
    await ref.read(workoutHistoryRepositoryProvider).clear();
  }

  /// Istoricul se schimbă imediat; dacă scrierea pe disc eșuează, eroarea e raportată,
  /// iar istoricul rămâne în memorie până la închiderea aplicației.
  Future<void> _set(WorkoutHistory history) async {
    state = history;
    try {
      await ref.read(workoutHistoryRepositoryProvider).save(history);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'forma', context: ErrorDescription('salvarea istoricului')),
      );
    }
  }
}

final workoutHistoryProvider = NotifierProvider<WorkoutHistoryController, WorkoutHistory>(
  WorkoutHistoryController.new,
);
