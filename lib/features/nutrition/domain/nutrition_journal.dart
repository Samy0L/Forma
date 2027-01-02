import 'package:flutter/foundation.dart';

import '../../../core/time/clock.dart';
import 'food.dart';
import 'nutrition_calculator.dart';

/// Mesele din jurnal, în ordinea din `design/DESIGN-nutritie.md`.
enum Meal {
  breakfast,
  lunch,
  dinner,
  snacks;

  /// Masa propusă la „Adaugă masa”, după ora telefonului; se poate schimba înainte de salvare.
  static Meal suggestedAt(DateTime now) => switch (now.hour) {
    >= 4 && < 11 => breakfast,
    >= 11 && < 16 => lunch,
    >= 18 && < 23 => dinner,
    _ => snacks,
  };
}

/// Un aliment mâncat. Ține și caloriile calculate atunci: o versiune nouă a setului de alimente nu
/// schimbă zilele trecute.
@immutable
class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.foodId,
    required this.meal,
    required this.unit,
    required this.amount,
    required this.grams,
    required this.nutrients,
    required this.addedAt,
    required this.updatedAt,
  });

  factory JournalEntry.of({
    required String id,
    required Food food,
    required Meal meal,
    required FoodUnit unit,
    required double amount,
    required DateTime addedAt,
    DateTime? updatedAt,
  }) {
    final grams = _tenth(food.gramsOf(unit, amount));
    final n = food.nutrientsFor(grams);
    return JournalEntry(
      id: id,
      foodId: food.id,
      meal: meal,
      unit: unit,
      amount: amount,
      grams: grams,
      // Caloriile întregi: suma rândurilor de pe ecran e chiar totalul.
      nutrients: Nutrients(
        kcal: n.kcal.roundToDouble(),
        protein: _tenth(n.protein),
        fat: _tenth(n.fat),
        carbs: _tenth(n.carbs),
      ),
      addedAt: addedAt,
      updatedAt: updatedAt ?? addedAt,
    );
  }

  static double _tenth(double value) => (value * 10).roundToDouble() / 10;

  final String id;
  final String foodId;
  final Meal meal;
  final FoodUnit unit;
  final double amount;
  final double grams;
  final Nutrients nutrients;
  final DateTime addedAt;

  /// La unirea a două telefoane câștigă schimbarea cea mai nouă.
  final DateTime updatedAt;

  int get kcal => nutrients.kcal.round();

  /// Aceeași cantitate, la altă masă.
  JournalEntry movedTo(Meal meal, DateTime now) => JournalEntry(
    id: id,
    foodId: foodId,
    meal: meal,
    unit: unit,
    amount: amount,
    grams: grams,
    nutrients: nutrients,
    addedAt: addedAt,
    updatedAt: now,
  );
}

/// Ținta unei zile, ținută minte în ziua ei.
@immutable
class DayTarget {
  const DayTarget({
    required this.kcal,
    required this.protein,
    required this.fat,
    required this.carbs,
    required this.savedAt,
  });

  DayTarget.of(NutritionTarget target, this.savedAt)
    : kcal = target.kcal,
      protein = target.proteinG,
      fat = target.fatG,
      carbs = target.carbsG;

  final int kcal;
  final int protein;
  final int fat;
  final int carbs;
  final DateTime savedAt;
}

/// O zi din jurnal.
@immutable
class NutritionDay {
  const NutritionDay({required this.date, this.entries = const [], this.deleted = const {}, this.target});

  final DateTime date;
  final List<JournalEntry> entries;

  /// Id-urile șterse: fără ele, unirea cu alt telefon ar aduce înapoi ce a fost șters.
  final Set<String> deleted;

  /// Ținta din ziua asta; `null` dacă nu s-a scris nimic în ea atunci.
  final DayTarget? target;

  List<JournalEntry> entriesOf(Meal meal) => [
    for (final e in entries)
      if (e.meal == meal) e,
  ];

  Nutrients get total => entries.fold(Nutrients.zero, (sum, e) => sum + e.nutrients);

  int kcalOf(Meal meal) => entriesOf(meal).fold(0, (sum, e) => sum + e.kcal);

  /// Adaugă intrarea sau o înlocuiește pe cea cu același id (pe locul ei).
  NutritionDay withEntry(JournalEntry entry, {DayTarget? target}) {
    final index = entries.indexWhere((e) => e.id == entry.id);
    return NutritionDay(
      date: date,
      entries: [for (final (i, e) in entries.indexed) i == index ? entry : e, if (index < 0) entry],
      deleted: deleted.difference({entry.id}),
      target: target ?? this.target,
    );
  }

  NutritionDay without(String id, {DayTarget? target}) => NutritionDay(
    date: date,
    entries: [
      for (final e in entries)
        if (e.id != id) e,
    ],
    deleted: {...deleted, id},
    target: target ?? this.target,
  );

  NutritionDay withTarget(DayTarget? target) =>
      NutritionDay(date: date, entries: entries, deleted: deleted, target: target ?? this.target);

  /// Unește aceeași zi de pe două telefoane: intrările după id (schimbarea cea mai nouă câștigă), fără
  /// cele șterse pe oricare dintre ele, și ținta cea mai nouă. Ordinea telefoanelor nu contează.
  static NutritionDay merge(NutritionDay a, NutritionDay b) {
    final deleted = {...a.deleted, ...b.deleted};
    final entries = <String, JournalEntry>{};
    for (final e in [...a.entries, ...b.entries]) {
      if (deleted.contains(e.id)) continue;
      final before = entries[e.id];
      if (before == null || e.updatedAt.isAfter(before.updatedAt)) entries[e.id] = e;
    }
    final merged = entries.values.toList()
      ..sort((x, y) {
        final added = x.addedAt.compareTo(y.addedAt);
        return added != 0 ? added : x.id.compareTo(y.id);
      });
    final ta = a.target;
    final tb = b.target;
    return NutritionDay(
      date: a.date,
      entries: merged,
      deleted: deleted,
      target: ta == null || (tb != null && tb.savedAt.isAfter(ta.savedAt)) ? tb : ta,
    );
  }
}

/// Jurnalul, pe zile.
@immutable
class NutritionJournal {
  const NutritionJournal(this.days);

  static const NutritionJournal empty = NutritionJournal({});

  /// Ziua (la miezul nopții) → ce s-a scris în ea.
  final Map<DateTime, NutritionDay> days;

  bool get isEmpty => days.isEmpty;

  NutritionDay dayOf(DateTime date) {
    final day = dateOnly(date);
    return days[day] ?? NutritionDay(date: day);
  }

  /// Doar ce s-a scris după [moment] (datele dinainte au fost șterse).
  NutritionJournal after(DateTime moment) => NutritionJournal({
    for (final day in days.values)
      if (day.entries.any((e) => e.updatedAt.isAfter(moment)))
        day.date: NutritionDay(
          date: day.date,
          entries: [
            for (final e in day.entries)
              if (e.updatedAt.isAfter(moment)) e,
          ],
          deleted: day.deleted,
          target: day.target?.savedAt.isAfter(moment) ?? false ? day.target : null,
        ),
  });

  NutritionJournal withDay(NutritionDay day) => NutritionJournal({...days, day.date: day});
}
