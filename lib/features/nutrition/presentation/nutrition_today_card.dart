import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/nutrition_journal.dart';
import 'nutrition_controller.dart';
import 'nutrition_goal_screen.dart' show NutritionLink;
import 'nutrition_widgets.dart';

/// Cardul „Nutriție azi” (AziNutritie), sub antrenament; doar cu nutriția pornită.
class NutritionTodayCard extends ConsumerWidget {
  const NutritionTodayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final target = ref.watch(nutritionTargetProvider);
    if (target == null) return const SizedBox.shrink();
    final today = ref.watch(currentDayProvider);
    final day = ref.watch(nutritionJournalProvider).dayOf(today);
    final eaten = day.total.kcal.round();

    return Container(
      // Designul: 16 / 18, cu butonul de 44 ieșit cu 6 în marginea cardului.
      padding: const EdgeInsets.fromLTRB(AppSpacing.s18, AppSpacing.s10, AppSpacing.s12, AppSpacing.s18),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.circular(AppRadii.heroLarge),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: NutritionEyebrow(l10n.nutritionToday)),
              const SizedBox(width: AppSpacing.s8),
              _AddPill(label: l10n.nutritionAddMeal, onTap: () => context.push(AppRoutes.nutritionAdd)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.s6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CaloriesText(eaten: eaten, target: target.kcal),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    NutritionLink(
                      label: l10n.nutritionJournalLink,
                      // Zona crește în jos: deasupra e „Adaugă masa”.
                      zoneAlignment: Alignment.topCenter,
                      onTap: () => context.push(AppRoutes.nutritionJournal),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s6),
                CaloriesBar(eaten: eaten, target: target.kcal, label: l10n.nutritionCaloriesToday),
                const SizedBox(height: AppSpacing.s12),
                MacroColumns(day: day, target: DayTarget.of(target, today)),
                if (target.movedToMaintenance) ...[
                  const SizedBox(height: AppSpacing.s12),
                  InlineNote(icon: AppIcons.info, text: l10n.nutritionMovedToMaintenance),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// „+ Adaugă masa”: pastilă `ink` de 44, cu plusul `volt`.
class _AddPill extends StatelessWidget {
  const _AddPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    feedback: PressFeedback.fade,
    touchZoneAlignment: Alignment.bottomCenter,
    child: Container(
      height: AppSizes.minTouchTarget,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
      decoration: BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.circular(AppRadii.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppIcon(AppIcons.plus, size: 14, color: AppColors.volt, strokeWidth: 2.6),
          const SizedBox(width: AppSpacing.s6),
          Text(label, style: AppTypography.inter(size: 14, weight: 700).withColor(AppColors.onDark)),
        ],
      ),
    ),
  );
}
