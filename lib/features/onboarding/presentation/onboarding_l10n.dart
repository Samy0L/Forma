import '../../../core/widgets/icons/app_icons.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/equipment.dart';
import '../domain/equipment_recognizer.dart';
import '../domain/onboarding_answers.dart';

/// Textele pentru enum-urile din onboarding.
extension GoalL10n on Goal {
  String title(AppLocalizations l) => switch (this) {
    Goal.loseFat => l.goalLoseTitle,
    Goal.strength => l.goalStrengthTitle,
    Goal.tone => l.goalToneTitle,
    Goal.health => l.goalHealthTitle,
  };

  String subtitle(AppLocalizations l) => switch (this) {
    Goal.loseFat => l.goalLoseSubtitle,
    Goal.strength => l.goalStrengthSubtitle,
    Goal.tone => l.goalToneSubtitle,
    Goal.health => l.goalHealthSubtitle,
  };

  /// Eticheta volt din cardul planului („FORȚĂ”).
  String badge(AppLocalizations l) => switch (this) {
    Goal.loseFat => l.planGoalLose,
    Goal.strength => l.planGoalStrength,
    Goal.tone => l.planGoalTone,
    Goal.health => l.planGoalHealth,
  };
}

extension ExperienceLevelL10n on ExperienceLevel {
  String label(AppLocalizations l) => switch (this) {
    ExperienceLevel.none => l.levelNone,
    ExperienceLevel.some => l.levelSome,
    ExperienceLevel.regular => l.levelRegular,
  };

  /// Nivelul din cardul planului.
  String planLabel(AppLocalizations l) => isBeginner ? l.levelBeginner : l.levelIntermediate;
}

extension SexL10n on Sex {
  String label(AppLocalizations l) => switch (this) {
    Sex.female => l.sexFemale,
    Sex.male => l.sexMale,
    Sex.unspecified => l.sexUnspecified,
  };
}

extension TrainingFocusL10n on TrainingFocus {
  String label(AppLocalizations l) => switch (this) {
    TrainingFocus.balanced => l.focusBalanced,
    TrainingFocus.lowerBody => l.focusLowerBody,
    TrainingFocus.upperBody => l.focusUpperBody,
  };
}

extension BodyAreaL10n on BodyArea {
  String label(AppLocalizations l) => switch (this) {
    BodyArea.shoulder => l.bodyAreaShoulder,
    BodyArea.elbow => l.bodyAreaElbow,
    BodyArea.wrist => l.bodyAreaWrist,
    BodyArea.lowerBack => l.bodyAreaLowerBack,
    BodyArea.hip => l.bodyAreaHip,
    BodyArea.knee => l.bodyAreaKnee,
    BodyArea.ankle => l.bodyAreaAnkle,
  };
}

/// „umăr, genunchi și spate jos”: zonele în ordinea enum-ului, cu litere mici.
String bodyAreaList(AppLocalizations l, Set<BodyArea> areas) =>
    joinList(l, [for (final a in BodyArea.values) if (areas.contains(a)) a.label(l).toLowerCase()]);

/// „a, b și c”.
String joinList(AppLocalizations l, List<String> items) {
  if (items.isEmpty) return '';
  if (items.length == 1) return items.first;
  return l.listTwo(items.sublist(0, items.length - 1).join(', '), items.last);
}

extension PhotoAngleL10n on PhotoAngle {
  String label(AppLocalizations l) => switch (this) {
    PhotoAngle.front => l.photoAngleFront,
    PhotoAngle.side => l.photoAngleSide,
    PhotoAngle.back => l.photoAngleBack,
  };

  String hint(AppLocalizations l) => switch (this) {
    PhotoAngle.front => l.captureHintFront,
    PhotoAngle.side => l.captureHintSide,
    PhotoAngle.back => l.captureHintBack,
  };
}

extension EquipmentProfileKindL10n on EquipmentProfileKind {
  String label(AppLocalizations l) => switch (this) {
    EquipmentProfileKind.gym => l.equipmentProfileGym,
    EquipmentProfileKind.home => l.equipmentProfileHome,
  };
}

