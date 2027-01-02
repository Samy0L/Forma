import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/food_catalog_source.dart';
import '../domain/food.dart';
import '../domain/nutrition_journal.dart';
import 'food_sheet.dart';
import 'nutrition_controller.dart';
import 'nutrition_l10n.dart';
import 'nutrition_widgets.dart';

/// JurnalZi: ce s-a mâncat într-o zi, pe mese, cu trecerea la zilele dinainte (nu în viitor).
class NutritionJournalScreen extends ConsumerStatefulWidget {
  const NutritionJournalScreen({super.key, this.day});

  /// Ziua de la care pornește; `null`: azi.
  final DateTime? day;

  @override
  ConsumerState<NutritionJournalScreen> createState() => _NutritionJournalScreenState();
}

class _NutritionJournalScreenState extends ConsumerState<NutritionJournalScreen> {
  /// `null`: azi, și după miezul nopții.
  late DateTime? _day = widget.day;

  void _move(DateTime from, int days) {
    final today = ref.read(currentDayProvider);
    final next = DateTime(from.year, from.month, from.day + days);
    setState(() => _day = next.isBefore(today) ? next : null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final target = ref.watch(nutritionTargetProvider);
    // Cu nutriția oprită, routerul duce la Azi.
    if (target == null) return const SizedBox.shrink();
    final today = ref.watch(currentDayProvider);
    final chosen = _day;
    final date = chosen == null || chosen.isAfter(today) ? today : dateOnly(chosen);
    final isToday = date == today;
    final day = ref.watch(nutritionJournalProvider).dayOf(date);
    final dayTarget = isToday ? DayTarget.of(target, today) : day.target ?? DayTarget.of(target, today);
    final foods = ref.watch(foodCatalogProvider).value;

    void add([Meal? meal]) =>
        unawaited(context.push(AppRoutes.nutritionAddTo(day: date, meal: meal, fromJournal: true)));

    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footerGap: AppSpacing.s18,
      footer: SecondaryButton(
        label: l10n.nutritionSearchFood,
        icon: AppIcons.search,
        height: AppSizes.primaryButton,
        onPressed: add,
      ),
      children: [
        _DayHeader(
          label: journalDayLabel(l10n, today, date),
          onBack: () => context.canPop() ? context.pop() : context.go(AppRoutes.today),
          onPrevious: () => _move(date, -1),
          onNext: isToday ? null : () => _move(date, 1),
        ),
        const SizedBox(height: AppSpacing.s16),
        Semantics(
          header: true,
          child: Text(l10n.nutritionJournalTitle.toUpperCase(), style: AppTypography.displayHero.withColor(p.text)),
        ),
        const SizedBox(height: AppSpacing.s14),
        _Summary(day: day, target: dayTarget, isToday: isToday),
        if (isToday && target.movedToMaintenance) ...[
          const SizedBox(height: AppSpacing.s10),
          InlineNote(icon: AppIcons.info, text: l10n.nutritionMovedToMaintenance),
        ],
        const SizedBox(height: AppSpacing.s6),
        for (final meal in Meal.values) ...[
          const SizedBox(height: AppSpacing.s6),
          _MealHeader(meal: meal, kcal: day.kcalOf(meal), onAdd: () => add(meal)),
          if (day.entriesOf(meal) case final entries when entries.isNotEmpty)
            ListCard(
              children: [
                for (final entry in entries)
                  _EntryRow(
                    key: ValueKey('journal-${entry.id}'),
                    entry: entry,
                    food: foods?.byId(entry.foodId),
                    // Cât se încarcă lista, rândul nu se poate deschide.
                    onTap: foods == null
                        ? null
                        : () =>
                              unawaited(showEditFood(context, day: date, entry: entry, food: foods.byId(entry.foodId))),
                  ),
              ],
            )
          else
            _EmptyMeal(onTap: () => add(meal)),
        ],
      ],
    );
  }
}

/// Înapoi, apoi „‹ Azi, vineri 1 ian. ›”; ziua de mâine nu se poate deschide.
class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.label, required this.onBack, required this.onPrevious, required this.onNext});

  final String label;
  final VoidCallback onBack;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Pe ecranele înguste, locul gol din dreapta (care ține ziua centrată) rămâne pentru text.
    final narrow = MediaQuery.sizeOf(context).width < 360;
    final next = AppIconButton(
      icon: AppIcons.chevronRight,
      semanticLabel: l10n.nutritionNextDay,
      variant: AppIconButtonVariant.ghost,
      iconStrokeWidth: 2.2,
      onPressed: onNext,
    );
    return Row(
      children: [
        AppBackButton(onPressed: onBack),
        const SizedBox(width: AppSpacing.s10),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIconButton(
                icon: AppIcons.chevronLeft,
                semanticLabel: l10n.nutritionPreviousDay,
                variant: AppIconButtonVariant.ghost,
                iconStrokeWidth: 2.2,
                onPressed: onPrevious,
              ),
              const SizedBox(width: AppSpacing.s4),
              Flexible(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyStrong.withColor(context.palette.text),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s4),
              next,
            ],
          ),
        ),
        if (!narrow) const SizedBox(width: AppSizes.control + AppSpacing.s10),
      ],
    );
  }
}

