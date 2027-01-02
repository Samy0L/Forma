import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../community/domain/community_settings.dart';
import '../../community/presentation/community_providers.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../data/nutrition_repository.dart';
import '../domain/food.dart';
import '../domain/nutrition_calculator.dart';
import '../domain/nutrition_journal.dart';
import '../domain/nutrition_profile.dart';
import '../domain/nutrition_settings.dart';

/// Citite de pe disc la pornire.
final initialNutritionSettingsProvider = Provider<NutritionSettings?>((ref) => null);
final initialNutritionJournalProvider = Provider<NutritionJournal?>((ref) => null);

/// Datele și scopul; `null` cât timp nutriția n-a fost pornită niciodată.
class NutritionSettingsController extends Notifier<NutritionSettings?> {
  @override
  NutritionSettings? build() => ref.read(initialNutritionSettingsProvider);

  /// „Salvează ținta”: pornește nutriția.
  Future<void> save({required NutritionBody body, required NutritionGoal goal}) async {
    await _set(NutritionSettings(enabled: true, body: body, goal: goal, updatedAt: ref.read(clockProvider)()));
    await ref.read(nutritionJournalProvider.notifier).refreshTodayTarget();
  }

  /// Comutatorul din Profil. Oprită, nutriția nu se mai vede nicăieri; datele rămân.
  Future<void> setEnabled(bool enabled) async {
    final current = state;
    if (current == null || current.enabled == enabled) return;
    await _set(current.copyWith(enabled: enabled, updatedAt: ref.read(clockProvider)()));
  }

  /// Datele aduse din cont, cu momentul lor.
  Future<void> restore(NutritionSettings settings) => _set(settings);

  Future<void> _set(NutritionSettings settings) async {
    state = settings;
    await ref
        .read(_writesProvider)
        .add(() => ref.read(nutritionRepositoryProvider).saveSettings(settings), 'salvarea datelor de nutriție');
  }

  /// Golește doar memoria; fișierele le șterge [clearNutrition].
  void _forget() => state = null;
}

final nutritionSettingsProvider = NotifierProvider<NutritionSettingsController, NutritionSettings?>(
  NutritionSettingsController.new,
);

/// Jurnalul.
class NutritionJournalController extends Notifier<NutritionJournal> {
  final Random _random = Random.secure();

  @override
  NutritionJournal build() => ref.read(initialNutritionJournalProvider) ?? NutritionJournal.empty;

  Future<void> add({
    required DateTime day,
    required Food food,
    required Meal meal,
    required FoodUnit unit,
    required double amount,
  }) async {
    final date = dateOnly(day);
    final entry = JournalEntry.of(
      id: _newId(),
      food: food,
      meal: meal,
      unit: unit,
      amount: amount,
      addedAt: ref.read(clockProvider)(),
    );
    await _set(state.withDay(state.dayOf(date).withEntry(entry, target: _targetFor(date))));
  }

  /// Schimbă masa și cantitatea. Fără [food] (un aliment care nu mai e în set), doar masa.
  Future<void> edit({
    required DateTime day,
    required JournalEntry entry,
    required Meal meal,
    Food? food,
    FoodUnit? unit,
    double? amount,
  }) async {
    final date = dateOnly(day);
    final before = state.dayOf(date);
    if (!before.entries.any((e) => e.id == entry.id)) return;
    final now = ref.read(clockProvider)();
    final sameAmount = food == null || ((unit ?? entry.unit) == entry.unit && (amount ?? entry.amount) == entry.amount);
    if (sameAmount && meal == entry.meal) return;
    final next = sameAmount
        ? entry.movedTo(meal, now)
        : JournalEntry.of(
            id: entry.id,
            food: food,
            meal: meal,
            unit: unit ?? entry.unit,
            amount: amount ?? entry.amount,
            addedAt: entry.addedAt,
            updatedAt: now,
          );
    await _set(state.withDay(before.withEntry(next, target: _targetFor(date))));
  }

  Future<void> remove({required DateTime day, required String id}) async {
    final date = dateOnly(day);
    await _set(state.withDay(state.dayOf(date).without(id, target: _targetFor(date))));
  }

  /// După o țintă nouă: ziua de azi, dacă are ceva scris, o ține minte pe cea nouă.
  Future<void> refreshTodayTarget() async {
    final today = state.days[dateOnly(ref.read(clockProvider)())];
    if (today == null) return;
    await _set(state.withDay(today.withTarget(_targetFor(today.date))));
  }

  /// Unește zilele aduse din cont cu cele de pe telefon ([NutritionDay.merge]).
  Future<void> mergeDays(List<NutritionDay> days) async {
    if (days.isEmpty) return;
    var journal = state;
    for (final day in days) {
      final here = journal.days[day.date];
      journal = journal.withDay(here == null ? day : NutritionDay.merge(here, day));
    }
    await _set(journal);
  }

