import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/domain/onboarding_answers.dart' show Sex;
import '../domain/nutrition_calculator.dart';
import '../domain/nutrition_profile.dart';
import 'nutrition_controller.dart';
import 'nutrition_l10n.dart';
import 'nutrition_widgets.dart';

/// NutritieScop (2/2): scopul, ținta calculată pe loc, „Cum am calculat” și „Salvează ținta”.
class NutritionGoalScreen extends ConsumerStatefulWidget {
  const NutritionGoalScreen({super.key});

  @override
  ConsumerState<NutritionGoalScreen> createState() => _NutritionGoalScreenState();
}

class _NutritionGoalScreenState extends ConsumerState<NutritionGoalScreen> {
  late NutritionGoal _goal = ref.read(nutritionSettingsProvider)?.goal ?? NutritionGoal.maintain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final body = ref.watch(nutritionDraftProvider);
    // Fără date, routerul duce la NutritieDate.
    if (body == null) return const SizedBox.shrink();
    final workouts = ref.watch(workoutsPerWeekProvider);
    final today = ref.watch(currentDayProvider);
    final target = NutritionCalculator.target(
      body: body,
      goal: _goal,
      workoutsPerWeek: workouts,
      today: today,
      communityUnder18: ref.watch(communitySaysUnder18Provider),
    );
    final restriction = target.restriction.note(l10n);

    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: PrimaryButton(
        label: l10n.nutritionSaveTarget,
        onPressed: () {
          // Se salvează scopul pentru care e ținta de pe ecran, nu unul care nu mai e permis.
          unawaited(ref.read(nutritionSettingsProvider.notifier).save(body: body, goal: target.goal));
          context.go(AppRoutes.today);
        },
      ),
      children: [
        OnboardingProgress(
          step: 2,
          total: 2,
          onBack: () => context.canPop() ? context.pop() : context.go(AppRoutes.nutritionData),
        ),
        const SizedBox(height: AppSpacing.s18),
        Semantics(
          header: true,
          child: Text(l10n.nutritionGoalTitle.toUpperCase(), style: AppTypography.displayHero.withColor(p.text)),
        ),
        const SizedBox(height: AppSpacing.s14),
        ChoiceSegments<NutritionGoal>(
          large: true,
          semanticLabel: l10n.nutritionGoalGroup,
          value: target.goal,
          segments: [
            for (final goal in NutritionGoal.values)
              (value: goal, label: goal.label(l10n), enabled: target.restriction.allowed.contains(goal)),
          ],
          onChanged: (goal) => setState(() => _goal = goal),
        ),
        if (restriction != null) ...[
          const SizedBox(height: AppSpacing.s10),
          NutritionNote(target.movedToMaintenance ? '${l10n.nutritionMovedToMaintenance} $restriction' : restriction),
        ],
        const SizedBox(height: AppSpacing.s18),
        TargetCard(target: target),
        const SizedBox(height: AppSpacing.s8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: NutritionLink(
            label: l10n.nutritionHow,
            onTap: () => unawaited(
              showNutritionHow(context, body: body, target: target, workoutsPerWeek: workouts, today: today),
            ),
          ),
        ),
        NutritionNote(l10n.nutritionEstimateNote, icon: AppIcons.info),
      ],
    );
  }
}

/// Link text 14/600 cu săgeata mică („Cum am calculat ›”, „Jurnal ›”), 44 înălțime.
class NutritionLink extends StatelessWidget {
  const NutritionLink({super.key, required this.label, required this.onTap, this.zoneAlignment = Alignment.center});

  final String label;
  final VoidCallback onTap;
  final Alignment zoneAlignment;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: onTap,
      touchZoneAlignment: zoneAlignment,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(label, style: AppTypography.label.withColor(p.text))),
            const SizedBox(width: AppSpacing.s4),
            AppIcon(AppIcons.chevronRight, size: 14, color: p.text, strokeWidth: 2.4),
          ],
        ),
      ),
    );
  }
}

/// „Cum am calculat”: formula, factorul, cifrele intermediare și nota despre estimări.
Future<void> showNutritionHow(
  BuildContext context, {
  required NutritionBody body,
  required NutritionTarget target,
  required int workoutsPerWeek,
  required DateTime today,
}) => showAppBottomSheet<void>(
  context: context,
  builder: (context) => NutritionHowSheet(body: body, target: target, workoutsPerWeek: workoutsPerWeek, today: today),
);

class NutritionHowSheet extends StatelessWidget {
  const NutritionHowSheet({
    super.key,
    required this.body,
    required this.target,
    required this.workoutsPerWeek,
    required this.today,
  });

  final NutritionBody body;
  final NutritionTarget target;
  final int workoutsPerWeek;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final kg = decimal(l10n, body.weightKg);
    final years = body.ageOn(today);
    final pace = paceLabel(l10n, target);
    String kcal(int value) => l10n.nutritionKcalValue(grouped(value));
    final steps = [
      (
        l10n.nutritionHowResting,
        switch (body.sex) {
          Sex.male => l10n.nutritionHowRestingMale(kg, body.heightCm, years),
          Sex.female => l10n.nutritionHowRestingFemale(kg, body.heightCm, years),
          Sex.unspecified => l10n.nutritionHowRestingAverage(kg, body.heightCm, years),
        },
        kcal(target.restingKcal),
      ),
      (
        l10n.nutritionHowMaintenance,
        l10n.nutritionHowMaintenanceDetail(
          decimal(l10n, target.factor, digits: 3),
          body.activity.title(l10n),
          workoutsPerWeek,
        ),
        kcal(target.maintenanceKcal),
      ),
      (
        l10n.nutritionHowGoal(target.goal.label(l10n)),
        switch (target.goal) {
          NutritionGoal.maintain => l10n.nutritionHowMaintainDetail,
          NutritionGoal.lose => l10n.nutritionHowLoseDetail,
          NutritionGoal.gain => l10n.nutritionHowGainDetail,
        },
        kcal(target.kcal),
      ),
      if (pace != null) (l10n.nutritionHowPace, l10n.nutritionHowPaceDetail, l10n.nutritionPaceValue(pace)),
      (l10n.nutritionHowMacros, l10n.nutritionHowMacrosDetail, null),
    ];
    return AppBottomSheet(
      title: l10n.nutritionHow,
      child: Flexible(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.s16),
              ListCard(
                children: [
                  for (final (title, detail, value) in steps)
                    MergeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: AppSpacing.s12,
                              children: [
                                Text(title, style: AppTypography.bodyStrong.withColor(p.text)),
                                if (value != null) Text(value, style: AppTypography.bodyStrong.withColor(p.text)),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            Text(detail, style: AppTypography.caption.withColor(p.text2)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              Text(l10n.nutritionHowRounding, style: AppTypography.caption.withColor(p.text2)),
              const SizedBox(height: AppSpacing.s12),
              NutritionNote(l10n.nutritionEstimateNote, icon: AppIcons.info),
            ],
          ),
        ),
      ),
    );
  }
}
