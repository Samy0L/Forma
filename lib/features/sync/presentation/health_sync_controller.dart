import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../account/domain/account_models.dart';
import '../../account/data/account_repository.dart';
import '../../account/presentation/account_providers.dart';
import '../../nutrition/data/nutrition_codecs.dart';
import '../../nutrition/presentation/nutrition_controller.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../plan/presentation/schedule_controller.dart';
import '../../workout/domain/workout_log.dart';
import '../../workout/presentation/workout_history_controller.dart';
import '../data/health_sync_owner_repository.dart';
import '../data/health_sync_repository.dart';
import '../domain/health_sync.dart';
import '../domain/nutrition_sync.dart';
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

  /// „Ai două planuri”: planul din cont și cel de pe telefon s-au schimbat amândouă. Antrenamentele
  /// se unesc mai departe; planul și programul așteaptă alegerea ([HealthSyncStatus.conflict]).
  twoPlans,
}

class HealthSyncStatus {
  const HealthSyncStatus(this.state, {this.lastSynced, this.conflict});

  final HealthSyncState state;
  final DateTime? lastSynced;

  /// Planul din cont, de la [HealthSyncState.twoPlans] până la alegere sau la o sincronizare fără
  /// conflict (rămâne și cât timp se sincronizează din nou sau serverul nu răspunde).
  final PlanConflict? conflict;
}

/// Alegerea din „Ai două planuri”.
enum PlanChoice {
  /// „Folosește planul din cont”: planul și programul de pe telefon se înlocuiesc.
  account,

  /// „Păstrează planul de pe telefon”: planul din cont se înlocuiește (și pe celălalt telefon).
  phone,
}

/// Unde sunt datele de nutriție, pentru textul din „Ștergi datele de nutriție?”.
enum NutritionCopy {
  /// Doar pe telefon.
  phoneOnly,

  /// Și în contul în care s-a intrat.
  account,

  /// Au fost sincronizate cu un cont în care nu s-a intrat acum: copia de acolo nu se poate șterge.
  otherAccount,
}

enum NutritionDeletion {
  done,

  /// Contul n-a răspuns: nu s-a șters nimic.
  accountFailed,

  /// Ștergerea din fișierele telefonului a dat eroare.
  phoneFailed,
}

/// Sincronizează planul, programul, antrenamentele terminate (vezi [HealthSyncPlanner]) și datele de
/// nutriție ([NutritionSyncPlanner]) cu contul, doar cu consimțământul pentru sănătate. Sincronizările rulează pe rând.
class HealthSyncController extends Notifier<HealthSyncStatus> {
  Future<void> _queue = Future.value();

  @override
  HealthSyncStatus build() => const HealthSyncStatus(HealthSyncState.unavailable);

  Future<HealthSyncState> syncNow() => _enqueue(_sync);

  Future<T> _enqueue<T>(Future<T> Function() task) {
    final result = _queue.then((_) => task());
    _queue = result.then((_) {}, onError: (Object _) {});
    return result;
  }

  /// „Ai două planuri”: aplică alegerea, ține minte amprentele noi, apoi sincronizează ca de obicei
  /// (antrenamentele de pe ambele rămân, unite după id). `false` dacă serverul n-a răspuns sau
  /// între timp nu mai e nimic de ales; atunci nu s-a schimbat nimic pe telefon.
  Future<bool> resolvePlans(PlanChoice choice) async {
    final done = await _enqueue(() => _resolve(choice));
    if (done) await syncNow();
    return done;
  }

