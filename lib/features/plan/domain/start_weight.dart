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
