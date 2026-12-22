import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'icons/app_icon.dart';
import 'pressable.dart';
import 'tags.dart';

/// Card de opțiune (radio). Selectat: contur 2 px `ink` + bulină `volt`.
///
/// - [ChoiceCard.numbered] — obiectivele din Chestionar: 58 înălțime, rază 14, număr în stânga,
///   bulină cu bifă în dreapta; neselectat are fundal alb 55%.
/// - [ChoiceCard.radio] — variantele de înlocuire: rază 16, bulină inel în stânga, badge opțional.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard.numbered({
    super.key,
    required String this.index,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  }) : badge = null,
       detail = null,
       _numbered = true;

  const ChoiceCard.radio({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.badge,
    this.detail,
  }) : index = null,
       _numbered = false;

  final String? index;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback? onTap;

  /// Ex. „CEA MAI APROPIATĂ” (doar [ChoiceCard.radio]).
  final String? badge;

  /// Rând suplimentar sub subtitlu (ex. mușchii lucrați).
  final Widget? detail;

  final bool _numbered;

  @override
  Widget build(BuildContext context) {
    // Apăsat: fundal `pressedFill`.
    return Pressable.builder(
      onTap: onTap,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      builder: (context, pressed) =>
          _numbered ? _buildNumbered(context, pressed) : _buildRadio(context, pressed),
    );
  }

  Widget _buildNumbered(BuildContext context, bool pressed) {
    final p = context.palette;
    // 58 în design; cu textul mărit din setările telefonului, cardul crește.
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s4),
      decoration: BoxDecoration(
        color: pressed ? p.pressedFill : (selected ? p.surface : p.choiceIdle),
        borderRadius: AppRadii.circular(AppRadii.button),
        border: Border.all(color: selected ? p.text : p.lineStrong, width: selected ? 2 : 1),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 18,
            child: Text(index!, style: AppTypography.index.withColor(p.text3)),
          ),
          const SizedBox(width: AppSpacing.s14),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.title.withColor(p.text)),
                const SizedBox(height: AppSpacing.s2),
                Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.inter(size: 13).withColor(p.text3)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s14),
          _CheckDot(selected: selected),
        ],
      ),
    );
  }

  Widget _buildRadio(BuildContext context, bool pressed) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s14),
      decoration: BoxDecoration(
        color: pressed ? p.pressedFill : p.surface,
        borderRadius: AppRadii.circular(AppRadii.card),
        border: Border.all(color: selected ? p.text : p.line, width: selected ? 2 : 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: RadioDot(selected: selected),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(title, style: AppTypography.title.withColor(p.text)),
                    if (badge != null) AppTag(label: badge!, size: AppTagSize.sm),
                  ],
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(subtitle, style: AppTypography.inter(size: 13).withColor(p.text2)),
                if (detail != null) ...[const SizedBox(height: AppSpacing.s4), detail!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bulina din dreapta (Chestionar): 24, `volt` cu bifă `ink` când e selectată.
class _CheckDot extends StatelessWidget {
  const _CheckDot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.volt : AppColors.transparent,
        border: selected ? null : Border.all(color: context.palette.radioRing, width: 1.5),
      ),
      child: selected
          ? const AppIcon(AppIcons.check, size: 12, color: AppColors.ink, strokeWidth: 3.5)
          : null,
    );
  }
}

/// Bulina inel (Înlocuire, MutaZi, SetariCalendar): 22; selectată = contur 7 px `ink` peste `volt`.
class RadioDot extends StatelessWidget {
  const RadioDot({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.volt : AppColors.transparent,
        border: selected
            ? Border.all(color: p.text, width: 7)
            : Border.all(color: p.radioRing, width: 1.5),
      ),
    );
  }
}

/// Rândul de mușchi din variantele de înlocuire: pătrat 8×8 `muscle` + text 13.
class MuscleLine extends StatelessWidget {
  const MuscleLine({super.key, required this.label, this.color = AppColors.muscle});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, borderRadius: AppRadii.circular(2)),
        ),
        const SizedBox(width: AppSpacing.s6),
        Flexible(
          child: Text(label, style: AppTypography.inter(size: 13).withColor(context.palette.text)),
        ),
      ],
    );
  }
}
