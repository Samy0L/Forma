import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/domain/exercise.dart';
import '../../plan/domain/start_weight.dart';
import '../../plan/presentation/plan_l10n.dart';
import '../domain/onboarding_answers.dart';
import 'onboarding_controller.dart';

/// Forța de start (Forta.dc.html), pasul 5 din 6: greutatea și repetările actuale pe
/// exercițiile principale, din care se calculează greutatea de start (DESIGN.md §5).
class StrengthScreen extends ConsumerWidget {
  const StrengthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lifts = ref.watch(keyLiftsProvider);
    final entries = ref.watch(strengthEntriesProvider);
    final goal = ref.watch(onboardingProvider.select((s) => s.goal));
    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: PrimaryButton(label: l10n.actionContinue, onPressed: () => context.push(AppRoutes.days)),
      children: [
        const OnboardingProgress(step: 4),
        const SizedBox(height: AppSpacing.s22),
        ScreenTitle(title: l10n.strengthTitle, lead: l10n.strengthLead),
        const SizedBox(height: AppSpacing.s14),
        for (final lift in lifts) ...[
          if (lift != lifts.first) const SizedBox(height: AppSpacing.s8),
          _StrengthCard(exercise: lift, entry: entries[lift.id]!, goal: goal),
        ],
        const SizedBox(height: AppSpacing.s12),
        InlineNote(icon: AppIcons.info, text: l10n.strengthNote),
      ],
    );
  }
}

class _StrengthCard extends ConsumerWidget {
  const _StrengthCard({required this.exercise, required this.entry, required this.goal});

  final Exercise exercise;
  final StrengthEntry entry;
  final Goal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final notifier = ref.read(onboardingProvider.notifier);
    final equipment = ref.watch(onboardingProvider).confirmedEquipment;
    final step = exercise.load.stepKg!;
    final name = exercise.id.shortName(l10n);
    final perHand = exercise.load == LoadKind.dumbbellPair;
    String kg(double value) => perHand ? l10n.weightKgPerHand(value) : l10n.weightKg(value);
    void update(StrengthEntry next) => notifier.setStrength(exercise.id, next);

    final prescription = exercise.prescription.forGoal(goal);
    final reps = switch (prescription.dose) {
      RepsDose(:final reps) => reps,
      HoldDose() => entry.reps,
    };
    final start = StartWeight.start(weightKg: entry.weightKg, reps: entry.reps, stepKg: step);

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppTypography.bodyStrong.withColor(p.text)),
                    const SizedBox(height: 1),
                    Text(exercise.strengthGearLabel(l10n, equipment), style: AppTypography.micro.withColor(p.text3)),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Semantics(
                label: name,
                child: AppChip(
                  label: l10n.unknownYet,
                  size: AppChipSize.small,
                  role: AppChipRole.toggle,
                  selected: entry.unknown,
                  onTap: () => update(entry.copyWith(unknown: !entry.unknown)),
                ),
              ),
            ],
          ),
          if (!entry.unknown) ...[
            // 10 în design; chip-ul de 32 are zona de atingere de 44, deci 6 sunt deja deasupra.
            const SizedBox(height: AppSpacing.s10 - 6),
            Row(
              children: [
                Expanded(
                  child: AppStepper.inline(
                    valueText: kg(entry.weightKg),
                    decrementLabel: l10n.weightDecreaseFor(name),
                    incrementLabel: l10n.weightIncreaseFor(name),
                    onDecrement: entry.weightKg <= 0
                        ? null
                        : () => update(entry.copyWith(weightKg: StartWeight.decrement(entry.weightKg, step))),
                    onIncrement: () => update(entry.copyWith(weightKg: entry.weightKg + step)),
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: AppStepper.inline(
                    valueText: l10n.repsShort(entry.reps),
                    decrementLabel: l10n.repsDecreaseFor(name),
                    incrementLabel: l10n.repsIncreaseFor(name),
                    onDecrement: entry.reps <= StartWeight.minReps
                        ? null
                        : () => update(entry.copyWith(reps: entry.reps - 1)),
                    onIncrement: entry.reps >= StartWeight.maxReps
                        ? null
                        : () => update(entry.copyWith(reps: entry.reps + 1)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s10),
            ResultLine(
              strong: l10n.strengthStart(prescription.sets, reps, kg(start)),
              rest: l10n.strengthMax(StartWeight.displayedMax(entry.weightKg, entry.reps)),
            ),
          ] else ...[
            const SizedBox(height: AppSpacing.s10 - 6),
            ResultLine(positive: false, strong: l10n.strengthTestSet, rest: l10n.strengthTestSetRest),
          ],
        ],
      ),
    );
  }
}
