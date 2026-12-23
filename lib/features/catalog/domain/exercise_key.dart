import '../../plan/domain/exercise.dart';

/// Id-ul unui exercițiu pe server și numele clipului lui: id-ul din aplicație scris cu `_`
/// (`dumbbellShoulderPress` → `dumbbell_shoulder_press`, clipul `dumbbell_shoulder_press.mp4`).
abstract final class ExerciseKey {
  /// Cifrele merg împreună: `backExtension45` → `back_extension_45`.
  static String of(ExerciseId id) => id.name.replaceAllMapped(RegExp('[A-Z]|[0-9]+'), (m) => '_${m[0]!.toLowerCase()}');

  /// `null` pentru un id pe care aplicația nu-l cunoaște.
  static ExerciseId? parse(String key) => _byKey[key];

  /// Numele fișierului din bucket-ul `exercise-clips`.
  static String clipFile(ExerciseId id) => '${of(id)}.mp4';

  static final Map<String, ExerciseId> _byKey = {for (final id in ExerciseId.values) of(id): id};
}
