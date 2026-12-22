import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/domain/week_schedule.dart';
import '../../plan/domain/weekday.dart';
import '../../plan/domain/weekly_plan.dart';
import '../../plan/presentation/plan_l10n.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../plan/presentation/schedule_controller.dart';
import '../../workout/presentation/workout_history_controller.dart';
import 'today_l10n.dart';
import 'today_providers.dart';

/// OptiuniSesiune: „Mută pe altă zi”, „Sari peste”, nota despre pauza din serie și intrarea
/// spre „Antrenament în plus”, pentru sesiunea [session] din ziua [on].
///
/// „Mută” și „Sari peste” apar doar dacă ziua se mai poate schimba (din săptămâna curentă, de azi
/// încolo, nefăcută); altfel foaia are doar nota și antrenamentul în plus.
Future<void> showSessionOptions(BuildContext context, {required PlannedSession session, required DateTime on}) =>
    showAppBottomSheet<void>(
      context: context,
      builder: (context) => SessionOptionsSheet(session: session, on: on),
    );

class SessionOptionsSheet extends ConsumerWidget {
  const SessionOptionsSheet({super.key, required this.session, required this.on});

  final PlannedSession session;
  final DateTime on;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final schedule = ref.watch(currentWeekScheduleProvider);
    final summary = ref.watch(todaySummaryProvider);
    final plan = ref.watch(savedWeeklyPlanProvider);
    final slot = schedule?.slotOn(on);
    final changeable = schedule != null && slot != null && identical(slot.session, session) && schedule.canChange(slot);
    final canMove = changeable && schedule.moveTargets(slot).isNotEmpty;
    final router = GoRouter.of(context);

    void close() => Navigator.of(context).pop();

    return AppBottomSheet(
      eyebrow: plan == null
          ? null
          : l10n.sessionOptionsMeta(Weekday.of(on).label(l10n), sessionLengthLabel(l10n, plan.input.sessionLength)),
      title: session.schedule.label(l10n),
      // Pe ecranele mici, cu textul mărit, foaia derulează.
      child: Flexible(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (changeable) ...[
                const SizedBox(height: AppSpacing.s16),
                if (canMove) ...[
                  _OptionRow(
                    icon: AppIcons.calendarMove,
                    highlighted: true,
                    title: l10n.sessionMoveTitle,
                    subtitle: l10n.sessionMoveSubtitle,
                    chevron: true,
                    onTap: () {
                      close();
                      router.push(AppRoutes.moveDayOf(slot.plannedOn));
                    },
                  ),
                  const SizedBox(height: AppSpacing.s8),
                ],
                _OptionRow(
                  icon: AppIcons.skip,
                  title: l10n.sessionSkipTitle,
                  subtitle: _skipEffect(context, ref, schedule, slot),
                  onTap: () async {
                    await ref.read(scheduleChangesProvider.notifier).skip(slot);
                    if (context.mounted) close();
                  },
                ),
              ],
              if (summary != null) ...[
                const SizedBox(height: AppSpacing.s14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s12),
                  decoration: BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.circular(AppRadii.button)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: AppIcon(AppIcons.flame, size: 16, color: AppColors.volt, strokeWidth: 2),
                      ),
                      const SizedBox(width: AppSpacing.s10),
                      Expanded(
                        child: Text(
                          _streakNote(l10n, summary.streakWeeks, summary.nextPauseFrom),
                          style: AppTypography.inter(size: 13, lineHeight: 18).withColor(AppColors.onDark),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s14),
              Container(
                padding: const EdgeInsets.only(top: AppSpacing.s14),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: p.line)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.sessionExtraPrompt,
                        style: AppTypography.inter(size: 14, lineHeight: 19).withColor(p.text2),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    SecondaryButton(
                      label: l10n.sessionExtra,
                      height: AppSizes.minTouchTarget,
                      onPressed: () {
                        close();
                        router.push(AppRoutes.extraWorkout);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// „Corp întreg B trece pe luni. Seria și progresia nu se pierd.”: unde ajunge sesiunea după
  /// „Sari peste” (sau că nu mai încape săptămâna asta).
  String _skipEffect(BuildContext context, WidgetRef ref, WeekSchedule schedule, ScheduleSlot slot) {
    final l10n = AppLocalizations.of(context);
    final plan = ref.read(savedWeeklyPlanProvider);
    final name = session.schedule.label(l10n);
    if (plan == null) return l10n.sessionSkipDropped(name);
    final after = WeekSchedule.of(
      plan: plan,
      changes: ref.read(scheduleChangesProvider).withSkip(slot.plannedOn),
      week: schedule.today,
      today: schedule.today,
      plannedDoneDays: ref.read(workoutHistoryProvider).plannedDoneDays,
    );
    for (final s in after.slots) {
      if (s.date.isAfter(slot.date) && identical(s.session, session)) {
        return l10n.sessionSkipMovesTo(name, DateFormat.EEEE(l10n.localeName).format(s.date));
      }
    }
    return l10n.sessionSkipDropped(name);
  }

  static String _streakNote(AppLocalizations l10n, int weeks, DateTime? nextPause) {
    if (nextPause != null) return l10n.sessionPauseUsedNote(l10n.streakWeeks(weeks), dayAndMonth(l10n, nextPause));
    if (weeks > 0) return l10n.sessionStreakNote(l10n.streakWeeks(weeks));
    return l10n.sessionPauseNote;
  }
}

/// Un rând din foaie: card alb, iconiță în pătrat 44 (`volt` la „Mută”), titlu 16/600 și efectul.
class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlighted = false,
    this.chevron = false,
  });

  final AppIconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlighted;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable.builder(
      onTap: onTap,
      semanticLabel: '$title. $subtitle',
      excludeChildSemantics: true,
      builder: (context, pressed) => Container(
        padding: const EdgeInsets.all(AppSpacing.s14),
        decoration: BoxDecoration(
          color: pressed ? p.pressedFill : p.surface,
          borderRadius: AppRadii.circular(AppRadii.card),
          border: Border.all(color: p.line),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: highlighted ? AppColors.volt : p.track,
                borderRadius: AppRadii.circular(AppRadii.control),
              ),
              child: AppIcon(icon, size: 22, color: AppColors.ink, strokeWidth: 1.9),
            ),
            const SizedBox(width: AppSpacing.s14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.inter(size: 16, weight: 600).withColor(p.text)),
                  const SizedBox(height: AppSpacing.s2),
                  Text(subtitle, style: AppTypography.inter(size: 13, lineHeight: 18).withColor(p.text2)),
                ],
              ),
            ),
            if (chevron) ...[
              const SizedBox(width: AppSpacing.s8),
              AppIcon(AppIcons.chevronRight, size: 18, color: p.text, strokeWidth: 2),
            ],
          ],
        ),
      ),
    );
  }
}
