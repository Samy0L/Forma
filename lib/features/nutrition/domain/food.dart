import 'package:flutter/foundation.dart';

/// În ce se măsoară un aliment. Gramele merg la toate; restul, doar unde au un echivalent.
enum FoodUnit {
  piece(0.5),
  slice(1),
  tablespoon(1),
  teaspoon(1),
  cup(0.5),
  gram(10);

  const FoodUnit(this.step);

  /// Pasul butoanelor − / + (și cea mai mică valoare): bucata și cana din ½ în ½, gramele din 10 în 10.
  final double step;
}

/// Calorii și macronutrienți.
@immutable
class Nutrients {
  const Nutrients({required this.kcal, required this.protein, required this.fat, required this.carbs});

  static const Nutrients zero = Nutrients(kcal: 0, protein: 0, fat: 0, carbs: 0);

  final double kcal;
  final double protein;
  final double fat;
  final double carbs;

  Nutrients operator +(Nutrients other) => Nutrients(
    kcal: kcal + other.kcal,
    protein: protein + other.protein,
    fat: fat + other.fat,
    carbs: carbs + other.carbs,
  );

  Nutrients operator *(double factor) =>
      Nutrients(kcal: kcal * factor, protein: protein * factor, fat: fat * factor, carbs: carbs * factor);

  @override
  bool operator ==(Object other) =>
      other is Nutrients && other.kcal == kcal && other.protein == protein && other.fat == fat && other.carbs == carbs;

  @override
  int get hashCode => Object.hash(kcal, protein, fat, carbs);

  @override
  String toString() => 'Nutrients($kcal kcal, P $protein, G $fat, C $carbs)';
}

/// Un text în cele două limbi ale aplicației (numele alimentelor vin din fișier, nu din ARB).
@immutable
class FoodText {
  const FoodText({required this.ro, required this.en});

  final String ro;
  final String en;

  String of(String languageCode) => languageCode == 'en' ? en : ro;
}

/// O unitate ușoară: „bucată ≈ 100 g, fără coajă și sâmbure”.
@immutable
class FoodPortion {
  const FoodPortion({required this.unit, required this.grams, this.note});

  final FoodUnit unit;
  final double grams;

  /// „fără coajă și sâmbure”.
  final FoodText? note;
}

/// Un aliment din setul de bază (`assets/data/foods.json`, făcut de `tool/foods/build_foods.py` din
/// USDA FoodData Central).
@immutable
class Food {
  const Food({
    required this.id,
    required this.name,
    required this.per100g,
    this.detail,
    this.portions = const [],
    this.aliases = const [],
    this.common = false,
    this.listedPer = FoodUnit.gram,
  });

  /// Cea mai mare cantitate dintr-o singură intrare.
  static const double maxGrams = 2000;

  /// Gramele scrise de mână: un număr întreg între 1 și [maxGrams]; `null` dacă nu e.
  static double? parseGrams(String text) {
    final grams = int.tryParse(text.trim());
    return grams == null || grams < 1 || grams > maxGrams ? null : grams.toDouble();
  }

  /// Nu se schimbă niciodată: jurnalul ține minte alimentul după id.
  final String id;
  final FoodText name;

  /// „crud”, „fiert”; `null` dacă nu e nevoie.
  final FoodText? detail;

  /// Alte nume după care se găsește la căutare, în orice limbă.
  final List<String> aliases;
  final Nutrients per100g;
  final List<FoodPortion> portions;

  /// Apare în listă și fără căutare, cât timp jurnalul e gol.
  final bool common;

  /// Unitatea din listă: 100 g ([FoodUnit.gram]) sau, la uleiuri, lingura.
  final FoodUnit listedPer;

  /// Unitățile din foaia alimentului: cele ușoare, apoi gramele.
  List<FoodUnit> get units => [for (final p in portions) p.unit, FoodUnit.gram];

  FoodPortion? portion(FoodUnit unit) => portions.where((p) => p.unit == unit).firstOrNull;

  double gramsOf(FoodUnit unit, double amount) => unit == FoodUnit.gram ? amount : amount * (portion(unit)?.grams ?? 0);

  Nutrients nutrientsFor(double grams) => per100g * (grams / 100);

  /// Cantitatea de la care pornește foaia: o unitate ușoară sau 100 g.
  double initialAmount(FoodUnit unit) => unit == FoodUnit.gram ? 100 : 1;

  /// Cantitatea următoare la + (sau −, cu [up] fals); `null` la margine: un pas sau [maxGrams].
  /// Gramele scrise de mână trec pe zecea următoare: 247 → 250 sau 240.
  double? stepFrom(FoodUnit unit, double amount, {required bool up}) {
    if (unit == FoodUnit.gram) {
      final next = (up ? (amount / unit.step).floor() + 1 : (amount / unit.step).ceil() - 1) * unit.step;
      return next < unit.step || next > maxGrams ? null : next;
    }
    final next = up ? amount + unit.step : amount - unit.step;
    if (next < unit.step - 1e-9 || gramsOf(unit, next) > maxGrams) return null;
    return next;
  }
}

/// Setul de bază, cu sursa lui.
@immutable
class FoodCatalog {
  FoodCatalog(this.foods) : _byId = {for (final f in foods) f.id: f};

  final List<Food> foods;
  final Map<String, Food> _byId;

  /// `null` pentru un id necunoscut (scris de o versiune mai nouă a aplicației).
  Food? byId(String id) => _byId[id];
}