  /// Păstrează doar ce s-a scris după [moment].
  Future<void> keepAfter(DateTime moment) => _set(state.after(moment));

  /// Ținta de ținut minte în ziua [date]: cea de acum pentru azi; o zi trecută și-o păstrează pe a ei.
  DayTarget? _targetFor(DateTime date) {
    final today = dateOnly(ref.read(clockProvider)());
    final kept = state.days[date]?.target;
    if (date != today && kept != null) return kept;
    final target = ref.read(nutritionTargetProvider);
    return target == null ? kept : DayTarget.of(target, ref.read(clockProvider)());
  }

  Future<void> _set(NutritionJournal journal) async {
    state = journal;
    await ref
        .read(_writesProvider)
        .add(() => ref.read(nutritionRepositoryProvider).saveJournal(journal), 'salvarea jurnalului');
  }

  void _forget() => state = NutritionJournal.empty;

  String _newId() => [for (var i = 0; i < 16; i++) _random.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
}

final nutritionJournalProvider = NotifierProvider<NutritionJournalController, NutritionJournal>(
  NutritionJournalController.new,
);

/// Datele scrise în NutritieDate, până la „Salvează ținta”; doar în memorie.
class NutritionDraft extends Notifier<NutritionBody?> {
  @override
  NutritionBody? build() => null;

  void set(NutritionBody? body) => state = body;
}

final nutritionDraftProvider = NotifierProvider<NutritionDraft, NutritionBody?>(NutritionDraft.new);

/// Scrierile pe disc merg pe rând: două atingeri repezi nu lasă pe disc varianta mai veche.
class _Writes {
  Future<void> _last = Future.value();

  Future<void> get done => _last;

  Future<void> add(Future<void> Function() write, String what) => _last = _last.then((_) async {
    try {
      await write();
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'forma', context: ErrorDescription(what)),
      );
    }
  });
}

final _writesProvider = Provider<_Writes>((ref) => _Writes());

/// Antrenamentele pe săptămână, din planul activ.
final workoutsPerWeekProvider = Provider<int>((ref) => ref.watch(savedWeeklyPlanProvider)?.sessions.length ?? 0);

/// Vârsta declarată la Comunitate spune că e sub 18 ani: atunci doar Menținere, orice ar scrie aici.
final communitySaysUnder18Provider = Provider<bool>(
  (ref) => switch (ref.watch(communitySettingsProvider.select((s) => s.age))) {
    AgeAnswer.under16 || AgeAnswer.from16to17 => true,
    _ => false,
  },
);

/// Nutriția e pornită (cardul de pe Azi, jurnalul).
final nutritionEnabledProvider = Provider<bool>((ref) => ref.watch(nutritionSettingsProvider)?.enabled ?? false);

/// Ținta de azi, recalculată la orice schimbare a datelor, a planului, a vârstei; `null` cu nutriția
/// oprită.
final nutritionTargetProvider = Provider<NutritionTarget?>((ref) {
  final settings = ref.watch(nutritionSettingsProvider);
  if (settings == null || !settings.enabled) return null;
  return NutritionCalculator.target(
    body: settings.body,
    goal: settings.goal,
    workoutsPerWeek: ref.watch(workoutsPerWeekProvider),
    today: ref.watch(currentDayProvider),
    communityUnder18: ref.watch(communitySaysUnder18Provider),
  );
});

/// Datele de nutriție au fost șterse din cont de pe alt telefon, la momentul dat: aici se șterge ce era
/// dinainte. Rămâne doar ce s-a scris după, și numai dacă nutriția a fost configurată din nou după.
final clearNutritionBeforeProvider = Provider<Future<void> Function(DateTime)>(
  (ref) => (moment) async {
    final settings = ref.read(nutritionSettingsProvider);
    if (settings == null || !settings.updatedAt.isAfter(moment)) return ref.read(clearNutritionProvider)();
    await ref.read(nutritionJournalProvider.notifier).keepAfter(moment);
  },
);

/// Șterge de pe telefon datele și jurnalul de nutriție („Șterge datele de nutriție”, ieșirea din cont cu
/// ștergere, contul șters).
final clearNutritionProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    ref.read(nutritionDraftProvider.notifier).set(null);
    ref.read(nutritionSettingsProvider.notifier)._forget();
    ref.read(nutritionJournalProvider.notifier)._forget();
    // După scrierile deja pornite, ca una întârziată să nu readucă datele. O eroare ajunge la cel
    // care a cerut ștergerea.
    await ref.read(_writesProvider).done;
    await ref.read(nutritionRepositoryProvider).clear();
  },
);
