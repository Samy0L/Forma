import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/nutrition_calculator.dart';
import '../domain/nutrition_journal.dart';
import '../domain/nutrition_profile.dart';
import 'nutrition_l10n.dart';

/// Cât ocupă cel mai lung cuvânt din [text], la mărimea de text aleasă pe telefon: unde nu încape, ecranele
/// trec pe rânduri, ca niciun cuvânt să nu se rupă la mijloc.
double longestWordWidth(BuildContext context, String text, TextStyle style) {
  var widest = 0.0;
  for (final word in text.split(RegExp(r'[ \n]'))) {
    final painter = TextPainter(
      text: TextSpan(text: word, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    widest = math.max(widest, painter.width);
    painter.dispose();
  }
  return widest;
}

/// O opțiune din [ChoiceSegments]; [enabled] `false`: apare, dar nu se poate alege.
typedef ChoiceSegment<T> = ({T value, String label, bool enabled});

/// Alegerea pe segmente din configurarea nutriției: sexul (rază 12, segmente de 44) și scopul (rază 16,
/// segmente de minimum 48, cu eticheta pe două rânduri). Padding-ul de 4 al pistei ține de segmente, deci
/// zonele de atingere acoperă toată pista.
class ChoiceSegments<T> extends StatelessWidget {
  const ChoiceSegments({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.large = false,
  });

  final List<ChoiceSegment<T>> segments;
  final T? value;
  final ValueChanged<T> onChanged;
  final String semanticLabel;

  /// Scopul: rază 16 / 12, minimum 48; altfel sexul: rază 12 / 9, minimum 44.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const pad = AppSpacing.s4;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: Container(
        decoration: BoxDecoration(
          color: p.track,
          borderRadius: AppRadii.circular(large ? AppRadii.card : AppRadii.control),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final n = segments.length;
            final room = constraints.maxWidth / n - 2 * pad - 2 * AppSpacing.s4;
            final stacked = segments.any((s) => longestWordWidth(context, s.label, _style) > room);
            if (stacked) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, segment) in segments.indexed)
                    _segment(
                      context,
                      segment,
                      EdgeInsets.fromLTRB(pad, i == 0 ? pad : pad / 2, pad, i == n - 1 ? pad : pad / 2),
                    ),
                ],
              );
            }
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, segment) in segments.indexed)
                    Expanded(
                      child: _segment(
                        context,
                        segment,
                        EdgeInsets.fromLTRB(i == 0 ? pad : pad / 2, pad, i == n - 1 ? pad : pad / 2, pad),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  static final TextStyle _style = AppTypography.inter(size: 14, weight: 600, lineHeight: 17);

  Widget _segment(BuildContext context, ChoiceSegment<T> segment, EdgeInsets margin) {
    final p = context.palette;
    final chosen = segment.value == value;
    return Pressable(
      onTap: segment.enabled ? () => onChanged(segment.value) : null,
      dimWhenDisabled: false,
      checked: chosen,
      inMutuallyExclusiveGroup: true,
      child: Padding(
        padding: margin,
        child: Container(
          constraints: BoxConstraints(minHeight: large ? 48 : AppSizes.control),
          padding: const EdgeInsets.all(AppSpacing.s4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: chosen ? p.segmentActive : null,
            borderRadius: AppRadii.circular(large ? AppRadii.control : AppRadii.inner),
            boxShadow: chosen
                ? const [BoxShadow(color: AppColors.segmentShadow, offset: Offset(0, 1), blurRadius: 2)]
                : null,
          ),
          child: Text(
            segment.label,
            textAlign: TextAlign.center,
            // Designul are #6B6E75 (3,95:1 pe `track`); `ink3` trece de 4,5:1, deci opțiunea oprită se citește.
            style: _style.withColor(segment.enabled ? p.text : p.text3),
          ),
        ),
      ),
    );
  }
}

/// Nota pe fundal `track`, rază 14, 13/18 (restricția scopului, nota despre estimări).
class NutritionNote extends StatelessWidget {
  const NutritionNote(this.text, {super.key, this.icon});

  final String text;
  final AppIconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final icon = this.icon;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.s14,
        vertical: icon == null ? AppSpacing.s10 : AppSpacing.s12,
      ),
      decoration: BoxDecoration(color: p.track, borderRadius: AppRadii.circular(AppRadii.button)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: AppIcon(icon, size: 18, color: p.text),
            ),
            const SizedBox(width: AppSpacing.s10),
          ],
          Expanded(child: Text(text, style: AppTypography.caption.withColor(p.text))),
        ],
      ),
    );
  }
}

