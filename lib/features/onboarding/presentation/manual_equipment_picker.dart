import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/equipment.dart';
import '../domain/equipment_search.dart';
import 'equipment_detail_sheet.dart';
import 'equipment_image.dart';
import 'onboarding_l10n.dart';

/// Alegerea manuală ajutată de poză: poza deasupra, căutarea și lista celor 24 de tipuri, cu
/// miniaturi. Merge complet fără internet; poza stă doar în memorie, cât e deschisă foaia.
///
/// [lead]: de ce se alege manual (fără internet, limita zilnică…), subtitlul aranjării mari.
/// [reason]: același motiv, scurt, pentru aranjarea compactă („Fără internet. Alege-l din listă.”);
/// fără el, subtitlul compact e doar „Alege-l din listă.”. [variants]: la un rezultat
/// nesigur, variantele modelului, primele. [owned]: aparatele deja în profil (bifate).
/// [onEnableRecognition]: fără acordul pentru cloud, linkul discret „Recunoaștere automată:
/// activează”; foaia se închide fără alegere, apoi se cheamă funcția.
/// Întoarce tipul ales sau `null` dacă foaia e închisă.
Future<EquipmentType?> showManualEquipmentPicker(
  BuildContext context, {
  required Uint8List photo,
  required String lead,
  String? reason,
  List<EquipmentType> variants = const [],
  Set<EquipmentType> owned = const {},
  VoidCallback? onEnableRecognition,
}) => showAppBottomSheet<EquipmentType>(
  context: context,
  builder: (context) => ManualEquipmentPicker(
    photo: photo,
    lead: lead,
    reason: reason,
    variants: variants,
    owned: owned,
    onEnableRecognition: onEnableRecognition,
  ),
);

class ManualEquipmentPicker extends StatefulWidget {
  const ManualEquipmentPicker({
    super.key,
    required this.photo,
    required this.lead,
    this.reason,
    this.variants = const [],
    this.owned = const {},
    this.onEnableRecognition,
  });

  final Uint8List photo;
  final String lead;
  final String? reason;
  final List<EquipmentType> variants;
  final Set<EquipmentType> owned;
  final VoidCallback? onEnableRecognition;

  @override
  State<ManualEquipmentPicker> createState() => _ManualEquipmentPickerState();
}

/// Sub această înălțime disponibilă (fără barele sistemului), alegerea manuală e compactă.
const double compactBelow = 700;

class _ManualEquipmentPickerState extends State<ManualEquipmentPicker> {
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  bool _matches(AppLocalizations l10n, EquipmentType type) =>
      EquipmentSearch.matches(_query.text, [type.variantName(l10n), type.name(l10n), type.variantDetail(l10n)]);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final media = MediaQuery.of(context);
    final searching = _query.text.trim().isNotEmpty;
    // Pe un ecran mic poza se micșorează, ca lista să aibă loc.
    final photoHeight = (media.size.height * 0.18).clamp(96.0, 148.0);
    final variants = [
      for (final t in widget.variants)
        if (_matches(l10n, t)) t,
    ];
    final others = [
      for (final t in EquipmentType.values)
        if (!widget.variants.contains(t) && _matches(l10n, t)) t,
    ];