extension EquipmentTypeL10n on EquipmentType {
  String name(AppLocalizations l) => switch (this) {
    EquipmentType.chestPressMachine => l.equipmentChestPress,
    EquipmentType.shoulderPressMachine => l.equipmentShoulderPress,
    EquipmentType.latPulldownMachine => l.equipmentLatPulldown,
    EquipmentType.seatedRowMachine => l.equipmentSeatedRow,
    EquipmentType.cableStation => l.equipmentCable,
    EquipmentType.legPressMachine => l.equipmentLegPress,
    EquipmentType.legExtensionMachine => l.equipmentLegExtension,
    EquipmentType.legCurlMachine => l.equipmentLegCurl,
    EquipmentType.adjustableBench => l.equipmentBench,
    EquipmentType.flatBench => l.equipmentFlatBench,
    EquipmentType.dumbbells => l.equipmentDumbbells,
    EquipmentType.adjustableDumbbells => l.equipmentAdjustableDumbbells,
    EquipmentType.barbell || EquipmentType.ezBar => l.equipmentBarbell,
    EquipmentType.powerRack => l.equipmentPowerRack,
    EquipmentType.wallCable => l.equipmentWallCable,
    EquipmentType.romanChair => l.equipmentRomanChair,
    EquipmentType.benchLegAttachment => l.equipmentLegAttachment,
    EquipmentType.abWheel => l.equipmentAbWheel,
    EquipmentType.resistanceBands => l.equipmentBands,
    EquipmentType.exerciseBike => l.equipmentBike,
    EquipmentType.treadmill => l.equipmentTreadmill,
    EquipmentType.benchPressStation => l.equipmentBenchPressStation,
    EquipmentType.sitUpBench => l.equipmentSitUpBench,
  };

  String detail(AppLocalizations l) => switch (this) {
    EquipmentType.chestPressMachine => l.equipmentChestPressDetail,
    EquipmentType.shoulderPressMachine => l.equipmentShoulderPressDetail,
    EquipmentType.latPulldownMachine => l.equipmentLatPulldownDetail,
    EquipmentType.seatedRowMachine => l.equipmentSeatedRowDetail,
    EquipmentType.cableStation => l.equipmentCableDetail,
    EquipmentType.legPressMachine => l.equipmentLegPressDetail,
    EquipmentType.legExtensionMachine => l.equipmentLegExtensionDetail,
    EquipmentType.legCurlMachine => l.equipmentLegCurlDetail,
    EquipmentType.adjustableBench => l.equipmentBenchDetail,
    EquipmentType.flatBench => l.equipmentFlatBenchDetail,
    EquipmentType.dumbbells => l.equipmentDumbbellsDetail,
    EquipmentType.adjustableDumbbells => l.equipmentAdjustableDumbbellsDetail,
    EquipmentType.barbell => l.equipmentStraightBar,
    EquipmentType.ezBar => l.equipmentEzBar,
    EquipmentType.powerRack => l.equipmentPowerRackDetail,
    EquipmentType.wallCable => l.equipmentWallCableDetail,
    EquipmentType.romanChair => l.equipmentRomanChairDetail,
    EquipmentType.benchLegAttachment => l.equipmentLegAttachmentDetail,
    EquipmentType.abWheel => l.equipmentAbWheelDetail,
    EquipmentType.resistanceBands => l.equipmentBandsDetail,
    EquipmentType.exerciseBike => l.equipmentBikeDetail,
    EquipmentType.treadmill => l.equipmentTreadmillDetail,
    EquipmentType.benchPressStation => l.equipmentBenchPressStationDetail,
    EquipmentType.sitUpBench => l.equipmentSitUpBenchDetail,
  };

  /// Numele variantei, când utilizatorul alege între ele („Bară dreaptă” / „Bară EZ”).
  String variantName(AppLocalizations l) => switch (this) {
    EquipmentType.barbell => l.equipmentStraightBar,
    EquipmentType.ezBar => l.equipmentEzBar,
    _ => name(l),
  };

  /// Detaliul din listele de alegere: la bare, „Bară cu discuri” (titlul e deja varianta).
  String variantDetail(AppLocalizations l) => switch (this) {
    EquipmentType.barbell || EquipmentType.ezBar => l.equipmentBarbell,
    _ => detail(l),
  };