/// Numele unei secțiuni: 12/600, MAJUSCULE, `ink2`, cu o completare mică („· 416 kcal”).
class NutritionEyebrow extends StatelessWidget {
  const NutritionEyebrow(this.text, {super.key, this.detail, this.header = true});

  final String text;
  final String? detail;
  final bool header;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final style = AppTypography.eyebrowSmall.withColor(p.text2);
    return Semantics(
      header: header,
      label: detail == null ? text : '$text, $detail',
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          text: text.toUpperCase(),
          children: [
            if (detail != null)
              TextSpan(text: ' · $detail', style: AppTypography.inter(size: 12, weight: 500).withColor(p.text2)),
          ],
        ),
        style: style,
      ),
    );
  }
}

/// Bara caloriilor: 8 înălțime, neagră pe `track`. Peste țintă rămâne plină și neagră, fără culori de
/// alarmă (DESIGN-nutritie.md, „Fără presiune”).
class CaloriesBar extends StatelessWidget {
  const CaloriesBar({super.key, required this.eaten, required this.target, required this.label});

  final int eaten;
  final int target;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    role: SemanticsRole.progressBar,
    label: label,
    minValue: '0',
    maxValue: '$target',
    value: '${math.min(eaten, target)}',
    child: _Bar(height: 8, share: target <= 0 ? 0 : eaten / target, color: context.palette.text),
  );
}

class _Bar extends StatelessWidget {
  const _Bar({required this.height, required this.share, required this.color});

  final double height;
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AppRadii.circular(height / 2),
    child: ColoredBox(
      color: context.palette.track,
      child: SizedBox(
        height: height,
        child: FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: share.clamp(0, 1).toDouble(),
          child: ColoredBox(color: color),
        ),
      ),
    ),
  );
}

/// Caloriile mari și „din 2 450 kcal”.
class CaloriesText extends StatelessWidget {
  const CaloriesText({super.key, required this.eaten, required this.target});

  final int eaten;
  final int target;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Text.rich(
      TextSpan(
        text: grouped(eaten),
        style: AppTypography.numberNutrition(40).withColor(p.text),
        children: [
          // Spațiu normal: pe ecranele înguste „din …” trece întreg pe rândul următor.
          TextSpan(
            text: ' ${l10n.nutritionOfTarget(grouped(target)).replaceAll(' ', '\u00A0')}',
            style: AppTypography.inter(size: 14).withColor(p.text2),
          ),
        ],
      ),
    );
  }
}

/// Cele trei coloane de pe cardul din Azi: numele, „89 / 125 g” și bara de 4. Unde o coloană nu încape
/// (ecran îngust, text mărit), câte un rând pentru fiecare.
class MacroColumns extends StatelessWidget {
  const MacroColumns({super.key, required this.day, required this.target});

  final NutritionDay day;
  final DayTarget target;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final total = day.total;
    final macros = [
      (l10n.nutritionProtein, total.protein.round(), target.protein, AppColors.macroProtein),
      (l10n.nutritionFat, total.fat.round(), target.fat, AppColors.macroFat),
      (l10n.nutritionCarbs, total.carbs.round(), target.carbs, AppColors.macroCarbs),
    ];
    final nameStyle = AppTypography.interNormal(size: 12);
    final valueStyle = AppTypography.interNormal(size: 14, weight: 600);
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = (constraints.maxWidth - 2 * AppSpacing.s10) / 3;
        String value(int eaten, int goal) => l10n.nutritionMacroOf(grouped(eaten), grouped(goal));
        final stacked = macros.any(
          (m) =>
              longestWordWidth(context, m.$1, nameStyle) > room ||
              longestWordWidth(context, value(m.$2, m.$3).replaceAll(' ', '\u00A0'), valueStyle) > room,
        );
        final cells = [
          for (final (name, eaten, goal, color) in macros)
            Semantics(
              container: true,
              label: l10n.nutritionMacroSemantics(name, grouped(eaten), grouped(goal)),
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (stacked)
                    Row(
                      children: [
                        Expanded(child: Text(name, style: nameStyle.withColor(p.text2))),
                        Text(value(eaten, goal), style: valueStyle.withColor(p.text)),
                      ],
                    )
                  else ...[
                    Text(name, style: nameStyle.withColor(p.text2)),
                    const SizedBox(height: AppSpacing.s4),
                    Text(value(eaten, goal), style: valueStyle.withColor(p.text)),
                  ],
                  const SizedBox(height: AppSpacing.s4),
                  _Bar(height: 4, share: goal <= 0 ? 0 : eaten / goal, color: color),
                ],
              ),
            ),
        ];
        if (stacked) return Column(spacing: AppSpacing.s8, children: cells);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s10,
          children: [for (final cell in cells) Expanded(child: cell)],
        );
      },
    );
  }
}

