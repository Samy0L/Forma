import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'icon_button.dart';
import 'icons/app_icon.dart';
import 'pressable.dart';

/// Variantele unei note cu iconiță.
enum InlineNoteStyle {
  /// 13/18 `ink2`, iconiță 16 (Forță: „Pornim la ~75% din maximul estimat…”).
  caption,

  /// 14/20 `ink`, iconiță 18 (Zile: sfatul de sub program; Plan: nota despre accidentări).
  body,

  /// 14 `ink2`, iconiță 18 cu contur 1.8, centrată vertical, 12 px sus și jos
  /// (Zile: „Plan pe 8 săptămâni, cu progresie automată”).
  meta,
}

/// Iconiță + text, la 10 px.
class InlineNote extends StatelessWidget {
  const InlineNote({super.key, required this.icon, required this.text, this.style = InlineNoteStyle.caption});

  final AppIconData icon;
  final String text;
  final InlineNoteStyle style;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (TextStyle textStyle, Color color, double iconSize, double? stroke) = switch (style) {
      InlineNoteStyle.caption => (AppTypography.caption, p.text2, 16.0, null),
      InlineNoteStyle.body => (AppTypography.small, p.text, 18.0, null),
      InlineNoteStyle.meta => (AppTypography.inter(size: 14), p.text2, 18.0, 1.8),
    };
    final centered = style == InlineNoteStyle.meta;
    final row = Row(
      crossAxisAlignment: centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: centered ? 0 : 1),
          child: AppIcon(icon, size: iconSize, color: color, strokeWidth: stroke),
        ),
        const SizedBox(width: AppSpacing.s10),
        Expanded(child: Text(text, style: textStyle.withColor(color))),
      ],
    );
    return centered
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
            child: row,
          )
        : row;
  }
}

/// Rezultatul de sub un card (Forță): pătrățel 8×8 + text 13/18 cu început îngroșat.
///
/// [positive]: marcaj `volt` („Pornești cu 3 × 10 la 20 kg”); altfel gri („Set de test”).
class ResultLine extends StatelessWidget {
  const ResultLine({super.key, required this.strong, required this.rest, this.positive = true});

  final String strong;
  final String rest;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: positive ? AppColors.volt : AppColors.radioRing,
            borderRadius: AppRadii.circular(2),
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: strong, style: AppTypography.caption.withWeight(700)),
                TextSpan(text: ' $rest'),
              ],
            ),
            style: AppTypography.caption.withColor(p.text),
          ),
        ),
      ],
    );
  }
}

/// Card `volt` cu iconiță și text cu început îngroșat (Plan: „Cum progresezi.”).
///
/// Opțional (anunțul din Comunitate): textul tăiat la [maxLines], [onTap] pe tot textul și „×”
/// ([onClose], cu [closeLabel] pentru cititorul de ecran) în colțul din dreapta sus.
class Callout extends StatelessWidget {
  const Callout({
    super.key,
    required this.icon,
    required this.strong,
    required this.text,
    this.maxLines,
    this.onTap,
    this.onClose,
    this.closeLabel,
  }) : assert((onClose == null) == (closeLabel == null), 'butonul „×” are nevoie de etichetă');

  final AppIconData icon;
  final String strong;
  final String text;
  final int? maxLines;
  final VoidCallback? onTap;
  final VoidCallback? onClose;
  final String? closeLabel;

  @override
  Widget build(BuildContext context) {
    Widget content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppIcon(icon, size: 22, color: AppColors.ink),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: strong, style: AppTypography.small.withWeight(700)),
                TextSpan(text: ' $text'),
              ],
            ),
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            style: AppTypography.small.withColor(AppColors.ink),
          ),
        ),
      ],
    );
    final tap = onTap;
    if (tap != null) {
      content = Pressable(onTap: tap, semanticLabel: '$strong $text', excludeChildSemantics: true, child: content);
    }
    final close = onClose;
    return Container(
      padding: close == null
          ? const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s14)
          : const EdgeInsets.only(left: AppSpacing.s16),
      decoration: BoxDecoration(color: AppColors.volt, borderRadius: AppRadii.circular(AppRadii.card)),
      child: close == null
          ? content
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s14),
                    child: content,
                  ),
                ),
                // Zona de atingere de 44 stă în colț; iconița rămâne aliniată cu textul.
                AppIconButton(
                  icon: AppIcons.close,
                  semanticLabel: closeLabel!,
                  onPressed: close,
                  variant: AppIconButtonVariant.ghost,
                ),
              ],
            ),
    );
  }
}

/// Card închis cu titlu și listă scurtă (Poze: „Le vezi doar tu”): `ink`, rază 16, padding 16;
/// iconiță 18 `volt` + titlu 15/600, apoi rânduri 14/18 `onDark2` la 6 px.
class DarkInfoCard extends StatelessWidget {
  const DarkInfoCard({super.key, required this.icon, required this.title, required this.lines});

  final AppIconData icon;
  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.circular(AppRadii.card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIcon(icon, size: 18, color: AppColors.volt),
              const SizedBox(width: AppSpacing.s8),
              Expanded(child: Text(title, style: AppTypography.bodyStrong.withColor(AppColors.onDark))),
            ],
          ),
          const SizedBox(height: AppSpacing.s10),
          for (var i = 0; i < lines.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.s6),
            Text(lines[i], style: AppTypography.inter(size: 14, lineHeight: 18).withColor(AppColors.onDark2)),
          ],
        ],
      ),
    );
  }
}
