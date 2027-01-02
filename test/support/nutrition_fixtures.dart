import 'package:forma/features/nutrition/domain/food.dart';
import 'package:forma/features/nutrition/domain/nutrition_journal.dart';
import 'package:forma/features/nutrition/domain/nutrition_profile.dart';
import 'package:forma/features/nutrition/domain/nutrition_settings.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart' show Sex;

/// Alimentele din `JurnalZi.dc.html` și `AdaugaAliment.dc.html`.
final FoodCatalog designFoods = FoodCatalog(const [
  Food(
    id: 'egg-boiled',
    name: FoodText(ro: 'Ou fiert', en: 'Boiled egg'),
    per100g: Nutrients(kcal: 155, protein: 12.6, fat: 10.6, carbs: 1.1),
    portions: [
      FoodPortion(
        unit: FoodUnit.piece,
        grams: 50,
        note: FoodText(ro: 'fără coajă', en: 'without the shell'),
      ),
    ],
    common: true,
  ),
  Food(
    id: 'bread-whole-wheat',
    name: FoodText(ro: 'Pâine integrală', en: 'Whole wheat bread'),
    per100g: Nutrients(kcal: 252, protein: 12.5, fat: 3.5, carbs: 42.7),
    portions: [FoodPortion(unit: FoodUnit.slice, grams: 28)],
    common: true,
  ),
  Food(
    id: 'avocado',
    name: FoodText(ro: 'Avocado', en: 'Avocado'),
    detail: FoodText(ro: 'crud', en: 'raw'),
    per100g: Nutrients(kcal: 160, protein: 2, fat: 14.7, carbs: 8.5),
    portions: [
      FoodPortion(
        unit: FoodUnit.piece,
        grams: 200,
        note: FoodText(ro: 'fără coajă și sâmbure', en: 'without skin and pit'),
      ),
    ],
  ),
  Food(
    id: 'guacamole',
    name: FoodText(ro: 'Guacamole', en: 'Guacamole'),
    per100g: Nutrients(kcal: 157, protein: 2, fat: 14.2, carbs: 8.5),
    aliases: ['avocado'],
  ),
  Food(
    id: 'oil-avocado',
    name: FoodText(ro: 'Ulei de avocado', en: 'Avocado oil'),
    per100g: Nutrients(kcal: 884, protein: 0, fat: 100, carbs: 0),
    portions: [
      FoodPortion(unit: FoodUnit.tablespoon, grams: 14),
      FoodPortion(unit: FoodUnit.teaspoon, grams: 4.5),
    ],
    listedPer: FoodUnit.tablespoon,
  ),
  Food(
    id: 'chicken-breast-grilled',
    name: FoodText(ro: 'Piept de pui', en: 'Chicken breast'),
    detail: FoodText(ro: 'la grătar', en: 'grilled'),
    per100g: Nutrients(kcal: 165, protein: 31, fat: 3.6, carbs: 0),
    common: true,
  ),
  Food(
    id: 'rice-white-boiled',
    name: FoodText(ro: 'Orez alb', en: 'White rice'),
    detail: FoodText(ro: 'fiert', en: 'boiled'),
    per100g: Nutrients(kcal: 130, protein: 2.7, fat: 0.3, carbs: 28.2),
    portions: [FoodPortion(unit: FoodUnit.cup, grams: 158)],
    common: true,
  ),
  Food(
    id: 'banana',
    name: FoodText(ro: 'Banană', en: 'Banana'),
    per100g: Nutrients(kcal: 89, protein: 1.1, fat: 0.3, carbs: 22.8),
    portions: [
      FoodPortion(
        unit: FoodUnit.piece,
        grams: 118,
        note: FoodText(ro: 'fără coajă', en: 'without the peel'),
      ),
    ],
    common: true,
  ),
]);

/// Omul din design: 78 kg, 180 cm, 24 de ani, bărbat, stă mai mult jos.
NutritionSettings designNutrition({
  bool enabled = true,
  NutritionGoal goal = NutritionGoal.maintain,
  double weightKg = 78,
  int heightCm = 180,
  int age = 24,
  Sex sex = Sex.male,
  DateTime? updatedAt,
}) => NutritionSettings(
  enabled: enabled,
  body: NutritionBody(
    weightKg: weightKg,
    heightCm: heightCm,
    age: age,
    ageSetOn: DateTime(2026, 12, 18),
    sex: sex,
    activity: DailyActivity.sitting,
  ),
  goal: goal,
  updatedAt: updatedAt ?? DateTime(2026, 12, 18, 8),
);

JournalEntry foodEntry(
  String foodId,
  Meal meal,
  FoodUnit unit,
  double amount, {
  String? id,
  DateTime? at,
  DateTime? updatedAt,
}) => JournalEntry.of(
  id: id ?? '$foodId-${meal.name}',
  food: designFoods.byId(foodId)!,
  meal: meal,
  unit: unit,
  amount: amount,
  addedAt: at ?? DateTime(2026, 12, 18, 9),
  updatedAt: updatedAt,
);

/// Ziua din `JurnalZi.dc.html`, pe 18 decembrie 2026 (`designNow`): micul dejun și prânzul.
NutritionJournal designJournal() => NutritionJournal.empty.withDay(
  NutritionDay(
    date: DateTime(2026, 12, 18),
    entries: [
      foodEntry('egg-boiled', Meal.breakfast, FoodUnit.piece, 2),
      foodEntry('bread-whole-wheat', Meal.breakfast, FoodUnit.slice, 2),
      foodEntry('avocado', Meal.breakfast, FoodUnit.gram, 70),
      foodEntry('chicken-breast-grilled', Meal.lunch, FoodUnit.gram, 150),
      foodEntry('rice-white-boiled', Meal.lunch, FoodUnit.gram, 200),
      foodEntry('banana', Meal.snacks, FoodUnit.piece, 1),
    ],
  ),
);
