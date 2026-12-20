import '../../onboarding/domain/onboarding_answers.dart';
import 'body_zone.dart';
import 'exercise.dart';

/// Cum se încarcă un exercițiu și cu ce pas crește greutatea (DESIGN.md §5).
enum LoadKind {
  /// Aparat cu greutăți pe ghidaj.
  machine(2.5),
  cable(2.5),
  legPress(5),

  /// Câte o gantere în fiecare mână; greutatea e pe mână, afișată „2 × N kg”.
  dumbbellPair(2),

  /// O singură gantere (ex. goblet, ramat cu un braț).
  dumbbellSingle(2),
  barbell(2.5),

  /// Greutatea corpului: fără kg.
  bodyweight(null);

  const LoadKind(this.stepKg);

  /// Pasul stepper-ului și al progresiei. `null` la greutatea corpului.
  final double? stepKg;

  bool get isWeighted => stepKg != null;
}

/// Ce ridică utilizatorul acum la un exercițiu principal (ecranul Forță).
class StrengthEntry {
  const StrengthEntry({required this.weightKg, required this.reps, this.unknown = false});

  /// Pe mână, la gantere.
  final double weightKg;
  final int reps;

  /// „Nu știu încă” → primul antrenament începe cu un set de test.
  final bool unknown;

  StrengthEntry copyWith({double? weightKg, int? reps, bool? unknown}) => StrengthEntry(
    weightKg: weightKg ?? this.weightKg,
    reps: reps ?? this.reps,
    unknown: unknown ?? this.unknown,
  );

  @override
  bool operator ==(Object other) =>
      other is StrengthEntry && other.weightKg == weightKg && other.reps == reps && other.unknown == unknown;

  @override
  int get hashCode => Object.hash(weightKg, reps, unknown);
}

/// Greutatea implicită a unui exercițiu (când nu știm ce ridică utilizatorul), după sex.
///
/// Catalogul are valorile din design, folosite pentru „Bărbat”. Pentru „Femeie” sunt mai mici,
/// mai ales la partea de sus; „Prefer să nu spun” folosește aceleași valori, cele mai prudente.
/// Rotunjite la pasul aparatului, cel puțin un pas.
abstract final class DefaultLoad {
  static const double upperFactor = 0.6;
  static const double lowerFactor = 0.8;

  static double of(Exercise exercise, Sex sex) {
    final base = exercise.defaultLoadKg;
    final step = exercise.load.stepKg;
    if (step == null || base == 0 || sex == Sex.male) return base;
    final factor = switch (BodyZone.of(exercise)) {
      BodyZone.upper => upperFactor,
      BodyZone.lower => lowerFactor,
      BodyZone.core => 1.0,
    };
    final rounded = (base * factor / step).round() * step;
    return rounded < step ? step : rounded;
  }
}

/// Greutatea de start (DESIGN.md §5, Forta.dc.html).
///
/// `1RM = w × (1 + reps / 30)` (Epley); `start = round(1RM × 0,75 / pas) × pas`, minim `w`.
abstract final class StartWeight {
  /// Pornim la ~75% din maximul estimat, ca să faci 10 repetări curate.
  static const double workingFraction = 0.75;

  static const int minReps = 1;
  static const int maxReps = 30;

  /// Maximul estimat pentru o repetare (Epley).
  static double oneRepMax(double weightKg, int reps) => weightKg * (1 + reps / 30);

  /// Maximul afișat („maxim ~26,5 kg”): rotunjit la 0,5 kg.
  static double displayedMax(double weightKg, int reps) => (oneRepMax(weightKg, reps) * 2).round() / 2;

  /// Greutatea cu care pornește planul. Nu coboară sub [weightKg]: nu porni sub ce ridici deja.
  static double start({required double weightKg, required int reps, required double stepKg}) {
    final estimate = (oneRepMax(weightKg, reps) * workingFraction / stepKg).round() * stepKg;
    return estimate < weightKg ? weightKg : estimate;
  }

  /// Greutatea de lucru după setul de test („Nu știu încă”): ~75% din maximul estimat din
  /// repetările făcute, rotunjită la pas. Spre deosebire de [start], poate coborî sub greutatea
  /// setului (dacă au ieșit puține repetări), dar nu sub un pas.
  static double fromTestSet({required double weightKg, required int reps, required double stepKg}) {
    final estimate = (oneRepMax(weightKg, reps) * workingFraction / stepKg).round() * stepKg;
    return estimate < stepKg ? stepKg : estimate;
  }

  /// Pasul stepper-ului de greutate: nu coboară sub 0.
  static double decrement(double weightKg, double stepKg) {
    final next = weightKg - stepKg;
    return next < 0 ? 0 : next;
  }

  static int clampReps(int reps) => reps.clamp(minReps, maxReps);
}
