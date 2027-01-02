import 'package:intl/intl.dart';

import '../../../core/time/clock.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/food.dart';
import '../domain/nutrition_calculator.dart';
import '../domain/nutrition_journal.dart';
import '../domain/nutrition_profile.dart';

/// „2 450”: cu spațiu la mii, în ambele limbi (ca în design); spațiul nu se rupe pe două rânduri.
String grouped(int value) {
  final digits = value.abs().toString();
  final out = StringBuffer(value < 0 ? '\u2212' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('\u00A0');
    out.write(digits[i]);
  }
  return out.toString();
}

/// „78” sau „78,5” (cu punct în engleză).
String decimal(AppLocalizations l, double value, {int digits = 1}) =>
    (NumberFormat.decimalPattern(l.localeName)
          ..minimumFractionDigits = 0
          ..maximumFractionDigits = digits)
        .format(value);

extension DailyActivityL10n on DailyActivity {
  String title(AppLocalizations l) => switch (this) {
    DailyActivity.sitting => l.nutritionActivitySitting,
    DailyActivity.standing => l.nutritionActivityStanding,
    DailyActivity.physical => l.nutritionActivityPhysical,
  };

  String hint(AppLocalizations l) => switch (this) {
    DailyActivity.sitting => l.nutritionActivitySittingHint,
    DailyActivity.standing => l.nutritionActivityStandingHint,
    DailyActivity.physical => l.nutritionActivityPhysicalHint,
  };
}

extension NutritionGoalL10n on NutritionGoal {
  String label(AppLocalizations l) => switch (this) {
    NutritionGoal.maintain => l.nutritionGoalMaintain,
    NutritionGoal.lose => l.nutritionGoalLose,
    NutritionGoal.gain => l.nutritionGoalGain,
  };
}

extension GoalRestrictionL10n on GoalRestriction {
  /// Nota de sub scopuri; `null` fără restricție.
  String? note(AppLocalizations l) => switch (this) {
    GoalRestriction.none => null,
    GoalRestriction.under18 => l.nutritionRestrictionUnder18,
    GoalRestriction.ageCategory => l.nutritionRestrictionAgeCategory,
    GoalRestriction.lowBmi => l.nutritionRestrictionLowBmi,
  };
}

extension MealL10n on Meal {
  String label(AppLocalizations l) => switch (this) {
    Meal.breakfast => l.nutritionMealBreakfast,
    Meal.lunch => l.nutritionMealLunch,
    Meal.dinner => l.nutritionMealDinner,
    Meal.snacks => l.nutritionMealSnacks,
  };
}

/// „−0,3–0,4” la Slăbire, „+0,2–0,3” la Masă musculară: semnul se scrie o singură dată, ca în design.
/// `null` la Menținere.
String? paceLabel(AppLocalizations l, NutritionTarget target) {
  final pace = target.pace;
  if (pace == null) return null;
  final sign = target.differenceKcal < 0 ? '\u2212' : '+';
  final low = decimal(l, pace.low);
  final high = decimal(l, pace.high);
  return low == high ? '$sign$low' : '$sign$low\u2013$high';
}

/// „½”, „1”, „1 ½”; gramele, întregi.
String amountNumber(double amount) {
  final whole = amount.floor();
  final half = amount - whole >= 0.25;
  if (!half) return grouped(whole);
  return whole == 0 ? '½' : '${grouped(whole)}\u00A0½';
}

/// „½ bucată”, „1 ½ bucăți”, „100 g”.
String amountLabel(AppLocalizations l, FoodUnit unit, double amount) {
  final text = amountNumber(amount);
  // Până la una e singular („½ bucată”); peste, pluralul („1 ½ bucăți”).
  final count = amount <= 1 ? 1 : (amount < 2 ? 2 : amount.floor());
  return switch (unit) {
    FoodUnit.piece => l.nutritionAmountPiece(count, text),
    FoodUnit.slice => l.nutritionAmountSlice(count, text),
    FoodUnit.tablespoon => l.nutritionAmountTablespoon(count, text),
    FoodUnit.teaspoon => l.nutritionAmountTeaspoon(count, text),
    FoodUnit.cup => l.nutritionAmountCup(count, text),
    FoodUnit.gram => l.nutritionGrams(text),
  };
}

extension FoodUnitL10n on FoodUnit {
  String label(AppLocalizations l) => switch (this) {
    FoodUnit.piece => l.nutritionUnitPiece,
    FoodUnit.slice => l.nutritionUnitSlice,
    FoodUnit.tablespoon => l.nutritionUnitTablespoon,
    FoodUnit.teaspoon => l.nutritionUnitTeaspoon,
    FoodUnit.cup => l.nutritionUnitCup,
    FoodUnit.gram => l.nutritionUnitGram,
  };
}

extension FoodL10n on Food {
  String title(AppLocalizations l) => name.of(l.localeName);

  /// „Piept de pui, la grătar” (în jurnal).
  String fullName(AppLocalizations l) {
    final detail = this.detail?.of(l.localeName);
    return detail == null ? title(l) : '${title(l)}, $detail';
  }

  /// „crud · 160 kcal la 100 g”, „124 kcal la o lingură”.
  String listLine(AppLocalizations l) {
    final kcal = grouped(nutrientsFor(listedPer == FoodUnit.gram ? 100 : gramsOf(listedPer, 1)).kcal.round());
    final energy = switch (listedPer) {
      FoodUnit.gram => l.nutritionPer100g(kcal),
      FoodUnit.piece => l.nutritionPerPiece(kcal),
      FoodUnit.slice => l.nutritionPerSlice(kcal),
      FoodUnit.tablespoon => l.nutritionPerTablespoon(kcal),
      FoodUnit.teaspoon => l.nutritionPerTeaspoon(kcal),
      FoodUnit.cup => l.nutritionPerCup(kcal),
    };
    final detail = this.detail?.of(l.localeName);
    return detail == null ? energy : l.nutritionFoodLine(detail, energy);
  }
}

/// „Azi, vineri 1 ian.”, „Ieri, joi 31 dec.”, „miercuri 30 dec.”.
String journalDayLabel(AppLocalizations l, DateTime today, DateTime day) {
  final date = DateFormat(l.localeName == 'en' ? 'EEEE, MMM d' : 'EEEE d MMM', l.localeName).format(day);
  return switch (daysBetween(day, today)) {
    0 => l.nutritionDayToday(date),
    1 => l.nutritionDayYesterday(date),
    _ => date[0].toUpperCase() + date.substring(1),
  };
}
