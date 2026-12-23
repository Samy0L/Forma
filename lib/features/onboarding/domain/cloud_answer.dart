import 'equipment.dart';
import 'equipment_recognizer.dart';

/// Răspunsul funcției `recognize-equipment`, verificat încă o dată pe telefon.
///
/// Regulile sunt aceleași ca în `supabase/functions/_shared/equipment_recognition.json` (folosite și
/// de funcție, și de `tool/vision_eval`); testele trec prin același set de cazuri.
abstract final class CloudAnswer {
  static const int minAlternatives = 2;
  static const int maxAlternatives = 3;

  /// Întreaga poză: modelul nu dă un chenar, iar eticheta stă oricum pe cadrul camerei.
  static const NormalizedRect wholePhoto = NormalizedRect(0, 0, 1, 1);

  /// Transformă răspunsul în [Recognition]; aruncă [FormatException] dacă nu respectă regulile.
  static Recognition parse(Object? json) {
    if (json is! Map) throw const FormatException('răspunsul nu e un obiect');
    final keys = json.keys.toSet();
    const allowed = {'status', 'type', 'alternatives', 'confidence', 'remaining'};
    if (!allowed.containsAll(keys) || !keys.containsAll(const {'status', 'type', 'alternatives', 'confidence'})) {
      throw const FormatException('câmpuri lipsă sau în plus');
    }
    final status = json['status'];
    final confidence = json['confidence'];
    if (confidence is! num || confidence is bool || confidence < 0 || confidence > 1) {
      throw const FormatException('încredere invalidă');
    }
    final rawAlternatives = json['alternatives'];
    if (rawAlternatives is! List) throw const FormatException('variantele nu sunt o listă');
    final alternatives = [for (final a in rawAlternatives) _type(a)];
    if (alternatives.toSet().length != alternatives.length) throw const FormatException('variante repetate');
    final rawType = json['type'];
    final type = rawType == null ? null : _type(rawType);

    switch (status) {
      case 'confident':
        if (type == null || alternatives.isNotEmpty) throw const FormatException('„sigur” cere un tip, fără variante');
        // „Sigur” de la model rămâne sigur pe ecran, chiar dacă încrederea lui e sub prag.
        final shown = confidence < EquipmentRecognizer.confidentThreshold
            ? EquipmentRecognizer.confidentThreshold
            : confidence.toDouble();
        return RecognitionFound(RecognitionResult([Detection(type: type, confidence: shown, box: wholePhoto)]));
      case 'unsure':
        if (alternatives.length < minAlternatives || alternatives.length > maxAlternatives) {
          throw const FormatException('„nesigur” cere 2–3 variante');
        }
        if (type != null && !alternatives.contains(type)) throw const FormatException('tipul nu e printre variante');
        return RecognitionUnsure(
          Detection(
            type: type ?? alternatives.first,
            confidence: confidence.toDouble(),
            box: wholePhoto,
            alternatives: alternatives,
          ),
        );
      case 'none':
        if (type != null || alternatives.isNotEmpty) throw const FormatException('„nimic” nu are tip sau variante');
        return RecognitionFound.nothing;
      default:
        throw const FormatException('stare necunoscută');
    }
  }

  static EquipmentType _type(Object? value) {
    if (value is String) {
      for (final t in EquipmentType.values) {
        if (t.name == value) return t;
      }
    }
    throw const FormatException('tip necunoscut');
  }
}
