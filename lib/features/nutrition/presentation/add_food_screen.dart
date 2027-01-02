import 'dart:async';

import 'package:flutter/services.dart';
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
import '../domain/food_search.dart';
import '../domain/nutrition_journal.dart';
import 'food_sheet.dart';
import 'nutrition_controller.dart';
import 'nutrition_l10n.dart';

/// AdaugaAliment: căutarea și lista; un aliment atins își deschide foaia cu unitatea și cantitatea.
class AddFoodScreen extends ConsumerStatefulWidget {
  const AddFoodScreen({super.key, this.day, this.meal, this.fromJournal = false});

  /// `null`: azi.
  final DateTime? day;

  /// Masa aleasă din jurnal; `null` („Adaugă masa”, „Caută aliment”): cea potrivită orei, de schimbat în
  /// foaia alimentului.
  final Meal? meal;

  /// Deschis din jurnal: după adăugare se întoarce la el; altfel îl deschide.
  final bool fromJournal;

  @override
  ConsumerState<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends ConsumerState<AddFoodScreen> {
  final TextEditingController _query = TextEditingController();
  late final Meal _meal = widget.meal ?? Meal.suggestedAt(ref.read(clockProvider)());

  /// Alimentul cu foaia deschisă.
  String? _open;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _pick(Food food, DateTime day) async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _open = food.id);
    final added = await showAddFood(context, day: day, food: food, meal: _meal, chooseMeal: widget.meal == null);
    if (!mounted) return;
    setState(() => _open = null);
    if (!added) return;
    if (widget.fromJournal && context.canPop()) {
      context.pop();
    } else {
      context.pushReplacement(AppRoutes.nutritionJournalOf(day));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final today = ref.watch(currentDayProvider);
    final asked = widget.day;
    final day = asked == null || asked.isAfter(today) ? today : dateOnly(asked);
    final catalog = ref.watch(foodCatalogProvider);
    final query = _query.text;

    final List<Widget> results;
    switch (catalog) {
      case AsyncValue(:final value?):
        final uses = FoodSearch.usesIn(ref.watch(nutritionJournalProvider), today);
        final foods = FoodSearch.search(value, query, uses: uses);
        results = [
          if (foods.isNotEmpty)
            ListCard(
              children: [
                for (final food in foods)
                  _FoodRow(
                    key: ValueKey('food-${food.id}'),
                    food: food,
                    chosen: _open == food.id,
                    onTap: () => unawaited(_pick(food, day)),
                  ),
              ],
            )
          else if (query.trim().isNotEmpty)
            Semantics(
              liveRegion: true,
              child: Text(l10n.nutritionNoResults(query.trim()), style: AppTypography.small.withColor(p.text2)),
            ),
        ];
      case AsyncValue(hasError: true):
        results = [
          Semantics(
            liveRegion: true,
            child: InlineNote(icon: AppIcons.alert, text: l10n.nutritionFoodsFailed),
          ),
          const SizedBox(height: AppSpacing.s12),
          SecondaryButton(
            label: l10n.nutritionRetry,
            variant: SecondaryButtonVariant.subtle,
            onPressed: () => ref.invalidate(foodCatalogProvider),
          ),
        ];
      default:
        results = const [];
    }

    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      children: [
        Row(
          children: [
            AppBackButton(onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.today)),
            const SizedBox(width: AppSpacing.s14),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(l10n.nutritionAddTo(_meal.label(l10n)), style: AppTypography.bodyStrong.withColor(p.text)),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        AppTextField(
          label: l10n.nutritionSearchLabel,
          labelVisible: false,
          prominent: true,
          controller: _query,
          placeholder: l10n.nutritionSearchPlaceholder,
          leadingIcon: AppIcons.search,
          textInputAction: TextInputAction.search,
          maxLength: 40,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.s10),
        ...results,
      ],
    );
  }
}

/// Un rezultat: minimum 56, numele și „crud · 160 kcal la 100 g”; bifa cât foaia lui e deschisă.
class _FoodRow extends StatelessWidget {
  const _FoodRow({super.key, required this.food, required this.chosen, required this.onTap});

  final Food food;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Pressable.builder(
      onTap: onTap,
      selected: chosen,
      builder: (context, pressed) => Container(
        constraints: const BoxConstraints(minHeight: 56),
        color: pressed ? p.pressedFill : (chosen ? AppColors.rowChosen : null),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s6),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(food.title(l10n), style: AppTypography.interNormal(size: 15, weight: 600).withColor(p.text)),
                  const SizedBox(height: 1),
                  Text(food.listLine(l10n), style: AppTypography.interNormal(size: 13).withColor(p.text2)),
                ],
              ),
            ),
            if (chosen) ...[
              const SizedBox(width: AppSpacing.s10),
              AppIcon(AppIcons.check, size: 18, color: p.text, strokeWidth: 2.6),
            ],
          ],
        ),
      ),
    );
  }
}