  Future<bool> _resolve(PlanChoice choice) async {
    final repository = ref.read(healthSyncRepositoryProvider);
    final local = ref.read(savedPlanProvider);
    if (repository == null || local == null) return false;
    const codecs = AppHealthCodecs();
    try {
      final owners = ref.read(healthSyncOwnerRepositoryProvider);
      switch (choice) {
        case PlanChoice.account:
          // Proaspăt din cont: între timp celălalt telefon îl poate fi schimbat.
          final remote = await repository.fetch();
          final remotePlan = remote.plan;
          final plan = remotePlan == null ? null : codecs.decodePlan(remotePlan);
          if (plan == null) return false;
          final remoteSchedule = remote.schedule;
          final schedule = remoteSchedule == null ? null : codecs.decodeSchedule(remoteSchedule);
          await ref.read(savedPlanProvider.notifier).save(plan);
          final changes = ref.read(scheduleChangesProvider.notifier);
          await changes.restore(schedule ?? ref.read(scheduleChangesProvider).forNewPlan(ref.read(clockProvider)()));
          await owners.saveBase(
            SyncBase(plan: remotePlan!.fingerprint, schedule: schedule == null ? null : remoteSchedule!.fingerprint),
          );
        case PlanChoice.phone:
          final plan = codecs.encodePlan(local);
          final schedule = codecs.encodeSchedule(ref.read(scheduleChangesProvider));
          await repository.putDocument(HealthDocumentKind.plan, codecs.planVersion, plan);
          await repository.putDocument(HealthDocumentKind.schedule, codecs.scheduleVersion, schedule);
          await owners.saveBase(
            SyncBase(
              plan: HealthSyncPlanner.documentFingerprint(codecs.planVersion, plan),
              schedule: HealthSyncPlanner.documentFingerprint(codecs.scheduleVersion, schedule),
            ),
          );
      }
      state = HealthSyncStatus(HealthSyncState.syncing, lastSynced: state.lastSynced);
      return true;
    } on Object catch (error) {
      debugPrint('Forma: alegerea planului n-a reușit ($error)');
      return false;
    }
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
      final owners = ref.read(healthSyncOwnerRepositoryProvider);
      final base = await owners.loadBase();
      final actions = HealthSyncPlanner.plan(
        localPlan: ref.read(savedPlanProvider),
        localSchedule: ref.read(scheduleChangesProvider),
        localHistory: ref.read(workoutHistoryProvider),
        remote: remote,
        codecs: codecs,
        base: base,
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
      if (actions.base != base) await owners.saveBase(actions.base);
      // Nutriția nu depinde de alegerea din „Ai două planuri”.
      final nutrition = await _syncNutrition(repository, () => account.current?.id == user.id);
      if (actions.conflict case final conflict?) {
        return _set(HealthSyncState.twoPlans, at: ref.read(clockProvider)(), conflict: conflict);
      }
      if (!nutrition) return _set(HealthSyncState.failed);
      return _set(HealthSyncState.synced, at: ref.read(clockProvider)());
    } on Object catch (error) {
      debugPrint('Forma: sincronizarea n-a reușit ($error)');
      return _set(HealthSyncState.failed);
    }
  }

  Future<NutritionCopy> nutritionCopy() async {
    final base = await ref.read(healthSyncOwnerRepositoryProvider).loadNutritionBase();
    if (!base.synced) return NutritionCopy.phoneOnly;
    return await _accountForNutrition() == null ? NutritionCopy.otherAccount : NutritionCopy.account;
  }

  /// „Șterge datele de nutriție”: întâi din cont, apoi de pe telefon. Dacă telefonul le-a sincronizat și
  /// contul nu răspunde, nu se șterge nimic: altfel copia din cont le-ar aduce înapoi. Planul,
  /// antrenamentele și pozele nu se ating. Așteaptă sincronizarea în curs.
  Future<NutritionDeletion> deleteNutrition() => _enqueue(() async {
    final owners = ref.read(healthSyncOwnerRepositoryProvider);
    DateTime? deletedAt;
    try {
      deletedAt = await (await _accountForNutrition())?.deleteNutrition();
    } on Object catch (error) {
      debugPrint('Forma: nutriția nu s-a șters din cont ($error)');
      if ((await owners.loadNutritionBase()).synced) return NutritionDeletion.accountFailed;
    }
    try {
      await ref.read(clearNutritionProvider)();
      // Abia la final: dacă ceva se oprește înainte, următoarea sincronizare termină ștergerea.
      if (deletedAt != null) {
        await owners.saveNutritionBase(NutritionSyncBase(synced: true, deletedAt: deletedAt));
      }
      return NutritionDeletion.done;
    } on Object catch (error) {
      debugPrint('Forma: nutriția nu s-a șters de pe telefon ($error)');
      return NutritionDeletion.phoneFailed;
    }
  });

  /// Serverul, dacă datele de pe telefon sunt ale contului în care s-a intrat.
  Future<HealthSyncRepository?> _accountForNutrition() async {
    final repository = ref.read(healthSyncRepositoryProvider);
    final user = ref.read(accountRepositoryProvider)?.current;
    if (repository == null || user == null || !user.emailConfirmed) return null;
    final binding = await ref.read(accountBindingProvider.notifier).check();
    return binding == AccountBinding.ok ? repository : null;
  }