  /// „Cum îl recunoști” (AparatDetaliu), ro/en, de verificat de un antrenor (LANSARE.md).
  String recognize(AppLocalizations l) => switch (this) {
    EquipmentType.chestPressMachine => l.equipmentRecognizeChestPress,
    EquipmentType.shoulderPressMachine => l.equipmentRecognizeShoulderPress,
    EquipmentType.latPulldownMachine => l.equipmentRecognizeLatPulldown,
    EquipmentType.seatedRowMachine => l.equipmentRecognizeSeatedRow,
    EquipmentType.cableStation => l.equipmentRecognizeCable,
    EquipmentType.legPressMachine => l.equipmentRecognizeLegPress,
    EquipmentType.legExtensionMachine => l.equipmentRecognizeLegExtension,
    EquipmentType.legCurlMachine => l.equipmentRecognizeLegCurl,
    EquipmentType.adjustableBench => l.equipmentRecognizeBench,
    EquipmentType.flatBench => l.equipmentRecognizeFlatBench,
    EquipmentType.dumbbells => l.equipmentRecognizeDumbbells,
    EquipmentType.adjustableDumbbells => l.equipmentRecognizeAdjustableDumbbells,
    EquipmentType.barbell => l.equipmentRecognizeStraightBar,
    EquipmentType.ezBar => l.equipmentRecognizeEzBar,
    EquipmentType.powerRack => l.equipmentRecognizePowerRack,
    EquipmentType.wallCable => l.equipmentRecognizeWallCable,
    EquipmentType.romanChair => l.equipmentRecognizeRomanChair,
    EquipmentType.benchLegAttachment => l.equipmentRecognizeLegAttachment,
    EquipmentType.abWheel => l.equipmentRecognizeAbWheel,
    EquipmentType.resistanceBands => l.equipmentRecognizeBands,
    EquipmentType.exerciseBike => l.equipmentRecognizeBike,
    EquipmentType.treadmill => l.equipmentRecognizeTreadmill,
    EquipmentType.benchPressStation => l.equipmentRecognizeBenchPressStation,
    EquipmentType.sitUpBench => l.equipmentRecognizeSitUpBench,
  };

  /// Ce se vede în imagine, pentru cititorul de ecran; `null` cât timp aparatul nu are imagine.
  String? imageDescription(AppLocalizations l) => switch (this) {
    EquipmentType.chestPressMachine => l.equipmentImageChestPress,
    EquipmentType.shoulderPressMachine => l.equipmentImageShoulderPress,
    EquipmentType.latPulldownMachine => l.equipmentImageLatPulldown,
    EquipmentType.seatedRowMachine => l.equipmentImageSeatedRow,
    EquipmentType.cableStation => l.equipmentImageCable,
    EquipmentType.legPressMachine => l.equipmentImageLegPress,
    EquipmentType.legExtensionMachine => l.equipmentImageLegExtension,
    EquipmentType.legCurlMachine => l.equipmentImageLegCurl,
    EquipmentType.adjustableBench => l.equipmentImageBench,
    EquipmentType.flatBench => l.equipmentImageFlatBench,
    EquipmentType.dumbbells => l.equipmentImageDumbbells,
    EquipmentType.adjustableDumbbells => l.equipmentImageAdjustableDumbbells,
    EquipmentType.barbell => l.equipmentImageStraightBar,
    EquipmentType.ezBar => l.equipmentImageEzBar,
    EquipmentType.powerRack => l.equipmentImagePowerRack,
    EquipmentType.wallCable => l.equipmentImageWallCable,
    EquipmentType.romanChair => l.equipmentImageRomanChair,
    EquipmentType.benchLegAttachment => l.equipmentImageLegAttachment,
    EquipmentType.abWheel => l.equipmentImageAbWheel,
    EquipmentType.resistanceBands => l.equipmentImageBands,
    EquipmentType.exerciseBike => l.equipmentImageBike,
    EquipmentType.treadmill => l.equipmentImageTreadmill,
    EquipmentType.benchPressStation => l.equipmentImageBenchPressStation,
    EquipmentType.sitUpBench => l.equipmentImageSitUpBench,
  };

  /// „La sală · aparat cu greutăți pe ghidaj”: unde se găsește de obicei și detaliul din listă.
  String placeDetail(AppLocalizations l) {
    final place = switch (this) {
      EquipmentType.chestPressMachine ||
      EquipmentType.shoulderPressMachine ||
      EquipmentType.latPulldownMachine ||
      EquipmentType.seatedRowMachine ||
      EquipmentType.cableStation ||
      EquipmentType.legPressMachine ||
      EquipmentType.legExtensionMachine ||
      EquipmentType.legCurlMachine => l.equipmentPlaceGym,
      EquipmentType.wallCable ||
      EquipmentType.benchLegAttachment => l.equipmentPlaceHome,
      _ => l.equipmentPlaceBoth,
    };
    final detail = variantDetail(l);
    return l.equipmentPlaceDetail(place, detail.substring(0, 1).toLowerCase() + detail.substring(1));
  }

