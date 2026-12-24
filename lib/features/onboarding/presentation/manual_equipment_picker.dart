import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/equipment.dart';
import '../domain/equipment_search.dart';
import 'onboarding_l10n.dart';

/// Alegerea manuală ajutată de poză: poza deasupra, căutarea și lista celor 21 de tipuri, cu
/// iconițe. Merge complet fără internet; poza stă doar în memorie, cât e deschisă foaia.
///
/// [lead]: de ce se alege manual (fără internet, limita zilnică…). [variants]: la un rezultat
/// nesigur, variantele modelului, primele. [owned]: aparatele deja în profil (bifate).
/// [onEnableRecognition]: fără acordul pentru cloud, linkul discret „Recunoaștere automată:
/// activează”; foaia se închide fără alegere, apoi se cheamă funcția.
/// Întoarce tipul ales sau `null` dacă foaia e închisă.
Future<EquipmentType?> showManualEquipmentPicker(
  BuildContext context, {
  required Uint8List photo,
  required String lead,
  List<EquipmentType> variants = const [],
  Set<EquipmentType> owned = const {},
  VoidCallback? onEnableRecognition,
}) => showAppBottomSheet<EquipmentType>(
  context: context,
  builder: (context) => ManualEquipmentPicker(
    photo: photo,
    lead: lead,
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
    this.variants = const [],
    this.owned = const {},
    this.onEnableRecognition,
  });

  final Uint8List photo;
  final String lead;
  final List<EquipmentType> variants;
  final Set<EquipmentType> owned;
  final VoidCallback? onEnableRecognition;

  @override
  State<ManualEquipmentPicker> createState() => _ManualEquipmentPickerState();
}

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
              Semantics(
                image: true,
                label: l10n.recognitionPickerPhoto,
                child: ClipRRect(
                  borderRadius: AppRadii.circular(AppRadii.card),
                  child: SizedBox(
                    height: photoHeight,
                    child: ColoredBox(
                      color: p.surfaceSubtle,
                      child: Image.memory(
                        widget.photo,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                        excludeFromSemantics: true,
                        cacheHeight: (photoHeight * media.devicePixelRatio).round(),
                        errorBuilder: (context, error, stack) => const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              AppTextField(
                label: l10n.recognitionPickerSearch,
                labelVisible: false,
                controller: _query,
                placeholder: l10n.recognitionPickerSearchPlaceholder,
                leadingIcon: AppIcons.search,
                textInputAction: TextInputAction.search,
                maxLength: 40,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.s12),
              Flexible(
                child: ConstrainedBox(
                  // Cât încape sub poză și deasupra tastaturii, dar cel puțin câteva rânduri.
                  constraints: BoxConstraints(
                    maxHeight: (media.size.height - media.viewInsets.bottom - 420).clamp(180, 420),
                  ),
                  child: SingleChildScrollView(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: sections),
                  ),
                ),
              ),
              if (widget.onEnableRecognition case final enable?)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s4),
                  child: GhostLink(
                    label: l10n.recognitionPickerEnable,
                    compact: true,
                    onPressed: () {
                      Navigator.of(context).pop();
                      enable();
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, AppLocalizations l10n, EquipmentType type, {bool highlighted = false}) {
    final owned = widget.owned.contains(type);
    return ListRow(
      height: 60,
      tone: highlighted ? ListRowTone.highlight : ListRowTone.normal,
      leading: ListRowIcon(type.icon, highlighted: highlighted),
      title: type.variantName(l10n),
      subtitle: type.variantDetail(l10n),
      trailing: owned
          ? Semantics(
              label: l10n.statusConfirmed,
              child: AppIcon(AppIcons.check, size: 18, strokeWidth: 2.4, color: context.palette.text),
            )
          : AppIcon(AppIcons.plus, size: 18, color: context.palette.text),
      onTap: () => Navigator.of(context).pop(type),
    );
  }
}
