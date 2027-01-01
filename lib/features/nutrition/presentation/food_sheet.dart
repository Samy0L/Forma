import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/food.dart';
import '../domain/nutrition_journal.dart';
import 'nutrition_controller.dart';
import 'nutrition_l10n.dart';
import 'nutrition_widgets.dart' show longestWordWidth;

/// Foaia alimentului din AdaugaAliment: `true` dacă a fost adăugat. [chooseMeal]: masa se poate schimba.
Future<bool> showAddFood(
  BuildContext context, {
  required DateTime day,
  required Food food,
  required Meal meal,
  required bool chooseMeal,
}) async =>
    await showAppBottomSheet<bool>(
      context: context,
      builder: (context) => FoodSheet.add(day: day, food: food, meal: meal, chooseMeal: chooseMeal),
    ) ??
    false;

/// Un aliment din jurnal: cantitatea, masa și ștergerea. [food] `null`: nu e în setul acestei versiuni.
Future<void> showEditFood(
  BuildContext context, {
  required DateTime day,
  required JournalEntry entry,
  required Food? food,
}) => showAppBottomSheet<void>(
  context: context,
  builder: (context) => FoodSheet.edit(day: day, entry: entry, food: food),
);

class FoodSheet extends ConsumerStatefulWidget {
  const FoodSheet.add({
    super.key,
    required this.day,
    required Food this.food,
    required this.meal,
    required this.chooseMeal,
  }) : entry = null;

  FoodSheet.edit({super.key, required this.day, required JournalEntry this.entry, required this.food})
    : meal = entry.meal,
      chooseMeal = true;

  final DateTime day;
  final Food? food;
  final Meal meal;
  final bool chooseMeal;

  /// Intrarea de schimbat; `null` la adăugare.
  final JournalEntry? entry;

  @override
  ConsumerState<FoodSheet> createState() => _FoodSheetState();
}

class _FoodSheetState extends ConsumerState<FoodSheet> {
  late Meal _meal = widget.meal;
  late FoodUnit _unit;

  /// 0 cât timp în câmpul de grame nu e un număr bun.
  late double _amount;

  final TextEditingController _grams = TextEditingController();
  final FocusNode _gramsFocus = FocusNode();
  bool _gramsError = false;

  @override
  void initState() {
    super.initState();
    final food = widget.food;
    final entry = widget.entry;
    if (entry != null) {
      // O unitate care nu mai există la aliment trece pe gramele de atunci.
      final known = food == null || food.units.contains(entry.unit);
      _unit = known ? entry.unit : FoodUnit.gram;
      _amount = known ? entry.amount : entry.grams;
    } else {
      _unit = food!.units.first;
      _amount = food.initialAmount(_unit);
    }
    _showGrams();
  }

  @override
  void dispose() {
    _grams.dispose();
    _gramsFocus.dispose();
    super.dispose();
  }

