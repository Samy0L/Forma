import '../domain/equipment.dart';
import '../domain/equipment_recognizer.dart';

/// Fără recunoaștere automată (fără cont, fără acord): poza ajută doar la alegerea manuală.
/// Nu trimite poza nicăieri.
class ManualEquipmentRecognizer implements EquipmentRecognizer {
  const ManualEquipmentRecognizer(this.reason);

  final ManualReason reason;

  @override
  Future<Recognition> recognize(CapturedPhoto photo, {required EquipmentProfileKind profile}) async =>
      RecognitionManual(reason);
}
