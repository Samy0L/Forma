import '../../onboarding/domain/equipment.dart';
import '../../plan/domain/exercise.dart';
import '../../plan/domain/start_weight.dart';

/// Seria de încălzire de la primul exercițiu cu greutate: o serie ușoară, care nu intră în istoric
/// (deci nici la serii, volum, recorduri sau progresie).
///
/// Cifrele sunt de verificat de un antrenor (LANSARE.md).
abstract final class WarmupSet {
  /// Partea din greutatea de lucru.
  static const double fraction = 0.5;
  static const int reps = 8;

  /// Bara goală: dreaptă și EZ.
  static const double straightBarKg = 20;
  static const double ezBarKg = 10;

  /// Cea mai mică greutate posibilă: bara goală sau un pas al aparatului; `null` la greutatea corpului.
  static double? minimumKg(Exercise exercise) => exercise.load == LoadKind.barbell
      ? (exercise.gear == EquipmentType.ezBar ? ezBarKg : straightBarKg)
      : exercise.load.stepKg;

  /// Greutatea seriei, rotunjită la pas și cel puțin [minimumKg]. `null` = fără serie de încălzire:
  /// greutatea corpului sau o greutate de lucru care nu e peste minim (nu există ceva mai ușor).
  static double? weightKg(Exercise exercise, double? workingKg) {
    final step = exercise.load.stepKg;
    final minimum = minimumKg(exercise);
    if (step == null || minimum == null || workingKg == null) return null;
    final rounded = (workingKg * fraction / step).round() * step;
    final weight = rounded < minimum ? minimum : rounded;
    return weight < workingKg ? weight : null;
  }
}
