import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../onboarding/domain/onboarding_answers.dart' show Sex;
import 'nutrition_profile.dart';

/// De ce nu sunt permise toate scopurile.
enum GoalRestriction {
  none,

  /// Sub 18 ani: doar Menținere.
  under18,

  /// Are 18 ani sau mai mult după vârsta scrisă, dar în Comunitate categoria lui e sub 18: până se
  /// lămurește, doar Menținere.
  ageCategory,

  /// Indicele de masă corporală sub 18,5: fără Slăbire.
  lowBmi;

  Set<NutritionGoal> get allowed => switch (this) {
    none => const {NutritionGoal.maintain, NutritionGoal.lose, NutritionGoal.gain},
    under18 || ageCategory => const {NutritionGoal.maintain},
    lowBmi => const {NutritionGoal.maintain, NutritionGoal.gain},
  };
}

/// Ritmul estimat, în kg pe săptămână, rotunjit la 0,1: între [low] și [high] (egale când ritmul e chiar
/// o zecime).
typedef WeeklyPace = ({double low, double high});

/// Ținta pe zi, cu tot ce trebuie pentru „Cum am calculat”.
@immutable
class NutritionTarget {
  const NutritionTarget({
    required this.goal,
    required this.chosenGoal,
    required this.restriction,
    required this.restingKcal,
    required this.factor,
    required this.maintenanceKcal,
    required this.kcal,
    required this.proteinG,
    required this.fatG,
    required this.carbsG,
    required this.pace,
  });

  /// Scopul pentru care e calculată ținta (Menținere, dacă cel ales nu e permis).
  final NutritionGoal goal;

  /// Scopul ales de om.
  final NutritionGoal chosenGoal;
  final GoalRestriction restriction;

  /// Metabolismul de repaus, rotunjit la 1 kcal.
  final int restingKcal;
  final double factor;

  /// Menținerea și ținta, rotunjite la 10 kcal.
  final int maintenanceKcal;
  final int kcal;
  final int proteinG;
  final int fatG;
  final int carbsG;

  /// `null` la Menținere.
  final WeeklyPace? pace;

  /// Scopul ales nu e permis, deci ținta a trecut la Menținere.
  bool get movedToMaintenance => goal != chosenGoal;

  /// Ținta minus menținerea: negativ la Slăbire.
  int get differenceKcal => kcal - maintenanceKcal;
}

/// Formulele, factorii și limitele din `design/DESIGN-nutritie.md`. De verificat de un nutriționist
/// înainte de lansare (LANSARE.md).
abstract final class NutritionCalculator {
  static const double minLoseBmi = 18.5;

  /// Slăbire: −15% din menținere, dar cel mult −500 kcal.
  static const double loseShare = 0.15;
  static const double maxDeficitKcal = 500;

  /// Masă musculară: +250 kcal.
  static const double gainKcal = 250;

  static const double proteinPerKg = 1.6;
  static const double fatShare = 0.27;
  static const double minFatPerKg = 0.6;

  /// Sub atâția carbohidrați, se reduc întâi grăsimile, până la minimul lor.
  static const double comfortableCarbsG = 100;

  static const double kcalPerKg = 7700;
  static const double maxFactor = 1.9;

  /// Mifflin-St Jeor: 10 × kg + 6,25 × cm − 5 × ani + constanta după sex ([sexConstant]).
  static double restingMetabolism({
    required double weightKg,
    required int heightCm,
    required int age,
    required Sex sex,
  }) => 10 * weightKg + 6.25 * heightCm - 5 * age + sexConstant(sex);

  /// +5 la bărbați, −161 la femei, media lor (−78) la „Nu specific”.
  static double sexConstant(Sex sex) => switch (sex) {
    Sex.male => 5,
    Sex.female => -161,
    Sex.unspecified => -78,
  };

  /// Factorul de activitate, din activitatea zilnică și antrenamentele pe săptămână; plafon 1,9.
  static double activityFactor(DailyActivity activity, int workoutsPerWeek) {
    final training = switch (workoutsPerWeek) {
      <= 1 => 1.2,
      <= 3 => 1.375,
      <= 5 => 1.465,
      _ => 1.55,
    };
    final daily = switch (activity) {
      DailyActivity.sitting => 0.0,
      DailyActivity.standing => 0.1,
      DailyActivity.physical => 0.2,
    };
    return math.min(training + daily, maxFactor);
  }

