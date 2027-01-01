import '../../onboarding/domain/equipment.dart';
import '../../onboarding/domain/onboarding_answers.dart';

/// Partea de cardio din încălzire (primele 3 minute), în ordinea preferinței.
///
/// Toate variantele sunt cu impact mic, fără sărituri, în ambele profiluri. O variantă nouă cu
/// sărituri n-are voie să fie prima în profilul „Acasă” (vecini, podea). Zonele solicitate
/// ([stresses]) sunt propuse de noi, de verificat de un antrenor (LANSARE.md).
enum WarmupCardio {
  exerciseBike(gear: EquipmentType.exerciseBike),

  /// Mers alert pe banda de alergat, fără alergare. Mai solicitant decât mersul pe loc, deci nu e
  /// propus la dureri de șold, genunchi sau gleznă.
  treadmillWalk(gear: EquipmentType.treadmill, stresses: {BodyArea.hip, BodyArea.knee, BodyArea.ankle}),

  /// Mers pe loc cu genunchii sus.
  highKneesMarch(stresses: {BodyArea.knee, BodyArea.hip}),

  /// Pași laterali cu brațele sus.
  sideSteps(stresses: {BodyArea.shoulder}),

  /// Mers pe loc, cu brațele pe lângă corp: rămâne mereu posibil, oricare ar fi durerile.
  easyMarch;

  const WarmupCardio({this.gear, this.stresses = const {}});

  /// Aparatul necesar; `null` = fără aparat.
  final EquipmentType? gear;

  /// Zonele pe care le solicită; varianta nu e propusă dacă una e marcată cu durere.
  final Set<BodyArea> stresses;

  bool isAvailableWith(Set<EquipmentType> equipment) => gear == null || equipment.contains(gear);
}

/// Alege cardio-ul din încălzire: un aparat doar dacă e în profilul de echipament activ, altfel
/// variantele fără echipament. Tipul profilului (Sală / Acasă) nu spune nimic despre aparate.
abstract final class WarmupPlanner {
  static const int cardioMinutes = 3;

  /// Variantele din „Altă variantă”; prima e cea implicită. Niciodată goală.
  static List<WarmupCardio> options({required Set<EquipmentType> equipment, Set<BodyArea> injuries = const {}}) => [
    for (final cardio in WarmupCardio.values)
      if (cardio.isAvailableWith(equipment) && !cardio.stresses.any(injuries.contains)) cardio,
  ];

  static WarmupCardio defaultFor({required Set<EquipmentType> equipment, Set<BodyArea> injuries = const {}}) =>
      options(equipment: equipment, injuries: injuries).first;
}