    final List<Widget> sections;
    if (variants.isEmpty && others.isEmpty) {
      sections = [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
          child: Semantics(
            liveRegion: true,
            child: Text(l10n.recognitionPickerEmpty, style: AppTypography.small.withColor(p.text3)),
          ),
        ),
      ];
    } else {
      sections = [
        if (variants.isNotEmpty) ...[
          SectionLabel(l10n.recognitionPickerVariants),
          const SizedBox(height: AppSpacing.s8),
          ListCard(children: [for (final t in variants) _row(context, l10n, t, highlighted: true)]),
          const SizedBox(height: AppSpacing.s16),
        ],
        if (others.isNotEmpty) ...[
          if (variants.isNotEmpty || !searching) ...[
            SectionLabel(l10n.recognitionPickerAll),
            const SizedBox(height: AppSpacing.s8),
          ],
          ListCard(children: [for (final t in others) _row(context, l10n, t)]),
        ],
      ];
    }

    final search = AppTextField(
      label: l10n.recognitionPickerSearch,
      labelVisible: false,
      controller: _query,
      placeholder: l10n.recognitionPickerSearchPlaceholder,
      leadingIcon: AppIcons.search,
      textInputAction: TextInputAction.search,
      maxLength: 40,
      onChanged: (_) => setState(() {}),
    );
    final list = SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: sections),
    );
    final enableLink = switch (widget.onEnableRecognition) {
      final enable? => _EnableLink(
        label: l10n.recognitionPickerEnable,
        onPressed: () {
          Navigator.of(context).pop();
          enable();
        },
      ),
      null => null,
    };

    // Pe ecranele joase (sub 700 px fără barele sistemului), poza devine miniatură lângă titlu și
    // subtitlul se scurtează la motivul scurt + „Alege-l din listă.” (poate trece pe două rânduri;
    // antetul crește), ca lista să aibă loc pentru ~5 rânduri (AlegereManuala320).
    if (media.size.height - media.padding.vertical < compactBelow) {
      return Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: ConstrainedBox(
          // Foaia urcă până la 12 px sub bara de stare, nu mai sus.
          constraints: BoxConstraints(maxHeight: media.size.height - media.padding.top - media.viewInsets.bottom - 12),
          child: AppBottomSheet(
            compact: true,
            title: l10n.equipmentConfirmTitle,
            subtitle: widget.reason == null
                ? l10n.recognitionPickerShort
                : l10n.recognitionPickerWithReason(widget.reason!),
            leading: _photo(context, l10n, size: const Size.square(56), radius: AppRadii.control),
            child: Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.s12),
                  search,
                  const SizedBox(height: AppSpacing.s10),
                  Flexible(child: list),
                  if (enableLink != null)
                    Padding(padding: const EdgeInsets.only(top: AppSpacing.s6), child: enableLink),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: AppBottomSheet(
        title: l10n.equipmentConfirmTitle,
        subtitle: widget.lead,
        // Flexibil: pe un ecran mic sau cu tastatura deschisă, lista se derulează în spațiul rămas.
        child: Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.s16),
              _photo(context, l10n, size: Size.fromHeight(photoHeight), radius: AppRadii.card),
              const SizedBox(height: AppSpacing.s12),
              search,
              const SizedBox(height: AppSpacing.s12),
              Flexible(
                child: ConstrainedBox(
                  // Cât încape sub poză și deasupra tastaturii, dar cel puțin câteva rânduri.
                  constraints: BoxConstraints(
                    maxHeight: (media.size.height - media.viewInsets.bottom - 420).clamp(180, 420),
                  ),
                  child: list,
                ),
              ),
              if (enableLink != null) Padding(padding: const EdgeInsets.only(top: AppSpacing.s4), child: enableLink),
            ],
          ),
        ),
      ),
    );
  }

  /// Poza aparatului: mare deasupra listei sau miniatură de 56 lângă titlu.
  Widget _photo(BuildContext context, AppLocalizations l10n, {required Size size, required double radius}) {
    final media = MediaQuery.of(context);
    return Semantics(
      image: true,
      label: l10n.recognitionPickerPhoto,
      child: ClipRRect(
        borderRadius: AppRadii.circular(radius),
        child: SizedBox(
          width: size.width.isFinite ? size.width : null,
          height: size.height,
          child: ColoredBox(
            color: context.palette.surfaceSubtle,
            child: Image.memory(
              widget.photo,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              cacheHeight: (size.height * media.devicePixelRatio).round(),
              errorBuilder: (context, error, stack) => const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, AppLocalizations l10n, EquipmentType type, {bool highlighted = false}) {
    final owned = widget.owned.contains(type);
    return EquipmentListRow(
      type: type,
      highlighted: highlighted,
      title: type.variantName(l10n),
      subtitle: type.variantDetail(l10n),
      trailing: owned
          ? Semantics(
              label: l10n.statusConfirmed,
              child: AppIcon(AppIcons.check, size: 18, strokeWidth: 2.4, color: context.palette.text),
            )
          : AppIcon(AppIcons.plus, size: 18, color: context.palette.text),
      onTap: () => Navigator.of(context).pop(type),
      onImageTap: () => _openImage(type),
    );
  }

  /// Imaginea mare: „Am acest aparat” îl alege, ca atingerea rândului; altfel rămâne lista.
  Future<void> _openImage(EquipmentType type) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final mine = await showEquipmentDetailSheet(context, type);
    if (mine == true && mounted) Navigator.of(context).pop(type);
  }
}

/// „Recunoaștere automată: activează”, cu iconița camerei în față (ca să se vadă că e un link):
/// 14/600, centrat, cel puțin 44 înălțime.
class _EnableLink extends StatelessWidget {
  const _EnableLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: onPressed,
      // Cu text mărit poate trece pe două rânduri: cel puțin 44, nu fix.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(AppIcons.camera, size: 16, strokeWidth: 2, color: p.text),
            const SizedBox(width: AppSpacing.s6),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppTypography.inter(size: 14, weight: 600).withColor(p.text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
