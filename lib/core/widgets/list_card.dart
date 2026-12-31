import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'icons/app_icon.dart';
import 'pressable.dart';

/// Card alb cu rânduri: contur `line`, rază 16, separatoare `lineSoft` între rânduri.
class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.circular(AppRadii.card),
        border: Border.all(color: p.line),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Container(height: 1, color: p.lineSoft),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Fundalul unui rând.
enum ListRowTone {
  normal,

  /// `surfaceSubtle` — încălzire / revenire în plan.
  subtle,

  /// `voltTint` — rând evidențiat („nesigur — confirmă”).
  highlight,
}

/// Rând de listă: padding 0 14, spațiu 12, titlu 15/600, subtitlu 13 `ink3`.
/// Înălțimi uzuale: 56 (Plan, Recorduri), 60 (Echipament), 68 (rând evidențiat).
/// Cu [onTap], apăsat: fundal `pressedFill`.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.height = 56,
    this.tone = ListRowTone.normal,
    this.subtitleSize = 13,
    this.subtitleMaxLines = 1,
    this.leadingInset = AppSpacing.s14,
    this.leadingGap = AppSpacing.s12,
    this.onTap,
    this.selected,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;

  /// Înălțimea din design; rândul crește doar dacă textul mărit nu încape.
  final double height;
  final ListRowTone tone;

  /// 13 (Echipament) sau 12 (Plan, Recorduri).
  final double subtitleSize;

  /// Mai multe pe rândul evidențiat din Echipament („Nu sunt sigur: bară dreaptă sau EZ?”).
  final int subtitleMaxLines;

  /// Marginea din stânga și spațiul dintre [leading] și titlu (6 și 10 la miniaturile de aparate).
  final double leadingInset;
  final double leadingGap;
  final VoidCallback? onTap;

  /// Opțiune dintr-o listă cu o singură alegere (ex. lunile din Comparator): citită ca selectată.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    if (onTap == null) return _buildRow(context, pressed: false);
    return Pressable.builder(
      onTap: onTap,
      selected: selected,
      inMutuallyExclusiveGroup: selected != null,
      builder: (context, pressed) => _buildRow(context, pressed: pressed),
    );
  }

  Widget _buildRow(BuildContext context, {required bool pressed}) {
    final p = context.palette;
    final bg = pressed
        ? p.pressedFill
        : switch (tone) {
            ListRowTone.normal => null,
            ListRowTone.subtle => p.surfaceSubtle,
            ListRowTone.highlight => p.isDark ? p.track : AppColors.voltTint,
          };
    return Container(
      constraints: BoxConstraints(minHeight: height),
      color: bg,
      padding: EdgeInsets.fromLTRB(leadingInset, AppSpacing.s4, AppSpacing.s14, AppSpacing.s4),
      child: Row(
        children: [
          if (leading != null) ...[leading!, SizedBox(width: leadingGap)],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyStrong.withColor(p.text),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 1),
                  Text(
                    subtitle!,
                    maxLines: subtitleMaxLines,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.inter(size: subtitleSize)
                        .withColor(tone == ListRowTone.highlight ? p.text2 : p.text3),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: AppSpacing.s12), trailing!],
        ],
      ),
    );
  }
}

/// Rândul de încălzire / revenire din Plan: 50 înălțime, fundal `surfaceSubtle`,
/// iconiță 20, „**Încălzire · 6 min** · bicicletă + mobilitate”, „AUTO” în dreapta.
class ListSummaryRow extends StatelessWidget {
  const ListSummaryRow({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    this.trailingLabel,
  });

  final AppIconData icon;
  final String title;
  final String detail;
  final String? trailingLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      height: 50,
      color: p.surfaceSubtle,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
      child: Row(
        children: [
          AppIcon(icon, size: 20, color: p.text),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: title, style: AppTypography.small.withWeight(600)),
                  TextSpan(
                    text: ' $detail',
                    style: TextStyle(color: p.text2),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.inter(size: 14).withColor(p.text),
            ),
          ),
          if (trailingLabel != null) ...[
            const SizedBox(width: AppSpacing.s12),
            Text(
              trailingLabel!,
              style: AppTypography.inter(
                size: 11,
                weight: 700,
                letterSpacingEm: 0.06,
              ).withColor(p.text2),
            ),
          ],
        ],
      ),
    );
  }
}

/// Iconița de aparat din rânduri: 40×40, rază 10, fundal `bg` (evidențiat: `volt`), iconiță 24.
class ListRowIcon extends StatelessWidget {
  const ListRowIcon(this.icon, {super.key, this.highlighted = false});

  final AppIconData icon;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: highlighted ? AppColors.volt : p.background,
        borderRadius: AppRadii.circular(AppRadii.innerLarge),
      ),
      child: AppIcon(icon, size: 24, color: highlighted ? AppColors.ink : p.text),
    );
  }
}

/// Numărul de ordine din rânduri („01”): Archivo 14/700, `ink3`, lățime 18.
class ListRowIndex extends StatelessWidget {
  const ListRowIndex(this.index, {super.key, this.width = 18});

  final String index;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Text(index, style: AppTypography.index.withColor(context.palette.text3)),
    );
  }
}

/// Valoarea din dreapta în Plan: „3 × 10” (Archivo 16/800) peste „20 kg” (12, `ink2`).
class ListRowValue extends StatelessWidget {
  const ListRowValue({super.key, required this.value, this.caption});

  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(value, style: AppTypography.numberRow.withColor(p.text)),
        if (caption != null) ...[
          const SizedBox(height: 1),
          Text(caption!, style: AppTypography.micro.withColor(p.text2)),
        ],
      ],
    );
  }
}

/// Rând de program (Zile): 46 înălțime, ziua pe 84 px (14 `ink2`), sesiunea 15/600
/// și durata în dreapta (13 `ink3`).
class ScheduleRow extends StatelessWidget {
  const ScheduleRow({super.key, required this.label, required this.title, this.trailing});

  final String label;
  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s6),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          SizedBox(width: 84, child: Text(label, style: AppTypography.inter(size: 14).withColor(p.text2))),
          const SizedBox(width: AppSpacing.s12),
          Expanded(child: Text(title, style: AppTypography.bodyStrong.withColor(p.text))),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.s12),
            Text(trailing!, style: AppTypography.inter(size: 13).withColor(p.text3)),
          ],
        ],
      ),
    );
  }
}

/// Rând cu un mesaj scurt în locul listei goale (Zile: „Alege cel puțin o zi.”): 52, 14 `ink2`.
class ListMessageRow extends StatelessWidget {
  const ListMessageRow(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s8),
      alignment: Alignment.centerLeft,
      child: Text(text, style: AppTypography.inter(size: 14).withColor(context.palette.text2)),
    );
  }
}
