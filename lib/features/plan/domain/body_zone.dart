import '../../../core/domain/muscle.dart';
import 'exercise.dart';

/// Zona corpului unui exercițiu, după mușchii principali: pentru greutățile implicite (după sex)
/// și pentru accentul planului.
enum BodyZone {
  /// Piept, spate, umeri, brațe.
  upper,

  /// Fesieri, șolduri, coapse, gambe.
  lower,

  /// Abdomen, zona lombară, mobilitate: nu intră în accent și nu își schimbă greutatea după sex.
  core;

  static const Set<Muscle> _upper = {
    Muscle.shoulders,
    Muscle.chest,
    Muscle.biceps,
    Muscle.triceps,
    Muscle.forearms,
    Muscle.upperBack,
  };
  static const Set<Muscle> _lower = {Muscle.glutes, Muscle.hips, Muscle.quads, Muscle.hamstrings, Muscle.calves};

  /// Zona cu cei mai mulți mușchi principali; la egalitate sau fără niciunul, [core].
  static BodyZone of(Exercise exercise) {
    if (exercise.isMobility) return core;
    final upper = exercise.primaryMuscles.where(_upper.contains).length;
    final lower = exercise.primaryMuscles.where(_lower.contains).length;
    if (upper > lower) return BodyZone.upper;
    if (lower > upper) return BodyZone.lower;
    return core;
  }
}
