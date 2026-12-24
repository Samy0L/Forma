import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../account/domain/account_models.dart';
import '../../account/data/account_repository.dart';
import '../../account/presentation/account_providers.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../plan/presentation/schedule_controller.dart';
import '../../workout/domain/workout_log.dart';
import '../../workout/presentation/workout_history_controller.dart';
import '../data/health_sync_repository.dart';
import '../domain/health_sync.dart';
import 'account_binding.dart';

/// Starea copiei din cont.
enum HealthSyncState {
  /// Aplicația merge fără server.
  unavailable,

  /// Fără cont (sau cu emailul neconfirmat).
  signedOut,

  /// Fără consimțământul pentru datele de sănătate: totul rămâne pe telefon.
  localOnly,

  syncing,
  synced,

  /// Serverul n-a răspuns; se reîncearcă la următoarea schimbare.
  failed,

  /// Datele de pe telefon sunt sincronizate cu alt cont: nu se amestecă.
  otherAccount,
}

class HealthSyncStatus {
  const HealthSyncStatus(this.state, {this.lastSynced});

  final HealthSyncState state;
  final DateTime? lastSynced;
}

/// Sincronizează planul, programul și antrenamentele terminate cu contul (vezi
/// [HealthSyncPlanner]), doar cu consimțământul pentru sănătate. Sincronizările rulează pe rând.
class HealthSyncController extends Notifier<HealthSyncStatus> {
  Future<void> _queue = Future.value();

  @override
  HealthSyncStatus build() => const HealthSyncStatus(HealthSyncState.unavailable);

  Future<HealthSyncState> syncNow() {
    final result = _queue.then((_) => _sync());
    _queue = result.then((_) {}, onError: (Object _) {});
    return result;
  }

  Future<HealthSyncState> _sync() async {
    final repository = ref.read(healthSyncRepositoryProvider);
    if (repository == null) return _set(HealthSyncState.unavailable);
    final account = ref.read(accountRepositoryProvider);
    // Direct din depozit: după „Intră”, evenimentul contului poate sosi după răspuns.
    final user = account?.current;
    if (account == null || user == null || !user.emailConfirmed) return _set(HealthSyncState.signedOut);
    // Acordul se citește proaspăt la fiecare sincronizare (poate fi retras de pe alt telefon).
    final ConsentState consents;
    try {
      consents = await account.fetchConsents();
    } on Object catch (error) {
      debugPrint('Forma: acordurile nu s-au citit ($error)');
      return _set(HealthSyncState.failed);
    }
    // Fără acord sau cu „da” pentru un text vechi: totul rămâne pe telefon până la un răspuns nou
    // (copia din cont nu se atinge; serverul o refuză oricum, `health_sync_allowed`).
    if (!consents.isGranted(ConsentKind.healthData)) return _set(HealthSyncState.localOnly);
    // Datele de pe telefon trebuie să fie ale acestui cont (vezi AccountBindingController).
    final AccountBinding binding;
    try {
      binding = await ref.read(accountBindingProvider.notifier).check();
    } on Object catch (error) {
      debugPrint('Forma: legătura cu contul nu s-a verificat ($error)');
      return _set(HealthSyncState.failed);
    }
    switch (binding) {
      case AccountBinding.none:
        return _set(HealthSyncState.signedOut);
      case AccountBinding.conflict:
        return _set(HealthSyncState.otherAccount);
      case AccountBinding.ok:
        break;
    }

    _set(HealthSyncState.syncing);
    try {
      const codecs = AppHealthCodecs();
      final remote = await repository.fetch();
      final actions = HealthSyncPlanner.plan(
        localPlan: ref.read(savedPlanProvider),
        localSchedule: ref.read(scheduleChangesProvider),
        localHistory: ref.read(workoutHistoryProvider),
        remote: remote,
        codecs: codecs,
      );
      if (actions.restorePlan case final plan?) await ref.read(savedPlanProvider.notifier).save(plan);
      if (actions.restoreSchedule case final schedule?) {
        await ref.read(scheduleChangesProvider.notifier).restore(schedule);
      }
      if (actions.downloadWorkouts.isNotEmpty) {
        final remoteWorkouts = await repository.fetchWorkouts(actions.downloadWorkouts);
        await ref.read(workoutHistoryProvider.notifier).addMissing([
          for (final w in remoteWorkouts)
            if (codecs.decodeWorkout(w) case final log? when !log.isOpen) log,
        ]);
      }
      if (actions.uploadPlan case final plan?) {
        await repository.putDocument(HealthDocumentKind.plan, codecs.planVersion, plan);
      }
      if (actions.uploadSchedule case final schedule?) {
        await repository.putDocument(HealthDocumentKind.schedule, codecs.scheduleVersion, schedule);
      }
      if (actions.uploadWorkouts.isNotEmpty) {
        await repository.putWorkouts(codecs.workoutVersion, actions.uploadWorkouts);
      }
      return _set(HealthSyncState.synced, at: ref.read(clockProvider)());
    } on Object catch (error) {
      debugPrint('Forma: sincronizarea n-a reușit ($error)');
      return _set(HealthSyncState.failed);
    }
  }

  HealthSyncState _set(HealthSyncState next, {DateTime? at}) {
    state = HealthSyncStatus(next, lastSynced: at ?? state.lastSynced);
    return next;
  }
}

final healthSyncProvider = NotifierProvider<HealthSyncController, HealthSyncStatus>(HealthSyncController.new);

/// Cât se așteaptă după ultima schimbare înainte de sincronizare.
const Duration healthSyncDebounce = Duration(seconds: 3);

/// Sincronizează la pornire, la intrarea în cont, la acordul pentru sănătate și după schimbările
/// planului, ale programului și ale antrenamentelor terminate (nu după fiecare serie).
final healthAutoSyncProvider = Provider<void>((ref) {
  if (ref.watch(healthSyncRepositoryProvider) == null) return;
  ref.watch(accountUserProvider.select((user) => (user.value?.id, user.value?.emailConfirmed)));
  ref.watch(accountConsentsProvider.select((c) => c.value?.isGranted(ConsentKind.healthData)));
  ref.watch(savedPlanProvider);
  ref.watch(scheduleChangesProvider);
  ref.watch(workoutHistoryProvider.select(_finishedSignature));
  final timer = Timer(healthSyncDebounce, () => unawaited(ref.read(healthSyncProvider.notifier).syncNow()));
  ref.onDispose(timer.cancel);
});

/// Se schimbă doar când se termină (sau se adaugă) un antrenament.
Object _finishedSignature(WorkoutHistory history) {
  final finished = history.workouts.where((w) => !w.isOpen).toList();
  return (
    finished.length,
    finished.isEmpty ? null : finished.last.id,
    finished.isEmpty ? null : finished.last.finishedAt,
  );
}
