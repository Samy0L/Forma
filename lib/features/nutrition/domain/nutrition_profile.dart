import 'package:flutter/foundation.dart';

import '../../onboarding/domain/onboarding_answers.dart' show Sex;

/// Cât se mișcă omul în afara sălii (NutritieDate).
enum DailyActivity {
  /// „Mai mult stau jos”.
  sitting,

  /// „Pe picioare o parte din zi”.
  standing,

  /// „Muncă fizică”.
  physical,
}

/// Scopul (NutritieScop).
enum NutritionGoal { maintain, lose, gain }

/// Limitele câmpurilor din NutritieDate.
abstract final class NutritionLimits {
  static const double minWeightKg = 30;
  static const double maxWeightKg = 300;
  static const int minHeightCm = 120;
  static const int maxHeightCm = 230;

  /// Aplicația e de la 16 ani.
  static const int minAge = 16;
  static const int maxAge = 100;

  /// Sub vârsta asta se calculează doar menținerea.
  static const int adultAge = 18;

  static bool isWeight(double? kg) => kg != null && kg >= minWeightKg && kg <= maxWeightKg;
  static bool isHeight(int? cm) => cm != null && cm >= minHeightCm && cm <= maxHeightCm;
  static bool isAge(int? years) => years != null && years >= minAge && years <= maxAge;

  /// „78”, „78,5” sau „78.5”: cel mult o zecimală. `null` dacă nu e un număr sau e în afara limitelor.
  static double? parseWeight(String text) {
    final clean = text.trim();
    if (!RegExp(r'^\d{1,3}([.,]\d)?$').hasMatch(clean)) return null;
    final kg = double.parse(clean.replaceAll(',', '.'));
    return isWeight(kg) ? kg : null;
  }

  static int? parseHeight(String text) {
    final cm = _integer(text);
    return isHeight(cm) ? cm : null;
  }

  static int? parseAge(String text) {
    final years = _integer(text);
    return isAge(years) ? years : null;
  }

  static int? _integer(String text) => RegExp(r'^\d{1,3}$').hasMatch(text.trim()) ? int.parse(text.trim()) : null;
}

/// Datele din NutritieDate. Date de sănătate: rămân pe telefon; în cont doar cu acordul.
@immutable
class NutritionBody {
  const NutritionBody({
    required this.weightKg,
    required this.heightCm,
    required this.age,
    required this.ageSetOn,
    required this.sex,
    required this.activity,
  });

  final double weightKg;
  final int heightCm;

  /// Vârsta scrisă de om în ziua [ageSetOn]. Anul nașterii nu se cere și nu se păstrează.
  final int age;
  final DateTime ageSetOn;

  /// Sexul pentru formulă; [Sex.unspecified] („Nu specific”) folosește media celor două formule.
  final Sex sex;
  final DailyActivity activity;

  bool get isValid =>
      NutritionLimits.isWeight(weightKg) && NutritionLimits.isHeight(heightCm) && NutritionLimits.isAge(age);

  /// Vârsta de azi: cea scrisă plus anii întregi trecuți de atunci. Ziua de naștere nu se știe, deci e
  /// cea mai mică vârstă posibilă: un minor nu trece de 18 mai devreme decât în realitate.
  int ageOn(DateTime today) {
    var years = today.year - ageSetOn.year;
    if (today.month < ageSetOn.month || (today.month == ageSetOn.month && today.day < ageSetOn.day)) years--;
    return years <= 0 ? age : age + years;
  }

  /// Indicele de masă corporală: kg / m².
  double get bmi => weightKg / ((heightCm / 100) * (heightCm / 100));

  @override
  bool operator ==(Object other) =>
      other is NutritionBody &&
      other.weightKg == weightKg &&
      other.heightCm == heightCm &&
      other.age == age &&
      other.ageSetOn == ageSetOn &&
      other.sex == sex &&
      other.activity == activity;

  @override
  int get hashCode => Object.hash(weightKg, heightCm, age, ageSetOn, sex, activity);
}
