import '../../exercise/domain/clip_timing.dart';
import '../../plan/domain/exercise.dart';
import '../../plan/domain/exercise_catalog.dart';
import 'exercise_key.dart';

/// Ghidul unui exercițiu într-o limbă: 3 pași și greșeala frecventă.
class GuideText {
  const GuideText({required this.steps, required this.mistake});

  final List<String> steps;
  final String mistake;
}

/// Corecturile de pe server, validate pe telefon (`exercise_catalog()`, pasul 14).
///
/// Fiecare grup de câmpuri se validează separat: ghidul pe fiecare limbă, greutatea de start,
/// seriile, repetările sau secundele, „scos din planurile noi”, clipul. Un grup nevalid se ignoră
/// (rămâne valoarea din cod), restul se aplică. Id-urile pe care aplicația nu le cunoaște se ignoră.
class CatalogCorrections {
  const CatalogCorrections({
    this.version = 0,
    this.exercises = const {},
    this.retired = const {},
    this.guides = const {},
    this.clips = const {},
  });

  static const CatalogCorrections none = CatalogCorrections();

  static const int maxSets = 6;
  static const int maxReps = 30;
  static const int minHoldSeconds = 5;
  static const int maxHoldSeconds = 300;
  static const double maxLoadKg = 200;
  static const int maxGuideLength = 300;
  static const Set<String> languages = {'ro', 'en'};

  /// Versiunea catalogului de pe server (0 = doar catalogul din cod).
  final int version;
  final Map<ExerciseId, ExerciseCorrection> exercises;
  final Set<ExerciseId> retired;

  /// Ghidurile, pe limbă (`ro`, `en`).
  final Map<ExerciseId, Map<String, GuideText>> guides;
  final Map<ExerciseId, ClipTiming> clips;

  /// Ghidul de pe server pentru [languageCode] sau `null` (rămân textele din ARB).
  GuideText? guide(ExerciseId id, String languageCode) => guides[id]?[languageCode];

  /// Versiunea unui răspuns salvat, fără să-l valideze tot; 0 dacă lipsește.
  static int versionOf(Map<String, Object?> json) => switch (json['version']) {
    final int v when v >= 0 => v,
    _ => 0,
  };

  /// Citește răspunsul serverului. Aruncă [FormatException] doar dacă forma de ansamblu e greșită
  /// (fără versiune sau fără listă de exerciții); câmpurile nevalide doar se ignoră.
  static CatalogCorrections parse(Map<String, Object?> json) {
    final version = json['version'];
    final list = json['exercises'];
    if (version is! int || version < 0) throw const FormatException('catalog: versiune lipsă');
    if (list is! List) throw const FormatException('catalog: lista de exerciții lipsește');

    final exercises = <ExerciseId, ExerciseCorrection>{};
    final retired = <ExerciseId>{};
    final guides = <ExerciseId, Map<String, GuideText>>{};
    final clips = <ExerciseId, ClipTiming>{};
    for (final raw in list) {
      if (raw is! Map) continue;
      final key = raw['id'];
      final id = key is String ? ExerciseKey.parse(key) : null;
      // Un id necunoscut sau repetat: primul rând rămâne.
      if (id == null || exercises.containsKey(id) || guides.containsKey(id) || clips.containsKey(id)) continue;
      final exercise = ExerciseCatalog.bundledById(id);

      final correction = ExerciseCorrection(
        defaultLoadKg: _load(raw['default_load_kg'], exercise),
        sets: _inRange(raw['sets'], 1, maxSets),
        dose: switch (exercise.prescription.dose) {
          RepsDose() => _inRange(raw['reps'], 1, maxReps).let(RepsDose.new),
          HoldDose() => _inRange(raw['hold_seconds'], minHoldSeconds, maxHoldSeconds).let(HoldDose.new),
        },
      );
      if (!correction.isEmpty) exercises[id] = correction;
      if (raw['retired'] == true) retired.add(id);
      final guide = _guides(raw['guide']);
      if (guide.isNotEmpty) guides[id] = guide;
      if (ClipTiming.parse(raw['clip']) case final clip?) clips[id] = clip;
    }
    return CatalogCorrections(
      version: version,
      exercises: Map.unmodifiable(exercises),
      retired: Set.unmodifiable(retired),
      guides: Map.unmodifiable(guides),
      clips: Map.unmodifiable(clips),
    );
  }

  /// Greutatea de start: doar la exercițiile cu greutăți, peste 0, cel mult [maxLoadKg] și
  /// multiplu de pasul aparatului (altfel stepper-ul n-ar mai ajunge la ea).
  static double? _load(Object? value, Exercise exercise) {
    final step = exercise.load.stepKg;
    if (value is! num || step == null || !value.isFinite) return null;
    final kg = value.toDouble();
    if (kg <= 0 || kg > maxLoadKg) return null;
    final steps = kg / step;
    return (steps - steps.round()).abs() < 1e-6 ? kg : null;
  }

  static int? _inRange(Object? value, int min, int max) => switch (value) {
    final int v when v >= min && v <= max => v,
    _ => null,
  };

  static Map<String, GuideText> _guides(Object? value) {
    if (value is! Map) return const {};
    return {
      for (final MapEntry(:key, :value) in value.entries)
        if (languages.contains(key)) key as String: ?_guide(value),
    };
  }

  static GuideText? _guide(Object? value) {
    if (value is! Map || value.length != 2) return null;
    final steps = value['steps'];
    final mistake = _text(value['mistake']);
    if (steps is! List || steps.length != 3 || mistake == null) return null;
    final texts = [for (final s in steps) _text(s)];
    if (texts.contains(null)) return null;
    return GuideText(steps: List.unmodifiable(texts.cast<String>()), mistake: mistake);
  }

  static String? _text(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty || text.length > maxGuideLength ? null : text;
  }
}

extension on int? {
  T? let<T>(T Function(int) f) => this == null ? null : f(this!);
}