  /// [communityUnder18]: categoria de vârstă din Comunitate e sub 18 ani.
  static GoalRestriction restrictionOf({required int age, required double bmi, bool communityUnder18 = false}) {
    if (age < NutritionLimits.adultAge) return GoalRestriction.under18;
    if (communityUnder18) return GoalRestriction.ageCategory;
    return bmi < minLoseBmi ? GoalRestriction.lowBmi : GoalRestriction.none;
  }

  /// Caloriile țintei (nerotunjite) și podeaua sub care nu coboară nici după rotunjire.
  static ({double kcal, double floor}) goalKcal({
    required NutritionGoal goal,
    required double resting,
    required double maintenance,
  }) {
    final floor = math.max(resting, maintenance - maxDeficitKcal);
    final kcal = switch (goal) {
      NutritionGoal.maintain => maintenance,
      NutritionGoal.lose => maintenance - maintenance * loseShare,
      NutritionGoal.gain => maintenance + gainKcal,
    };
    return (kcal: math.max(kcal, floor), floor: floor);
  }

  /// La 10 kcal, dar niciodată sub [floor].
  static int roundKcal(double kcal, {double floor = 0}) {
    final rounded = (kcal / 10).round() * 10;
    // O eroare de virgulă mobilă nu trebuie să urce ținta cu 10 kcal.
    return rounded >= floor - 1e-6 ? rounded : (floor / 10).ceil() * 10;
  }

  /// Macronutrienții pentru [kcal]: proteine 1,6 g/kg; grăsimi 27% (minimum 0,6 g/kg); restul
  /// carbohidrați (minimum 0), cu grăsimile reduse până la minim dacă ar ieși sub 100 g.
  static ({int protein, int fat, int carbs}) macros({required int kcal, required double weightKg}) {
    final protein = proteinPerKg * weightKg;
    final minFat = minFatPerKg * weightKg;
    var fat = math.max(kcal * fatShare / 9, minFat);
    double carbs() => (kcal - protein * 4 - fat * 9) / 4;
    if (carbs() < comfortableCarbsG) {
      final fitting = (kcal - protein * 4 - comfortableCarbsG * 4) / 9;
      fat = math.max(math.min(fat, fitting), minFat);
    }
    return (protein: protein.round(), fat: fat.round(), carbs: math.max(0, carbs()).round());
  }

  /// (diferența zilnică × 7) / 7 700, ca interval rotunjit la 0,1 kg, fără semn. `null` fără diferență.
  static WeeklyPace? weeklyPace(int dailyDifferenceKcal) {
    if (dailyDifferenceKcal == 0) return null;
    // În zecimi de kg, cu o toleranță pentru virgula mobilă: 0,3 exact rămâne 0,3, nu 0,3–0,4.
    final tenths = dailyDifferenceKcal.abs() * 7 / kcalPerKg * 10;
    return (low: (tenths + 1e-9).floor() / 10, high: (tenths - 1e-9).ceil() / 10);
  }

  static NutritionTarget target({
    required NutritionBody body,
    required NutritionGoal goal,
    required int workoutsPerWeek,
    required DateTime today,
    bool communityUnder18 = false,
  }) {
    final age = body.ageOn(today);
    final resting = restingMetabolism(
      weightKg: body.weightKg,
      heightCm: body.heightCm,
      age: age,
      sex: body.sex,
    );
    final factor = activityFactor(body.activity, workoutsPerWeek);
    final maintenance = resting * factor;
    final restriction = restrictionOf(age: age, bmi: body.bmi, communityUnder18: communityUnder18);
    final effective = restriction.allowed.contains(goal) ? goal : NutritionGoal.maintain;
    final wanted = goalKcal(goal: effective, resting: resting, maintenance: maintenance);
    final maintenanceKcal = roundKcal(maintenance, floor: resting);
    final kcal = roundKcal(wanted.kcal, floor: wanted.floor);
    final split = macros(kcal: kcal, weightKg: body.weightKg);
    return NutritionTarget(
      goal: effective,
      chosenGoal: goal,
      restriction: restriction,
      restingKcal: resting.round(),
      factor: factor,
      maintenanceKcal: maintenanceKcal,
      kcal: kcal,
      proteinG: split.protein,
      fatG: split.fat,
      carbsG: split.carbs,
      pace: effective == NutritionGoal.maintain ? null : weeklyPace(kcal - maintenanceKcal),
    );
  }
}
