import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/equipment_recognizer.dart';

void main() {
  const box = NormalizedRect(0.1, 0.2, 0.5, 0.6);

  test('aparat confirmat vs. nesigur', () {
    const sure = EquipmentItem.confirmed(EquipmentType.cableStation);
    const unsure = EquipmentItem.unsure(EquipmentType.barbell, [EquipmentType.barbell, EquipmentType.ezBar]);
    expect(sure.isConfirmed, isTrue);
    expect(unsure.isConfirmed, isFalse);
    expect(unsure, const EquipmentItem.unsure(EquipmentType.barbell, [EquipmentType.barbell, EquipmentType.ezBar]));
    expect(unsure, isNot(const EquipmentItem.confirmed(EquipmentType.barbell)));
  });

  test('detectarea cu variante devine aparat nesigur; fără variante, confirmat', () {
    const bar = Detection(
      type: EquipmentType.barbell,
      confidence: 0.71,
      box: box,
      alternatives: [EquipmentType.barbell, EquipmentType.ezBar],
    );
    const press = Detection(type: EquipmentType.chestPressMachine, confidence: 0.94, box: box);
    expect(bar.toItem().isConfirmed, isFalse);
    expect(press.toItem(), const EquipmentItem.confirmed(EquipmentType.chestPressMachine));
  });

  test('detectarea principală e prima sigură; cele sub prag sunt sugestii', () {
    const result = RecognitionResult([
      Detection(type: EquipmentType.chestPressMachine, confidence: 0.94, box: box),
      Detection(type: EquipmentType.dumbbells, confidence: 0.42, box: box),
    ]);
    expect(result.primary?.type, EquipmentType.chestPressMachine);
    expect(result.hints.map((d) => d.type), [EquipmentType.dumbbells]);
    expect(RecognitionResult.empty.primary, isNull);
  });
}