  /// Scrie în câmp gramele alese altfel decât de mână.
  void _showGrams() {
    _gramsError = false;
    if (_unit != FoodUnit.gram) return;
    final text = '${_amount.round()}';
    _grams.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// Caloriile se schimbă la fiecare cifră. Câmpul golit nu e încă o greșeală; abia la „Adaugă”.
  void _typeGrams(String text) {
    final grams = Food.parseGrams(text);
    setState(() {
      _amount = grams ?? 0;
      _gramsError = grams == null && text.isNotEmpty;
    });
  }

  /// Altă unitate pornește de la o bucată / o lingură; gramele, de la cât era ales, la 10 g.
  void _pickUnit(Food food, FoodUnit unit) {
    if (unit == _unit) return;
    final grams = food.gramsOf(_unit, _amount);
    setState(() {
      _amount = unit == FoodUnit.gram
          ? ((grams / FoodUnit.gram.step).round() * FoodUnit.gram.step)
                .clamp(FoodUnit.gram.step, Food.maxGrams)
                .toDouble()
          : food.initialAmount(unit);
      _unit = unit;
      _showGrams();
    });
  }

  void _step(Food food, {required bool up}) {
    final next = food.stepFrom(_unit, _amount, up: up);
    if (next == null) return;
    setState(() {
      _amount = next;
      _showGrams();
    });
  }

  void _save() {
    if (_amount <= 0) {
      setState(() => _gramsError = true);
      _gramsFocus.requestFocus();
      return;
    }
    final journal = ref.read(nutritionJournalProvider.notifier);
    final entry = widget.entry;
    final food = widget.food;
    if (entry == null) {
      unawaited(journal.add(day: widget.day, food: food!, meal: _meal, unit: _unit, amount: _amount));
    } else {
      unawaited(journal.edit(day: widget.day, entry: entry, meal: _meal, food: food, unit: _unit, amount: _amount));
    }
    Navigator.of(context).pop(true);
  }

  void _delete(JournalEntry entry) {
    unawaited(ref.read(nutritionJournalProvider.notifier).remove(day: widget.day, id: entry.id));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final food = widget.food;
    final entry = widget.entry;
    final title = food?.title(l10n) ?? l10n.nutritionUnknownFood;
    final detail = food?.detail?.of(l10n.localeName);

    final sheet = AppBottomSheet(
      title: title,
      color: p.surface,
      header: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: AppSpacing.s12,
        runSpacing: AppSpacing.s4,
        children: [
          Semantics(header: true, child: Text(title.toUpperCase(), style: AppTypography.displayFood.withColor(p.text))),
          if (food != null) Text(l10n.nutritionSource, style: AppTypography.interNormal(size: 12).withColor(p.text2)),
        ],
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: entry == null ? l10n.nutritionAddTo(_meal.label(l10n)) : l10n.nutritionSaveEntry,
            onPressed: _save,
          ),
          if (entry != null) ...[
            const SizedBox(height: AppSpacing.s8),
            GhostLink(label: l10n.nutritionDeleteEntry, destructive: true, onPressed: () => _delete(entry)),
          ],
        ],
      ),
      child: Flexible(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (detail != null) ...[
                const SizedBox(height: AppSpacing.s4),
                Text(detail, style: AppTypography.interNormal(size: 13).withColor(p.text2)),
              ],
              if (food == null) ...[
                const SizedBox(height: AppSpacing.s12),
                Text(l10n.nutritionUnknownFoodNote, style: AppTypography.small.withColor(p.text2)),
              ] else ...[
                const SizedBox(height: AppSpacing.s10),
                Semantics(
                  container: true,
                  explicitChildNodes: true,
                  label: l10n.nutritionUnitGroup,
                  child: Wrap(
                    spacing: AppSpacing.s8,
                    runSpacing: AppSpacing.s4,
                    children: [
                      for (final unit in food.units)
                        _UnitPill(label: unit.label(l10n), selected: unit == _unit, onTap: () => _pickUnit(food, unit)),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                _AmountRow(
                  amount: _unit == FoodUnit.gram
                      ? AppTextField(
                          label: l10n.nutritionAmountField,
                          labelVisible: false,
                          unit: l10n.nutritionUnitG,
                          controller: _grams,
                          focusNode: _gramsFocus,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          maxLength: 4,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          hint: l10n.nutritionWeighed,
                          error: _gramsError ? l10n.nutritionGramsError : null,
                          onChanged: _typeGrams,
                        )
                      : _AmountText(amount: amountLabel(l10n, _unit, _amount), detail: _gramsLine(l10n, food)),
                  top: _unit == FoodUnit.gram,
                  onLess: food.stepFrom(_unit, _amount, up: false) == null ? null : () => _step(food, up: false),
                  onMore: food.stepFrom(_unit, _amount, up: true) == null ? null : () => _step(food, up: true),
                ),
                const SizedBox(height: AppSpacing.s14),
                _NutrientGrid(nutrients: food.nutrientsFor(food.gramsOf(_unit, _amount))),
              ],
              if (widget.chooseMeal) ...[
                const SizedBox(height: AppSpacing.s10),
                Semantics(
                  container: true,
                  explicitChildNodes: true,
                  label: l10n.nutritionMealGroup,
                  child: Wrap(
                    spacing: AppSpacing.s8,
                    runSpacing: AppSpacing.s4,
                    children: [
                      for (final meal in Meal.values)
                        AppChip(
                          label: meal.label(l10n),
                          selected: meal == _meal,
                          onTap: () => setState(() => _meal = meal),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    // Deasupra tastaturii, cu butonul de adăugare la vedere.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: sheet,
    );
  }

  /// „≈ 100 g, fără coajă și sâmbure”.
  String _gramsLine(AppLocalizations l10n, Food food) {
    final grams = grouped(food.gramsOf(_unit, _amount).round());
    final note = food.portion(_unit)?.note?.of(l10n.localeName);
    return note == null ? l10n.nutritionApprox(grams) : l10n.nutritionApproxNote(grams, note);
  }
}

/// Unitatea: pastilă de 40, 14/600; aleasă, `ink`.
class _UnitPill extends StatelessWidget {
  const _UnitPill({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable.builder(
      onTap: onTap,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      feedback: selected ? PressFeedback.fade : PressFeedback.none,
      builder: (context, pressed) => Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
        decoration: BoxDecoration(
          color: selected ? p.selectedFill : (pressed ? p.pressedFill : p.surface),
          borderRadius: AppRadii.circular(AppRadii.pill),
          border: Border.all(color: selected ? p.selectedFill : p.chipLine, width: 1.5),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(label, style: AppTypography.label.withColor(selected ? p.onSelectedFill : p.text)),
        ),
      ),
    );
  }
}

/// „½ bucată”, la 32, și gramele dedesubt.
class _AmountText extends StatelessWidget {
  const _AmountText({required this.amount, required this.detail});

  final String amount;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Column(
        children: [
          Text(amount, textAlign: TextAlign.center, style: AppTypography.numberNutrition(32).withColor(p.text)),
          const SizedBox(height: AppSpacing.s2),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: AppTypography.interNormal(size: 13).withColor(p.text2),
          ),
        ],
      ),
    );
  }
}

/// „− ½ bucată +”: butoane de 52 și cantitatea între ele ([_AmountText] sau câmpul de grame).
class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.amount, required this.top, required this.onLess, required this.onMore});

  final Widget amount;

  /// Butoanele în dreptul câmpului (tot 52), nu la mijloc: sub el e nota sau eroarea.
  final bool top;
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    Widget button(AppIconData? icon, String label, VoidCallback? onTap) => Pressable.builder(
      onTap: onTap,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, pressed) => Container(
        width: 52,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: pressed ? p.pressedFill : p.surface,
          borderRadius: AppRadii.circular(AppRadii.button),
          border: Border.all(color: p.chipLine, width: 1.5),
        ),
        child: icon == null
            // Setul de iconițe n-are minus: linia din design, 12,6 × 1,8 la mărimea 18.
            ? Container(
                width: 12.6,
                height: 1.8,
                decoration: BoxDecoration(color: p.text, borderRadius: AppRadii.circular(1)),
              )
            : AppIcon(icon, size: 18, color: p.text, strokeWidth: 2.4),
      ),
    );
    return Row(
      crossAxisAlignment: top ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        button(null, l10n.nutritionLess, onLess),
        const SizedBox(width: AppSpacing.s12),
        Expanded(child: amount),
        const SizedBox(width: AppSpacing.s12),
        button(AppIcons.plus, l10n.nutritionMore, onMore),
      ],
    );
  }
}

