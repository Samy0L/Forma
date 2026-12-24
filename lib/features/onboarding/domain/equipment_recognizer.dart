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

/// De ce poza nu poate fi recunoscută în cloud: utilizatorul alege aparatul singur (7C).
enum ManualReason {
  /// Fără cont: recunoașterea în cloud cere un cont (acordul și limita zilnică stau în cont).
  noAccount,

  /// Fără acordul „Recunoaștere aparate în cloud” (necerut încă, refuzat sau retras).
  noConsent,

  /// Fără internet (sau serverul nu răspunde deloc).
  offline,

  /// Limita zilnică de scanări a contului e atinsă.
  dailyLimit,

  /// Serverul sau modelul a dat o eroare, a depășit timpul ori a trimis un răspuns invalid.
  failed,
}

/// Ce a ieșit din recunoașterea unei poze.
sealed class Recognition {
  const Recognition();
}

/// Aparatul sigur (cu eticheta volt) sau nimic recunoscut („N-am recunoscut”), ca până acum.
final class RecognitionFound extends Recognition {
  const RecognitionFound(this.result);

  static const RecognitionFound nothing = RecognitionFound(
    RecognitionResult.empty,
  );

  final RecognitionResult result;
}

/// Nesigur: 2–3 variante între care alege utilizatorul („Confirmă”).
final class RecognitionUnsure extends Recognition {
  const RecognitionUnsure(this.detection);

  /// [Detection.alternatives] are 2–3 variante; [Detection.type] e cea mai probabilă.
  final Detection detection;
}

/// Poza nu a fost recunoscută automat; utilizatorul alege aparatul din listă.
final class RecognitionManual extends Recognition {
  const RecognitionManual(this.reason);

  final ManualReason reason;
}

/// Recunoașterea aparatelor dintr-o poză.
///
/// Implementări: `CloudEquipmentRecognizer` (funcția de pe server, cu acord), `ManualEquipmentRecognizer`
/// (fără cont, acord sau server) și `MockEquipmentRecognizer` (teste și build-uri fără configurare).
/// `equipmentRecognizerProvider` alege implementarea după starea contului.
abstract interface class EquipmentRecognizer {
  /// Pragul de la care o detectare e afișată ca sigură.
  static const double confidentThreshold = 0.6;

  Future<Recognition> recognize(
    CapturedPhoto photo, {
    required EquipmentProfileKind profile,
  });
}
