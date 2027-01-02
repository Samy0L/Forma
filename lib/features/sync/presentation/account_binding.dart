import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
import '../../account/data/account_repository.dart';
import '../../account/presentation/account_providers.dart';
import '../../calendar/presentation/calendar_controller.dart';
import '../../community/presentation/community_providers.dart';
import '../../onboarding/presentation/onboarding_controller.dart';
import '../../photos/presentation/photo_providers.dart';
import '../../nutrition/presentation/nutrition_controller.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../plan/presentation/schedule_controller.dart';
import '../../workout/presentation/workout_history_controller.dart';
import '../data/health_sync_owner_repository.dart';

/// Ale cui sunt datele de pe telefon față de contul în care s-a intrat.
enum AccountBinding {
  /// Fără cont (sau cu emailul neconfirmat).
  none,

  /// Datele sunt ale acestui cont (sau telefonul n-avea date).
  ok,

  /// Pe telefon sunt datele altui cont: până la o alegere, nimic nu se sincronizează.
  conflict,
}

/// Ce e pe telefon (pentru avertismentul dinaintea ștergerii).
class LocalDataSummary {
  const LocalDataSummary({
    required this.hasPlan,
    required this.workouts,
    required this.photos,
    this.hasNutrition = false,
  });

  final bool hasPlan;
  final int workouts;

  /// `null` dacă pozele nu s-au putut număra (atunci se presupune că există).
  final int? photos;

  /// Datele, scopul sau jurnalul de nutriție.
  final bool hasNutrition;

  bool get isEmpty => !hasPlan && workouts == 0 && photos == 0 && !hasNutrition;
}

/// Datele a două conturi nu se amestecă niciodată: telefonul ține minte contul de care sunt
/// legate datele lui ([HealthSyncOwnerRepository]). Primul cont care intră pe un telefon le ia;
/// alt cont le poate lua doar după ce datele vechi se șterg de pe telefon.
class AccountBindingController extends Notifier<AccountBinding> {
  Future<void> _queue = Future.value();

  @override
  AccountBinding build() => AccountBinding.none;

  /// Verifică (și, dacă se poate, leagă) datele de pe telefon de contul de acum.
  Future<AccountBinding> check() {
    final result = _queue.then((_) => _check());
    _queue = result.then((_) {}, onError: (Object _) {});
    return result;
  }

  Future<AccountBinding> _check() async {
    final user = ref.read(accountRepositoryProvider)?.current;
    if (user == null || !user.emailConfirmed) return state = AccountBinding.none;
    final owners = ref.read(healthSyncOwnerRepositoryProvider);
    final owner = await owners.load();
    if (owner == user.id) return state = AccountBinding.ok;
    if (owner == null || (await localData()).isEmpty) {
      await owners.save(user.id);
      return state = AccountBinding.ok;
    }
    return state = AccountBinding.conflict;
  }

  Future<LocalDataSummary> localData() async {
    int? photos;
    try {
      photos = (await ref.read(photoLibraryProvider.future)).length;
    } on Object catch (error) {
      debugPrint('Forma: pozele nu s-au putut număra ($error)');
    }
    return LocalDataSummary(
      hasPlan: ref.read(savedPlanProvider) != null,
      workouts: ref.read(workoutHistoryProvider).workouts.length,
      photos: photos,
      hasNutrition: ref.read(nutritionSettingsProvider) != null || !ref.read(nutritionJournalProvider).isEmpty,
    );
  }

  /// Șterge de pe telefon tot ce ține de un cont: evenimentele Forma din calendar, planul,
  /// programul, istoricul, datele de nutriție, pozele (și cheia lor), setările Comunității, răspunsurile din
  /// onboarding și legătura cu contul. Copia din cont nu se atinge.
  Future<void> wipeLocalData() async {
    await ref.read(calendarProvider.notifier).reset();
    await ref.read(savedPlanProvider.notifier).clear();
    await ref.read(scheduleChangesProvider.notifier).clear();
    await ref.read(workoutHistoryProvider.notifier).clear();
    await ref.read(clearNutritionProvider)();
    await ref.read(photoLibraryProvider.notifier).deleteAll();
    await ref.read(communitySettingsProvider.notifier).reset();
    await ref.read(healthSyncOwnerRepositoryProvider).clear();
    ref.invalidate(onboardingProvider);
  }
}

final accountBindingProvider = NotifierProvider<AccountBindingController, AccountBinding>(AccountBindingController.new);

/// La fiecare intrare în cont (Autentificare, ContNou, linkul de confirmare, pornirea aplicației)
/// verifică ale cui sunt datele; la un conflict deschide „Alt cont pe acest telefon”.
final accountBindingWatchProvider = Provider<void>((ref) {
  if (ref.watch(accountRepositoryProvider) == null) return;
  ref.watch(accountUserProvider.select((user) => (user.value?.id, user.value?.emailConfirmed)));
  var disposed = false;
  ref.onDispose(() => disposed = true);
  unawaited(
    Future(() async {
      try {
        final binding = await ref.read(accountBindingProvider.notifier).check();
        if (!disposed && binding == AccountBinding.conflict) ref.read(routerProvider).go(AppRoutes.accountSwitch);
      } on Object catch (error) {
        // Fără verificare, sincronizarea nu pornește (o face și ea, înainte de orice).
        debugPrint('Forma: legătura cu contul nu s-a verificat ($error)');
      }
    }),
  );
});
