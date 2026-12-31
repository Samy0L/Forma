import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/equipment.dart';
import 'equipment_detail_sheet.dart';
import 'equipment_image.dart';
import 'onboarding_controller.dart';
import 'onboarding_l10n.dart';

/// Echipament recunoscut (Echipament.dc.html): lista profilului activ, corectarea și
/// confirmarea aparatelor nesigure, adăugarea manuală.
class EquipmentScreen extends ConsumerWidget {
  const EquipmentScreen({super.key});

  /// Confirmă pe rând aparatele nesigure; continuă doar dacă toate au fost lămurite.
  Future<void> _continue(BuildContext context, WidgetRef ref) async {
    while (true) {
      final unsure = ref.read(onboardingProvider).items.where((i) => !i.isConfirmed).firstOrNull;
      if (unsure == null) break;
      final resolved = await showEquipmentSheet(context, unsure);
      if (resolved != true || !context.mounted) return;
    }
    if (!context.mounted) return;
    final next = ref.read(keyLiftsProvider).isEmpty ? AppRoutes.days : AppRoutes.strength;
    context.push(next);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(onboardingProvider);
    final items = state.items;
    return ScreenLayout(
      footer: PrimaryButton(
        label: l10n.equipmentContinue(items.length),
        onPressed: () => _continue(context, ref),
      ),
      children: [
        ScreenHeader(title: l10n.equipmentTitle, backLabel: l10n.equipmentBackToCamera),
        const SizedBox(height: AppSpacing.s18),
        SegmentedControl<EquipmentProfileKind>(
          semanticLabel: l10n.equipmentProfileLabel,
          value: state.activeProfile,
          onChanged: ref.read(onboardingProvider.notifier).setActiveProfile,
          options: [
            for (final profile in EquipmentProfileKind.values)
              SegmentedOption(value: profile, label: profile.label(l10n)),
          ],
        ),
        const SizedBox(height: AppSpacing.s22),
        ScreenTitle(
          title: l10n.equipmentFound(items.length),
          lead: items.isEmpty ? l10n.equipmentEmptyLead : l10n.equipmentLead,
        ),
        if (items.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s14),
          ListCard(
            children: [
              for (final item in items) _EquipmentRow(item: item),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.s10),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: l10n.equipmentAddPhoto,
                icon: AppIcons.camera,
                variant: SecondaryButtonVariant.subtle,
                onPressed: () => context.pop(),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: SecondaryButton(
                label: l10n.equipmentAddManual,
                icon: AppIcons.plus,
                variant: SecondaryButtonVariant.subtle,
                onPressed: () => showAppBottomSheet<void>(
                  context: context,
                  builder: (context) => const _AddEquipmentSheet(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _EquipmentRow extends ConsumerWidget {
  const _EquipmentRow({required this.item});

  final EquipmentItem item;

  /// Imaginea mare. „Am acest aparat” confirmă un aparat nesigur (la unul confirmat nu schimbă
  /// nimic). „Nu e acesta” nu șterge nimic singur: deschide „Ce aparat e?”, cu variantele și
  /// „Nu am acest aparat”.
  Future<void> _openImage(BuildContext context, WidgetRef ref) async {
    final mine = await showEquipmentDetailSheet(context, item.type);
    if (mine == null || !context.mounted) return;
    if (!mine) {
      await showEquipmentSheet(context, item);
    } else if (!item.isConfirmed) {
      ref.read(onboardingProvider.notifier).confirmEquipment(item, item.type);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    void open() => showEquipmentSheet(context, item);
    if (!item.isConfirmed) {
      return EquipmentListRow(
        type: item.type,
        highlighted: true,
        title: item.type.name(l10n),
        subtitle: unsureDetail(l10n, item.alternatives),
        // La 320 px cere 3 rânduri, cu text mărit și mai multe; rândul crește, nu se taie varianta.
        subtitleMaxLines: 5,
        trailing: CompactButton(label: l10n.actionConfirm, onPressed: open),
        onTap: open,
        onImageTap: () => _openImage(context, ref),
      );
    }
    return EquipmentListRow(
      type: item.type,
      title: item.type.name(l10n),
      subtitle: item.type.detail(l10n),
      trailing: Semantics(
        label: l10n.statusConfirmed,
        child: AppIcon(AppIcons.check, size: 20, strokeWidth: 2.4, color: context.palette.text),
      ),
      onTap: open,
      onImageTap: () => _openImage(context, ref),
    );
  }
}

/// Foaia „Ce aparat e?”: alege varianta corectă sau scoate aparatul.
/// Întoarce `true` dacă aparatul a fost confirmat sau scos.
Future<bool?> showEquipmentSheet(BuildContext context, EquipmentItem item) {
  return showAppBottomSheet<bool>(context: context, builder: (context) => _EquipmentSheet(item: item));
}

class _EquipmentSheet extends ConsumerWidget {
  const _EquipmentSheet({required this.item});

  final EquipmentItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(onboardingProvider.notifier);
    final options = item.isConfirmed ? item.type.similar : item.alternatives;
    return AppBottomSheet(
      title: l10n.equipmentConfirmTitle,
      subtitle: l10n.equipmentConfirmSubtitle,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              label: l10n.equipmentConfirmTitle,
              container: true,
              explicitChildNodes: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final type in options) ...[
                    if (type != options.first) const SizedBox(height: AppSpacing.s8),
                    ChoiceCard.radio(
                      title: type.variantName(l10n),
                      subtitle: type.variantDetail(l10n),
                      selected: item.isConfirmed && item.type == type,
                      onTap: () {
                        notifier.confirmEquipment(item, type);
                        Navigator.of(context).pop(true);
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s12),
            ListCard(
              children: [
                ListRow(
                  leading: const ListRowIcon(AppIcons.close),
                  title: l10n.equipmentRemove,
                  subtitle: l10n.equipmentRemoveDetail,
                  onTap: () {
                    notifier.removeEquipment(item);
                    Navigator.of(context).pop(true);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// „Adaugă manual”: aparatele care nu sunt încă în profil.
class _AddEquipmentSheet extends ConsumerWidget {
  const _AddEquipmentSheet();

  void _add(BuildContext context, WidgetRef ref, EquipmentType type) {
    ref.read(onboardingProvider.notifier).addEquipment(type);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(onboardingProvider).items;
    final covered = {for (final i in items) ...[i.type, ...i.alternatives]};
    final available = [
      for (final t in EquipmentType.values)
        if (!covered.contains(t)) t,
    ];
    final maxHeight = MediaQuery.sizeOf(context).height * 0.55;
    return AppBottomSheet(
      title: l10n.equipmentAddManual,
      subtitle: available.isEmpty ? l10n.equipmentAllAdded : l10n.equipmentAddSubtitle,
      child: available.isEmpty
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s16),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: SingleChildScrollView(
                  child: ListCard(
                    children: [
                      for (final type in available)
                        EquipmentListRow(
                          type: type,
                          title: type.variantName(l10n),
                          subtitle: type.variantDetail(l10n),
                          trailing: AppIcon(AppIcons.plus, size: 18, color: context.palette.text),
                          onTap: () => _add(context, ref, type),
                          onImageTap: () async {
                            final mine = await showEquipmentDetailSheet(context, type);
                            if (mine == true && context.mounted) _add(context, ref, type);
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
