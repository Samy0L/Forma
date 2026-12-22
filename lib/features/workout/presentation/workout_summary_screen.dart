import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/presentation/plan_l10n.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../plan/presentation/schedule_controller.dart';
import '../../today/presentation/today_l10n.dart';
import '../domain/workout_summary.dart';
import 'record_row.dart';
import 'workout_history_controller.dart';

/// Rezumatul de la finalul antrenamentului ghidat, compus din elementele ecranelor din design:
/// titlul mare, banda de statistici din Progres (durată, serii, volum), recordurile noi ca lista
/// de recorduri din Progres și antrenamentul următor ca rândurile de program din Zile.
///
/// La finalul antrenamentului, „Gata” și gestul de întoarcere duc la Azi (nu înapoi în
/// antrenamentul terminat). Deschis din calendarul Progres ([fromProgress]), revine acolo și
/// nu mai arată antrenamentul următor.
class WorkoutSummaryScreen extends ConsumerWidget {
  const WorkoutSummaryScreen({super.key, required this.workoutId, this.fromProgress = false});

  final String workoutId;
  final bool fromProgress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(workoutHistoryProvider);
    final saved = ref.watch(savedPlanProvider);
    final plan = ref.watch(savedWeeklyPlanProvider);
    final log = history.byId(workoutId);
    // Routerul duce la Azi un antrenament necunoscut sau încă deschis.
    if (log == null || log.isOpen || saved == null || plan == null) return const SizedBox.shrink();

    final today = dateOnly(ref.read(clockProvider)());
    final summary = WorkoutSummary.of(
      log: log,
      history: history,
      plan: plan,
      today: today,
      changes: ref.watch(scheduleChangesProvider),
    );
    final p = context.palette;
    final next = fromProgress ? null : summary.next;
    void done() => fromProgress ? context.pop() : context.go(AppRoutes.today);

    return PopScope(
      canPop: fromProgress,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) done();
      },
      child: ScreenLayout(
        horizontalPadding: AppSpacing.pageTabs,
        footer: PrimaryButton(label: l10n.actionDone, onPressed: done),
        children: [
          SectionLabel(l10n.summaryEyebrow(log.session.label(l10n), longDate(l10n, log.startedAt))),
          const SizedBox(height: AppSpacing.s8),
          Semantics(
            header: true,
            child: Text(l10n.summaryTitle.toUpperCase(), style: AppTypography.displayToday.withColor(p.text)),
          ),
          const SizedBox(height: AppSpacing.s16),
          StatStrip(
            children: [
              StatBlock(
                value: '${summary.minutes}',
                suffix: l10n.summaryMinutesSuffix,
                caption: l10n.summaryDuration,
              ),
              StatBlock(value: '${summary.sets}', caption: l10n.summarySets),
              StatBlock(
                value: NumberFormat.decimalPattern(l10n.localeName).format(summary.volumeKg.round()),
                suffix: l10n.summaryKgSuffix,
                caption: l10n.summaryVolume,
              ),
            ],
          ),
          if (summary.records.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s16),
            _SectionTitle(l10n.summaryRecords),
            const SizedBox(height: AppSpacing.s8),
            ListCard(
              children: [
                for (final r in summary.records)
                  RecordRow(
                    record: r,
                    title: r.exercise.shortName(l10n),
                    subtitle: l10n.summaryRecordBefore(recordValue(l10n, r.exercise, r.previousWeightKg, r.previousAmount)),
                  ),
              ],
            ),
          ],
          if (next != null) ...[
            const SizedBox(height: AppSpacing.s16),
            _SectionTitle(l10n.summaryNext),
            const SizedBox(height: AppSpacing.s8),
            ListCard(
              children: [
                ScheduleRow(
                  label: whenLabel(l10n, today, next.on),
                  title: next.session.schedule.label(l10n),
                  trailing: sessionLengthLabel(l10n, saved.input.sessionLength),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// „Recorduri noi”, „Următorul antrenament”: 15/600, ca „Recorduri personale” din Progres.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(text, style: AppTypography.bodyStrong.withColor(context.palette.text)),
    );
  }
}
