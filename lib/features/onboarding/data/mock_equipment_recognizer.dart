import '../domain/equipment.dart';
import '../domain/equipment_recognizer.dart';

/// Recunoaștere simulată: la fiecare poză întoarce următorul aparat din listă, ignorând poza.
/// Doar pentru teste și pentru build-urile fără configurarea serverului (`env/<mediu>.json`).
///
/// Sala urmează lista din Echipament.dc.html (presă piept, scripete, bancă, gantere,
/// presă picioare, bară nesigură dreaptă/EZ). Prima poză aduce și sugestia „Gantere?”
/// din Scanare.dc.html. Acasă: ganterele, banca și bicicleta, apoi echipamentul de acasă din
/// prompturile pentru clipuri (rack, scripete de perete, bancă romană, atașament pentru picioare,
/// roată pentru abdomen, benzi). După ultimul aparat nu mai găsește nimic nou.
class MockEquipmentRecognizer implements EquipmentRecognizer {
  MockEquipmentRecognizer({this.latency = const Duration(milliseconds: 400)});

  /// Cât „durează” analiza, ca ecranul să-și arate starea de așteptare.
  final Duration latency;

  /// Cadrul din Scanare.dc.html: 262×356 la (64, 196) într-un ecran de 390×844.
  static const NormalizedRect frameBox = NormalizedRect(64 / 390, 196 / 844, 262 / 390, 356 / 844);

  /// Sugestia „Gantere?”: 72×54 la (16, 558).
  static const NormalizedRect hintBox = NormalizedRect(16 / 390, 558 / 844, 72 / 390, 54 / 844);

  static const List<Detection> gymSequence = [
    Detection(type: EquipmentType.chestPressMachine, confidence: 0.94, box: frameBox),
    Detection(type: EquipmentType.cableStation, confidence: 0.91, box: frameBox),
    Detection(type: EquipmentType.adjustableBench, confidence: 0.88, box: frameBox),
    Detection(type: EquipmentType.dumbbells, confidence: 0.86, box: frameBox),
    Detection(type: EquipmentType.legPressMachine, confidence: 0.92, box: frameBox),
    Detection(
      type: EquipmentType.barbell,
      confidence: 0.71,
      box: frameBox,
      alternatives: [EquipmentType.barbell, EquipmentType.ezBar],
    ),
  ];

  static const List<Detection> homeSequence = [
    Detection(type: EquipmentType.adjustableDumbbells, confidence: 0.9, box: frameBox),
    Detection(type: EquipmentType.adjustableBench, confidence: 0.87, box: frameBox),
    Detection(type: EquipmentType.exerciseBike, confidence: 0.83, box: frameBox),
    Detection(type: EquipmentType.powerRack, confidence: 0.89, box: frameBox),
    Detection(type: EquipmentType.wallCable, confidence: 0.84, box: frameBox),
    Detection(type: EquipmentType.romanChair, confidence: 0.81, box: frameBox),
    Detection(type: EquipmentType.benchLegAttachment, confidence: 0.77, box: frameBox),
    Detection(type: EquipmentType.abWheel, confidence: 0.8, box: frameBox),
    Detection(type: EquipmentType.resistanceBands, confidence: 0.76, box: frameBox),
  ];

  static const Detection _dumbbellHint = Detection(
    type: EquipmentType.dumbbells,
    confidence: 0.42,
    box: hintBox,
  );

  final Map<EquipmentProfileKind, int> _next = {};

  @override
  Future<Recognition> recognize(CapturedPhoto photo, {required EquipmentProfileKind profile}) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final sequence = profile == EquipmentProfileKind.gym ? gymSequence : homeSequence;
    final index = _next[profile] ?? 0;
    if (index >= sequence.length) return RecognitionFound.nothing;
    _next[profile] = index + 1;
    return RecognitionFound(
      RecognitionResult([
        sequence[index],
        if (profile == EquipmentProfileKind.gym && index == 0) _dumbbellHint,
      ]),
    );
  }
}
