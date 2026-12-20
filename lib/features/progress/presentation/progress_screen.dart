import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../photos/presentation/photo_providers.dart';
import '../../plan/presentation/plan_l10n.dart';
import '../../workout/domain/personal_records.dart';
import '../../workout/presentation/record_row.dart';
import 'progress_calendar.dart';
import 'progress_l10n.dart';
import 'progress_providers.dart';

/// Progres (Progres.dc.html): statisticile lunii, calendarul, ultimele 3 recorduri personale
/// și „Compară pozele”.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  /// Câte recorduri se văd pe ecran; restul sunt în „Toate”.
  static const int visibleRecords = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(progressSummaryProvider);
    // Fără plan, routerul duce la Bun venit.
    if (summary == null) return const SizedBox.shrink();

    final records = summary.records;
    // Pe ecranele foarte înguste, calendarul intră în marginea paginii (coloane de 44);
    // restul ecranului păstrează marginea de 20.
    final margin = ProgressCalendar.marginFor(MediaQuery.sizeOf(context).width);
    Widget page(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.pageTabs - margin),
      child: child,
    );
    return ScreenLayout(
      horizontalPadding: margin,
      children: [
        page(_Header(month: monthTitle(l10n, summary.month))),
        const SizedBox(height: AppSpacing.s16),
        page(
          StatStrip(
            children: [
              StatBlock(value: '${summary.workouts}', caption: l10n.progressWorkouts(summary.workouts)),
              StatBlock(
                value: '${summary.streakWeeks}',
                suffix: l10n.progressWeeksSuffix,
                caption: l10n.progressStreak,
              ),
              StatBlock(value: '${summary.newRecords}', caption: l10n.progressNewRecords(summary.newRecords)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s14),
        ProgressCalendar(
          summary: summary,
          onMonthChanged: ref.read(progressMonthProvider.notifier).show,
          onOpenWorkout: (id) => context.push(AppRoutes.workoutSummaryOf(id, fromProgress: true)),
        ),
        // 16 în design până la rândul de 32; rândul are aici 44 (zona de atingere a „Toate”).
        const SizedBox(height: AppSpacing.s16 - _RecordsHeader.extra),
        page(_RecordsHeader(onAll: records.isEmpty ? null : () => context.push(AppRoutes.progressRecords))),
        const SizedBox(height: AppSpacing.s8 - _RecordsHeader.extra),
        page(
          ListCard(
            children: records.isEmpty
                ? [ListMessageRow(l10n.progressNoRecords)]
                : [for (final r in records.take(visibleRecords)) progressRecordRow(l10n, r)],
          ),
        ),
        const SizedBox(height: AppSpacing.s12),
        page(
          _ComparePhotosCard(
            subtitle: comparePhotosSubtitle(l10n, ref.watch(photoSessionDaysProvider)),
            onTap: () => context.push(AppRoutes.comparator),
          ),
        ),
      ],
    );
  }
}

/// Un record cu numele întreg și data: „Presă piept la aparat · Luni, 14 dec.”.
RecordRow progressRecordRow(AppLocalizations l10n, PersonalRecord record) =>
    RecordRow(record: record, title: record.exercise.name(l10n), subtitle: recordDate(l10n, record.on));

/// „PROGRES” și luna din calendar („Decembrie 2026”), aliniate jos.
class _Header extends StatelessWidget {
  const _Header({required this.month});

  final String month;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(l10n.tabProgress.toUpperCase(), style: AppTypography.displayScreen.withColor(p.text)),
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        // Se schimbă cu săgețile din calendar: cititorul de ecran anunță luna nouă.
        Semantics(liveRegion: true, child: Text(month, style: AppTypography.inter(size: 14).withColor(p.text2))),
      ],
    );
  }
}

/// „Recorduri personale” și linkul subliniat „Toate”.
class _RecordsHeader extends StatelessWidget {
  const _RecordsHeader({required this.onAll});

  final VoidCallback? onAll;

  /// Cât e rândul mai înalt decât în design (32), de fiecare parte: zona de atingere are 44.
  static const double extra = (AppSizes.minTouchTarget - 32) / 2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(l10n.progressRecordsTitle, style: AppTypography.bodyStrong.withColor(p.text)),
            ),
          ),
          if (onAll != null) ...[
            const SizedBox(width: AppSpacing.s12),
            _UnderlinedLink(label: l10n.progressRecordsAll, onPressed: onAll!),
          ],
        ],
      ),
    );
  }
}

/// Text 14/600 subliniat (în design: `text-underline-offset: 3px`). Flutter nu poate muta
/// sublinierea, așa că linia de 1 px e conturul de jos al rândului de text, la ~3 px sub bază.
class _UnderlinedLink extends StatelessWidget {
  const _UnderlinedLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Zona de atingere are cel puțin 44 de lățime; textul rămâne lipit de marginea din dreapta.
    return Pressable(
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: AppSizes.minTouchTarget),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          widthFactor: 1,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: p.text)),
            ),
            child: Text(label, style: AppTypography.label.withColor(p.text)),
          ),
        ),
      ),
    );
  }
}

/// Cardul închis „Compară pozele”: iconița `volt`, titlul, lunile și săgeata.
class _ComparePhotosCard extends StatelessWidget {
  const _ComparePhotosCard({required this.subtitle, required this.onTap});

  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Pressable(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s10),
        decoration: BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.circular(AppRadii.card)),
        child: Row(
          children: [
            const AppIcon(AppIcons.compare, size: 22, color: AppColors.volt),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.progressComparePhotos, style: AppTypography.bodyStrong.withColor(AppColors.onDark)),
                  Text(subtitle, style: AppTypography.inter(size: 13).withColor(AppColors.onDark3)),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            const AppIcon(AppIcons.chevronRight, size: 18, color: AppColors.onDark, strokeWidth: 2),
          ],
        ),
      ),
    );
  }
}