  /// `false` dacă serverul n-a răspuns; ce s-a unit deja pe telefon rămâne. [sameAccount]: între timp nu
  /// s-a ieșit din cont; nici datele de pe telefon nu s-au șters. Altfel ar reveni pe un telefon golit.
  Future<bool> _syncNutrition(HealthSyncRepository repository, bool Function() sameAccount) async {
    bool empty() => ref.read(nutritionSettingsProvider) == null && ref.read(nutritionJournalProvider).isEmpty;
    var emptyBefore = empty();
    try {
      final remote = await repository.fetchNutrition();
      if (remote == null) return true;
      if (!sameAccount() || (!emptyBefore && empty())) return true;
      final owners = ref.read(healthSyncOwnerRepositoryProvider);
      final base = await owners.loadNutritionBase();
      if (NutritionSyncPlanner.deletionToApply(base, remote.deletedAt) case final moment?) {
        await ref.read(clearNutritionBeforeProvider)(moment);
        emptyBefore = empty();
      }
      // Înainte de orice trimitere: de acum, ce e pe telefon poate fi și în cont.
      final next = NutritionSyncBase(synced: true, deletedAt: remote.deletedAt);
      if (next != base) await owners.saveNutritionBase(next);
      final fetched = await _missingNutritionDays(repository, remote);
      if (!sameAccount() || (!emptyBefore && empty())) return true;
      // De aici până la trimitere se lucrează cu starea de acum a telefonului, nu cu cea dinaintea
      // cererilor: un aliment adăugat între timp nu se pierde.
      final settings = NutritionSyncPlanner.settingsToRestore(ref.read(nutritionSettingsProvider), remote.settings);
      final restoring = [
        if (settings != null) ref.read(nutritionSettingsProvider.notifier).restore(settings),
        ref.read(nutritionJournalProvider.notifier).mergeDays([
          for (final document in fetched.values) ?NutritionSyncPlanner.decodeDay(document),
        ]),
      ];
      final uploadSettings = NutritionSyncPlanner.settingsToUpload(
        ref.read(nutritionSettingsProvider),
        remote.settings,
      );
      final uploadDays = NutritionSyncPlanner.daysToUpload(
        ref.read(nutritionJournalProvider),
        remote.dayHashes,
        untouchable: {
          for (final MapEntry(key: day, value: document) in fetched.entries)
            if (document.schemaVersion > NutritionJournalCodec.schemaVersion) day,
        },
      );
      await Future.wait(restoring);
      if (uploadSettings != null) {
        await repository.putDocument(
          HealthDocumentKind.nutrition,
          NutritionSettingsCodec.schemaVersion,
          uploadSettings,
        );
      }
      if (uploadDays.isNotEmpty) {
        await repository.putNutritionDays(NutritionJournalCodec.schemaVersion, uploadDays);
      }
      return true;
    } on Object catch (error) {
      debugPrint('Forma: nutriția nu s-a sincronizat ($error)');
      return false;
    }
  }

  Future<Map<String, RemoteDocument>> _missingNutritionDays(
    HealthSyncRepository repository,
    RemoteNutrition remote,
  ) async {
    final days = NutritionSyncPlanner.daysToFetch(ref.read(nutritionJournalProvider), remote.dayHashes);
    return days.isEmpty ? const {} : repository.fetchNutritionDays(days);
  }

  HealthSyncState _set(HealthSyncState next, {DateTime? at, PlanConflict? conflict}) {
    // „Ai două planuri” rămâne vizibil și cât timp se sincronizează sau serverul nu răspunde;
    // dispare doar după o sincronizare fără conflict (sau la ieșirea din cont).
    final keep = switch (next) {
      HealthSyncState.syncing || HealthSyncState.failed => state.conflict,
      _ => null,
    };
    state = HealthSyncStatus(next, lastSynced: at ?? state.lastSynced, conflict: conflict ?? keep);
    return next;
  }
}

final healthSyncProvider = NotifierProvider<HealthSyncController, HealthSyncStatus>(HealthSyncController.new);

/// Cât se așteaptă după ultima schimbare înainte de sincronizare.
const Duration healthSyncDebounce = Duration(seconds: 3);

/// Sincronizează la pornire, la intrarea în cont, la acordul pentru sănătate și după schimbările
/// planului, ale programului, ale antrenamentelor terminate (nu după fiecare serie) și ale nutriției.
final healthAutoSyncProvider = Provider<void>((ref) {
  if (ref.watch(healthSyncRepositoryProvider) == null) return;
  ref.watch(accountUserProvider.select((user) => (user.value?.id, user.value?.emailConfirmed)));
  ref.watch(accountConsentsProvider.select((c) => c.value?.isGranted(ConsentKind.healthData)));
  ref.watch(savedPlanProvider);
  ref.watch(scheduleChangesProvider);
  ref.watch(workoutHistoryProvider.select(_finishedSignature));
  ref.watch(nutritionSettingsProvider);
  ref.watch(nutritionJournalProvider);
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