/// Caloriile zilei, „mai ai …” (sau, neutru, cu cât s-a trecut de țintă), bara și macronutrienții.
class _Summary extends StatelessWidget {
  const _Summary({required this.day, required this.target, required this.isToday});

  final NutritionDay day;
  final DayTarget target;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final total = day.total;
    final eaten = total.kcal.round();
    final left = target.kcal - eaten;
    final macros = [
      (total.protein.round(), l10n.nutritionSummaryProtein(grouped(target.protein))),
      (total.fat.round(), l10n.nutritionSummaryFat(grouped(target.fat))),
      (total.carbs.round(), l10n.nutritionSummaryCarbs(grouped(target.carbs))),
    ];
    final caption = AppTypography.interNormal(size: 13);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s18, vertical: AppSpacing.s16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.circular(AppRadii.hero),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s4,
            children: [
              CaloriesText(eaten: eaten, target: target.kcal),
              Text(
                left >= 0 ? l10n.nutritionLeft(grouped(left)) : l10n.nutritionOver(grouped(-left)),
                style: caption.withColor(p.text2),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          CaloriesBar(
            eaten: eaten,
            target: target.kcal,
            label: isToday ? l10n.nutritionCaloriesToday : l10n.nutritionCaloriesDay,
          ),
          const SizedBox(height: AppSpacing.s10),
          Wrap(
            spacing: AppSpacing.s14,
            runSpacing: AppSpacing.s4,
            children: [
              for (final (grams, rest) in macros)
                Text.rich(
                  TextSpan(
                    text: grouped(grams),
                    style: caption.withWeight(700).withColor(p.text),
                    children: [TextSpan(text: ' $rest', style: caption.withColor(p.text2))],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// „PRÂNZ · 627 kcal” și „+”.
class _MealHeader extends StatelessWidget {
  const _MealHeader({required this.meal, required this.kcal, required this.onAdd});

  final Meal meal;
  final int kcal;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = meal.label(l10n);
    return Row(
      children: [
        Expanded(child: NutritionEyebrow(name, detail: l10n.nutritionKcalValue(grouped(kcal)))),
        // Plusul stă la marginea conținutului, ca în design; zona lui crește în sus (sub ea e lista).
        Pressable(
          onTap: onAdd,
          semanticLabel: l10n.nutritionAddTo(name),
          excludeChildSemantics: true,
          touchZoneAlignment: Alignment.bottomRight,
          child: SizedBox.square(
            dimension: AppSizes.minTouchTarget,
            child: Align(
              alignment: Alignment.centerRight,
              child: AppIcon(AppIcons.plus, size: 18, color: context.palette.text, strokeWidth: 2.2),
            ),
          ),
        ),
      ],
    );
  }
}

/// Un aliment: numele, cantitatea și caloriile; atins, se deschide pentru editare.
class _EntryRow extends StatelessWidget {
  const _EntryRow({super.key, required this.entry, required this.food, required this.onTap});

  final JournalEntry entry;
  final Food? food;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Pressable.builder(
      onTap: onTap,
      dimWhenDisabled: false,
      builder: (context, pressed) => Container(
        constraints: const BoxConstraints(minHeight: 50),
        color: pressed ? p.pressedFill : null,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s6),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food?.fullName(l10n) ?? l10n.nutritionUnknownFood,
                    style: AppTypography.interNormal(size: 15, weight: 600).withColor(p.text),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    amountLabel(l10n, entry.unit, entry.amount),
                    style: AppTypography.interNormal(size: 13).withColor(p.text2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s10),
            Semantics(
              label: l10n.nutritionKcalValue(grouped(entry.kcal)),
              excludeSemantics: true,
              child: Text(grouped(entry.kcal), style: AppTypography.label.withColor(p.text)),
            ),
          ],
        ),
      ),
    );
  }
}

/// „Nimic încă. Adaugă ce ai mâncat.”
class _EmptyMeal extends StatelessWidget {
  const _EmptyMeal({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable.builder(
      onTap: onTap,
      builder: (context, pressed) => DashedBox(
        color: AppColors.slotDash,
        radius: AppRadii.card,
        fill: pressed ? p.pressedFill : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          alignment: AlignmentDirectional.centerStart,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s6),
          child: Text(AppLocalizations.of(context).nutritionMealEmpty, style: AppTypography.small.withColor(p.text2)),
        ),
      ),
    );
  }
}
