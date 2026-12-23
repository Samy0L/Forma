import '../../../core/domain/muscle.dart';
import '../../onboarding/domain/equipment.dart';
import '../../onboarding/domain/onboarding_answers.dart';
import '../../plan/domain/exercise.dart';
import '../../plan/domain/exercise_catalog.dart';
import '../../plan/domain/session_templates.dart';

/// „De ce?” din Înlocuire.
enum ReplacementReason {
  /// „Aparat ocupat”: alt aparat decât cel de acum.
  busy,

  /// „Nu-mi place”.
  dislike,

  /// „Simt disconfort”: fără exerciții care solicită aceleași zone.
  discomfort,
}

/// O variantă propusă în Înlocuire.
class ReplacementOption {
  const ReplacementOption({required this.exercise, required this.closest});

  final Exercise exercise;

  /// „CEA MAI APROPIATĂ”: prima variantă.
  final bool closest;
}

/// Variantele pentru Înlocuire (Inlocuire.dc.html): doar exerciții posibile cu echipamentul
/// profilului activ, pentru aceiași mușchi, fără zonele cu durere și fără ce e deja în sesiune.
///
/// Ordinea: întâi exercițiile din aceeași categorie de mișcare (același slot din plan), apoi
/// după cât de mult se suprapun mușchii; varianta a doua și a treia preferă alt aparat, ca
/// utilizatorul să aibă de ales.
abstract final class ReplacementFinder {
  static const int maxOptions = 3;

  static List<ReplacementOption> find({
    required ExerciseId current,
    required Set<ExerciseId> inSession,
    required Set<EquipmentType> equipment,
    required Set<BodyArea> injuries,
    ReplacementReason? reason,
  }) {
    final from = ExerciseCatalog.byId(current);
    final slots = SessionTemplates.patterns.where((slot) => slot.contains(current)).toList();

    final scored = <(Exercise, double)>[];
    for (final candidate in ExerciseCatalog.all) {
      if (candidate.id == current || inSession.contains(candidate.id)) continue;
      if (ExerciseCatalog.retired.contains(candidate.id)) continue;
      if (!candidate.isAvailableWith(equipment) || candidate.stressesAny(injuries)) continue;
      if (candidate.isMobility != from.isMobility) continue;
      if (!candidate.primaryMuscles.any(from.primaryMuscles.contains)) continue;
      if (reason == ReplacementReason.busy && from.gear != null && candidate.gear == from.gear) continue;
      if (reason == ReplacementReason.discomfort && candidate.stressesAny(from.stresses)) continue;
      scored.add((candidate, _score(from, candidate, slots)));
    }

    // Stabil: la scor egal rămâne ordinea din catalog.
    final picked = <Exercise>[];
    final gears = <EquipmentType?>{};
    while (picked.length < maxOptions && scored.isNotEmpty) {
      var best = 0;
      var bestScore = double.negativeInfinity;
      for (var i = 0; i < scored.length; i++) {
        final (exercise, score) = scored[i];
        final adjusted = score - (gears.contains(exercise.gear) ? _sameGearPenalty : 0);
        if (adjusted > bestScore) {
          best = i;
          bestScore = adjusted;
        }
      }
      final (exercise, _) = scored.removeAt(best);
      picked.add(exercise);
      gears.add(exercise.gear);
    }

    return [for (final (i, exercise) in picked.indexed) ReplacementOption(exercise: exercise, closest: i == 0)];
  }

  static const double _sameSlot = 4;
  static const double _primaryWeight = 2;
  static const double _secondaryWeight = 1;
  static const double _sameGearPenalty = 1.5;

  static double _score(Exercise from, Exercise candidate, List<List<ExerciseId>> slots) {
    final sameSlot = slots.any((slot) => slot.contains(candidate.id));
    return (sameSlot ? _sameSlot : 0) +
        _primaryWeight * _jaccard(from.primaryMuscles, candidate.primaryMuscles) +
        _secondaryWeight * _jaccard(from.allMuscles, candidate.allMuscles);
  }

  static double _jaccard(Set<Muscle> a, Set<Muscle> b) {
    final union = a.union(b);
    return union.isEmpty ? 0 : a.intersection(b).length / union.length;
  }
}

extension on Exercise {
  Set<Muscle> get allMuscles => {...primaryMuscles, ...secondaryMuscles};
}