/// Caloriile și macronutrienții cantității alese: patru coloane sau, unde cel mai lung nume nu încape
/// (ecran îngust, text mărit), câte două.
class _NutrientGrid extends StatelessWidget {
  const _NutrientGrid({required this.nutrients});

  final Nutrients nutrients;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final labelStyle = AppTypography.interNormal(size: 12);
    final cells = [
      (grouped(nutrients.kcal.round()), l10n.nutritionKcal),
      (l10n.nutritionGrams(grouped(nutrients.protein.round())), l10n.nutritionProteinLower),
      (l10n.nutritionGrams(grouped(nutrients.fat.round())), l10n.nutritionFatLower),
      (l10n.nutritionGrams(grouped(nutrients.carbs.round())), l10n.nutritionCarbsLower),
    ];
    Widget cell((String, String) c) => Expanded(
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(c.$1, style: AppTypography.numberNutrition(22).withColor(p.text)),
            const SizedBox(height: AppSpacing.s2),
            Text(c.$2, style: labelStyle.withColor(p.text2)),
          ],
        ),
      ),
    );
    Widget row(List<(String, String)> items) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, item) in items.indexed) ...[if (i > 0) const SizedBox(width: AppSpacing.s6), cell(item)],
      ],
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s12),
      decoration: BoxDecoration(color: p.background, borderRadius: AppRadii.circular(AppRadii.button)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final column = (constraints.maxWidth - 3 * AppSpacing.s6) / 4;
          final fits = longestWordWidth(context, l10n.nutritionCarbsLower, labelStyle) <= column;
          if (fits) return row(cells);
          return Column(
            children: [
              row(cells.sublist(0, 2)),
              const SizedBox(height: AppSpacing.s10),
              row(cells.sublist(2)),
            ],
          );
        },
      ),
    );
  }
}
