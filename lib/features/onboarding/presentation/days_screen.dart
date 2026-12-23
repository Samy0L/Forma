import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/domain/split_planner.dart';
import '../../plan/domain/weekday.dart';
import '../../plan/domain/weekly_plan.dart';
import '../../plan/presentation/plan_l10n.dart';
import 'onboarding_controller.dart';

/// Alege zilele (Zile.dc.html), pasul 6 din 6: programul pe zile se reface la fiecare atingere.
class DaysScreen extends ConsumerWidget {
  const DaysScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final state = ref.watch(onboardingProvider);
    final days = state.days;
    final count = days.length;
    final schedule = SplitPlanner.schedule(days);
    final tip = SplitPlanner.tip(days, level: state.level);
    final minutes = l10n.minutesShort(state.sessionLength.minutes);

    return ScreenLayout(
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InlineNote(
            icon: AppIcons.calendar,
            text: l10n.daysPlanLength(WeeklyPlan.totalWeeks),
            style: InlineNoteStyle.meta,
          ),
          PrimaryButton(
            label: l10n.daysBuild,
            onPressed: count == 0 ? null : () => context.push(AppRoutes.onboardingPlan),
          ),
        ],
      ),
      children: [
        const OnboardingProgress(step: 5),
        const SizedBox(height: AppSpacing.s24),
        ScreenTitle(title: l10n.daysTitle, lead: l10n.daysLead),
        const SizedBox(height: AppSpacing.s20),
        DayToggleRow(
          selected: [for (final d in Weekday.values) days.contains(d)],
          onChanged: (i, _) => ref.read(onboardingProvider.notifier).toggleDay(Weekday.values[i]),
        ),
        const SizedBox(height: AppSpacing.s16),
        Semantics(
          liveRegion: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$count', style: AppTypography.numberCount.withColor(p.text)),
              const SizedBox(width: AppSpacing.s8),
              Text(l10n.daysPerWeek(count), style: AppTypography.bodyStrong.withColor(p.text)),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Text(
                  switch (SplitPlanner.splitKind(count)) {
                    final split? => split.label(l10n),
                    null => '',
                  },
                  textAlign: TextAlign.end,
                  style: AppTypography.inter(size: 14).withColor(p.text2),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 232),
          child: SingleChildScrollView(
            child: ListCard(
              children: [
                if (schedule.isEmpty) ListMessageRow(l10n.daysNone),
                for (final session in schedule)
                  ScheduleRow(label: session.day.label(l10n), title: session.label(l10n), trailing: minutes),
              ],
            ),
          ),
        ),
        if (tip != null) ...[
          const SizedBox(height: AppSpacing.s10),
          InlineNote(
            icon: AppIcons.alert,
            style: InlineNoteStyle.body,
            text: switch (tip) {
              DaysTip.tooManyForBeginner => l10n.daysTipTooMany,
              DaysTip.consecutiveDays => l10n.daysTipConsecutive,
            },
          ),
        ],
      ],
    );
  }
}
