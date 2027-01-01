import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/equipment.dart';
import 'onboarding_l10n.dart';

/// Imaginile realiste ale aparatelor (`assets/equipment/`, copiate din
/// `design/iconita/aparate-imagini/`). Sunt în aplicație: alegerea manuală merge fără internet.
extension EquipmentTypeImage on EquipmentType {
  /// Fișierul imaginii sau `null` cât timp lipsește: atunci se afișează iconița cu linii.
  String? get imageAsset => switch (this) {
    EquipmentType.chestPressMachine => 'assets/equipment/presa_piept.webp',
    EquipmentType.shoulderPressMachine => 'assets/equipment/presa_umeri.webp',
    EquipmentType.latPulldownMachine => 'assets/equipment/aparat_tras_piept.webp',
    EquipmentType.seatedRowMachine => 'assets/equipment/aparat_ramat.webp',
    EquipmentType.cableStation => 'assets/equipment/scripete_cablu.webp',
    EquipmentType.legPressMachine => 'assets/equipment/presa_picioare.webp',
    EquipmentType.legExtensionMachine => 'assets/equipment/aparat_extensii_picioare.webp',
    EquipmentType.legCurlMachine => 'assets/equipment/aparat_flexii_picioare.webp',
    EquipmentType.adjustableBench => 'assets/equipment/banca_reglabila.webp',
    EquipmentType.flatBench => 'assets/equipment/banca_plata.webp',
    EquipmentType.dumbbells => 'assets/equipment/gantere.webp',
    EquipmentType.adjustableDumbbells => 'assets/equipment/gantere_reglabile.webp',
    EquipmentType.barbell => 'assets/equipment/bara_dreapta.webp',
    EquipmentType.ezBar => 'assets/equipment/bara_ez.webp',
    EquipmentType.powerRack => 'assets/equipment/rack_tractiuni.webp',
    EquipmentType.wallCable => 'assets/equipment/scripete_perete.webp',
    EquipmentType.romanChair => 'assets/equipment/banca_romana_45.webp',
    EquipmentType.benchLegAttachment => 'assets/equipment/atasament_picioare.webp',
    EquipmentType.abWheel => 'assets/equipment/roata_abdomen.webp',
    EquipmentType.resistanceBands => 'assets/equipment/benzi_elastice.webp',
    EquipmentType.exerciseBike => 'assets/equipment/bicicleta.webp',
    EquipmentType.treadmill => 'assets/equipment/banda_alergat.webp',
    EquipmentType.benchPressStation => 'assets/equipment/banca_impins.webp',
    EquipmentType.sitUpBench => 'assets/equipment/banca_abdomene.webp',
  };
}

/// Miniatura din liste: imaginea de 56 × 56, rază 10. Fără imagine (sau dacă nu se poate citi),
/// iconița cu linii pe pătratul ei de 40, centrată în același loc, ca numele să rămână aliniate.
/// Imaginea e decorativă: numele aparatului e chiar lângă ea. Cu [onTap], toată miniatura e un buton
/// (deschide foaia cu imaginea mare), separat de rând.
class EquipmentImageThumb extends StatelessWidget {
  const EquipmentImageThumb(this.type, {super.key, this.highlighted = false, this.onTap});

  static const double size = 56;

  final EquipmentType type;

  /// Rândul evidențiat („nesigur”): iconița de rezervă are fundal volt.
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fallback = Center(child: ListRowIcon(type.icon, highlighted: highlighted));
    final asset = type.imageAsset;
    final thumb = SizedBox.square(
      dimension: size,
      child: asset == null
          ? fallback
          : ClipRRect(
              borderRadius: AppRadii.circular(AppRadii.innerLarge),
              child: Image.asset(
                asset,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                excludeFromSemantics: true,
                cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
                errorBuilder: (context, error, stack) => fallback,
              ),
            ),
    );
    if (onTap == null) return thumb;
    final l10n = AppLocalizations.of(context);
    return Pressable(
      onTap: onTap,
      semanticLabel: l10n.equipmentImageOpen(type.variantName(l10n)),
      excludeChildSemantics: true,
      child: thumb,
    );
  }
}

/// Un aparat într-o listă (alegerea manuală, Echipament, „Adaugă manual”): 68 înălțime, cu
/// miniatura la 6 de margine și 10 până la nume (AlegereManuala320). Atingerea miniaturii cheamă
/// [onImageTap], restul rândului [onTap].
class EquipmentListRow extends StatelessWidget {
  const EquipmentListRow({
    super.key,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
    required this.onImageTap,
    this.subtitleMaxLines = 1,
    this.highlighted = false,
  });

  final EquipmentType type;
  final String title;
  final String subtitle;
  final int subtitleMaxLines;
  final Widget trailing;
  final VoidCallback onTap;
  final VoidCallback onImageTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => ListRow(
    height: 68,
    leadingInset: AppSpacing.s6,
    leadingGap: AppSpacing.s10,
    tone: highlighted ? ListRowTone.highlight : ListRowTone.normal,
    leading: EquipmentImageThumb(type, highlighted: highlighted, onTap: onImageTap),
    title: title,
    subtitle: subtitle,
    subtitleMaxLines: subtitleMaxLines,
    trailing: trailing,
    onTap: onTap,
  );
}
