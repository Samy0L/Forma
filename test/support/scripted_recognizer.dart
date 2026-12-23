import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/equipment_recognizer.dart';

/// Recunoaștere cu rezultatele date dinainte, în ordine (după ultimul: „N-am recunoscut”).
class ScriptedRecognizer implements EquipmentRecognizer {
  ScriptedRecognizer(this.results);

  final List<Recognition> results;
  final List<CapturedPhoto> photos = [];

  @override
  Future<Recognition> recognize(CapturedPhoto photo, {required EquipmentProfileKind profile}) async {
    photos.add(photo);
    return photos.length <= results.length ? results[photos.length - 1] : RecognitionFound.nothing;
  }
}
