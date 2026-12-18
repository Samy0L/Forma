import 'dart:typed_data';

import 'equipment.dart';

/// O poză făcută cu camera sau aleasă din galerie. Stă doar în memorie.
class CapturedPhoto {
  const CapturedPhoto(this.bytes);

  final Uint8List bytes;
}

/// Dreptunghi în coordonate relative la poză (0–1), pentru chenarul unei detectări.
class NormalizedRect {
  const NormalizedRect(this.left, this.top, this.width, this.height);

  final double left;
  final double top;
  final double width;
  final double height;
}

/// Un aparat găsit într-o poză.
class Detection {
  const Detection({
    required this.type,
    required this.confidence,
    required this.box,
    this.alternatives = const [],
  });

  /// Varianta cea mai probabilă.
  final EquipmentType type;

  /// 0–1. Sub [EquipmentRecognizer.confidentThreshold] detectarea e doar o sugestie („Gantere?”).
  final double confidence;

  final NormalizedRect box;

  /// Variante între care modelul nu se poate decide (ex. bară dreaptă / EZ).
  final List<EquipmentType> alternatives;

  bool get isConfident => confidence >= EquipmentRecognizer.confidentThreshold;

  /// Ce intră în lista de echipament dacă utilizatorul păstrează detectarea.
  EquipmentItem toItem() =>
      alternatives.length > 1 ? EquipmentItem.unsure(type, alternatives) : EquipmentItem.confirmed(type);
}

/// Rezultatul recunoașterii pe o poză: detectarea principală plus sugestii cu încredere mică.
class RecognitionResult {
  const RecognitionResult(this.detections);

  static const RecognitionResult empty = RecognitionResult([]);

  /// Ordonate descrescător după încredere.
  final List<Detection> detections;

  /// Detectarea afișată cu eticheta volt („Presă piept la aparat · sigur 94%”).
  Detection? get primary {
    for (final d in detections) {
      if (d.isConfident) return d;
    }
    return null;
  }

  /// Sugestiile nesigure, desenate cu chenar punctat („Gantere?”).
  List<Detection> get hints => [
    for (final d in detections)
      if (!d.isConfident) d,
  ];
}

/// Recunoașterea aparatelor dintr-o poză.
///
/// Implementarea de acum e un mock (`MockEquipmentRecognizer`). Un serviciu real (model pe
/// dispozitiv sau API) implementează aceeași interfață și se schimbă doar provider-ul.
abstract interface class EquipmentRecognizer {
  /// Pragul de la care o detectare e afișată ca sigură.
  static const double confidentThreshold = 0.6;

  Future<RecognitionResult> recognize(CapturedPhoto photo, {required EquipmentProfileKind profile});
}