  /// Aparatele cu care poate fi confundat (aceeași familie), inclusiv el însuși. Familiile erau
  /// tipurile care împărțeau o iconiță până la iconițele pe tip (Etapa 13); echipamentul de la
  /// pasul 14E e fiecare familia lui: un rack nu se confundă cu o bară. Banca cu suport pentru
  /// împins e o bancă plată cu suporturi, deci stă la bănci.
  List<EquipmentType> get similar => _families.firstWhere((f) => f.contains(this), orElse: () => [this]);

  static const List<List<EquipmentType>> _families = [
    [EquipmentType.chestPressMachine, EquipmentType.shoulderPressMachine],
    [EquipmentType.latPulldownMachine, EquipmentType.seatedRowMachine, EquipmentType.cableStation],
    [EquipmentType.legPressMachine, EquipmentType.legExtensionMachine, EquipmentType.legCurlMachine],
    [EquipmentType.adjustableBench, EquipmentType.flatBench, EquipmentType.benchPressStation],
    [EquipmentType.dumbbells, EquipmentType.adjustableDumbbells],
    [EquipmentType.barbell, EquipmentType.ezBar],
  ];

  /// Eticheta peste cameră („Presă piept la aparat · sigur 94%”).
  String scanLabel(AppLocalizations l) =>
      this == EquipmentType.chestPressMachine ? l.equipmentChestPressLong : name(l);

  /// Iconița lui, din `design/iconita/aparate/` (corespondența în README.md de acolo).
  AppIconData get icon => switch (this) {
    EquipmentType.chestPressMachine => AppIcons.chestPress,
    EquipmentType.shoulderPressMachine => AppIcons.shoulderPress,
    EquipmentType.latPulldownMachine => AppIcons.latPulldown,
    EquipmentType.seatedRowMachine => AppIcons.seatedRow,
    EquipmentType.cableStation => AppIcons.cableStation,
    EquipmentType.legPressMachine => AppIcons.legPress,
    EquipmentType.legExtensionMachine => AppIcons.legExtension,
    EquipmentType.legCurlMachine => AppIcons.legCurl,
    EquipmentType.adjustableBench => AppIcons.adjustableBench,
    EquipmentType.flatBench => AppIcons.flatBench,
    EquipmentType.dumbbells => AppIcons.dumbbells,
    EquipmentType.adjustableDumbbells => AppIcons.adjustableDumbbells,
    EquipmentType.barbell => AppIcons.straightBar,
    EquipmentType.ezBar => AppIcons.ezBar,
    EquipmentType.powerRack => AppIcons.powerRack,
    EquipmentType.wallCable => AppIcons.wallCable,
    EquipmentType.romanChair => AppIcons.romanChair,
    EquipmentType.benchLegAttachment => AppIcons.benchLegAttachment,
    EquipmentType.abWheel => AppIcons.abWheel,
    EquipmentType.resistanceBands => AppIcons.resistanceBands,
    EquipmentType.exerciseBike => AppIcons.bike,
    EquipmentType.treadmill => AppIcons.treadmill,
    EquipmentType.benchPressStation => AppIcons.benchPressStation,
    EquipmentType.sitUpBench => AppIcons.sitUpBench,
  };

}

/// Detaliul unui aparat nesigur („Nu sunt sigur: bară dreaptă sau EZ?”).
String unsureDetail(AppLocalizations l, List<EquipmentType> alternatives) {
  final set = alternatives.toSet();
  if (set.length == 2 && set.containsAll({EquipmentType.barbell, EquipmentType.ezBar})) {
    return l.equipmentBarbellUnsure;
  }
  return l.equipmentUnsure(
    alternatives[0].variantName(l).toLowerCase(),
    alternatives[1].variantName(l).toLowerCase(),
  );
}

/// De ce aparatul se alege din listă (Scanare și alegerea manuală).
/// Motivul scurt, pentru subtitlul alegerii manuale compacte („Fără internet. Alege-l din listă.”).
String manualReasonShort(AppLocalizations l, ManualReason reason) => switch (reason) {
  ManualReason.noAccount => l.recognitionReasonNoAccount,
  ManualReason.noConsent => l.recognitionReasonNoConsent,
  ManualReason.offline => l.recognitionReasonOffline,
  ManualReason.dailyLimit => l.recognitionReasonDailyLimit,
  ManualReason.failed => l.recognitionReasonFailed,
};

String manualReasonText(AppLocalizations l, ManualReason reason) => switch (reason) {
  ManualReason.noAccount => l.recognitionManualNoAccount,
  ManualReason.noConsent => l.recognitionManualNoConsent,
  ManualReason.offline => l.recognitionManualOffline,
  ManualReason.dailyLimit => l.recognitionManualDailyLimit,
  ManualReason.failed => l.recognitionManualFailed,
};