/// Cardul închis din NutritieScop: „Ținta ta pe zi”, caloriile la 64, ritmul și macronutrienții.
class TargetCard extends StatelessWidget {
  const TargetCard({super.key, required this.target});

  final NutritionTarget target;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final macros = [
      (l10n.nutritionProtein, target.proteinG, target.proteinG * 4, AppColors.volt),
      (l10n.nutritionFat, target.fatG, target.fatG * 9, AppColors.muscleSoft),
      (l10n.nutritionCarbs, target.carbsG, target.carbsG * 4, AppColors.holoBlue),
    ];
    return AppHeroCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20, vertical: AppSpacing.s18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  label: l10n.nutritionTargetLabel,
                  excludeSemantics: true,
                  child: Text(
                    l10n.nutritionTargetLabel.toUpperCase(),
                    style: AppTypography.eyebrowSmall.withColor(AppColors.onDark3),
                  ),
                ),
                const SizedBox(height: AppSpacing.s6),
                Text.rich(
                  TextSpan(
                    text: grouped(target.kcal),
                    style: AppTypography.numberNutrition(64).withColor(AppColors.onDark),
                    children: [
                      TextSpan(
                        text: ' ${l10n.nutritionKcal}',
                        style: AppTypography.inter(size: 16, weight: 600).withColor(AppColors.onDark2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s6),
                Text(targetLine(l10n, target), style: AppTypography.small.withColor(AppColors.onDark2)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s14),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: AppRadii.circular(5),
              child: SizedBox(
                height: 10,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, (_, _, kcal, color)) in macros.indexed)
                      if (kcal > 0) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.s2),
                        Expanded(
                          flex: kcal,
                          child: ColoredBox(color: color),
                        ),
                      ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          LayoutBuilder(
            builder: (context, constraints) {
              final nameStyle = AppTypography.interNormal(size: 12);
              final room = (constraints.maxWidth - 2 * AppSpacing.s8) / 3 - 8 - AppSpacing.s6;
              final stacked = macros.any((m) => longestWordWidth(context, m.$1, nameStyle) > room);
              Widget name(String text, Color color) => Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: color, borderRadius: AppRadii.circular(2)),
                  ),
                  const SizedBox(width: AppSpacing.s6),
                  Flexible(child: Text(text, style: nameStyle.withColor(AppColors.onDark2))),
                ],
              );
              Widget grams(int value) => Text.rich(
                TextSpan(
                  text: '$value',
                  style: AppTypography.numberNutrition(26).withColor(AppColors.onDark),
                  children: [
                    TextSpan(text: '\u00A0g', style: AppTypography.numberNutrition(15).withColor(AppColors.onDark2)),
                  ],
                ),
              );
              if (stacked) {
                return Column(
                  spacing: AppSpacing.s8,
                  children: [
                    for (final (text, value, _, color) in macros)
                      MergeSemantics(
                        child: Row(
                          children: [
                            Expanded(child: name(text, color)),
                            grams(value),
                          ],
                        ),
                      ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s8,
                children: [
                  for (final (text, value, _, color) in macros)
                    Expanded(
                      child: MergeSemantics(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: AppSpacing.s3,
                          children: [name(text, color), grams(value)],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// „Păstrezi greutatea de acum.” sau „Menținere: 2 450 kcal · ritm estimat: …”.
String targetLine(AppLocalizations l10n, NutritionTarget target) {
  final pace = paceLabel(l10n, target);
  final maintenance = grouped(target.maintenanceKcal);
  return target.goal == NutritionGoal.maintain
      ? l10n.nutritionMaintainLine
      : pace == null
      ? l10n.nutritionMaintenanceLine(maintenance)
      : l10n.nutritionPaceLine(maintenance, pace);
}
