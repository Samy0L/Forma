import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/presentation/account_widgets.dart';
import '../../plan/domain/week_schedule.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../plan/presentation/schedule_controller.dart';
import '../../today/presentation/today_l10n.dart';
import 'calendar_controller.dart';

/// PermisiuneCalendar: ecranul închis de dinaintea dialogului sistemului (ce adăugăm, ce mutăm
/// sau ștergem, ce nu citim). „Continuă” întoarce `true`; „Nu acum” și X întorc `false`.
class CalendarPermissionScreen extends ConsumerWidget {
  const CalendarPermissionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final title = l10n.calendarEventTitle;
    return AppPaletteScope.dark(
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Builder(
          builder: (context) {
            final p = context.palette;
            final text = AppTypography.inter(size: 15, lineHeight: 21).withColor(p.text);
            return ColoredBox(
              color: p.background,
              child: ScreenLayout(
                footer: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.calendarPermissionNote,
                      style: AppTypography.inter(size: 13, lineHeight: 18).withColor(p.text3),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    PrimaryButton.centered(label: l10n.actionContinue, onPressed: () => context.pop(true)),
                    const SizedBox(height: AppSpacing.s4),
                    GhostLink(label: l10n.calendarPermissionLater, onPressed: () => context.pop(false)),
                  ],
                ),
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppIconButton(
                      icon: AppIcons.close,
                      semanticLabel: l10n.actionClose,
                      onPressed: () => context.pop(false),
                    ),
                  ),
                  const SizedBox(height: 36),
                  const Align(alignment: AlignmentDirectional.centerStart, child: _WeekPreview()),
                  const SizedBox(height: 28),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.calendarPermissionTitle.toUpperCase(),
                      style: AppTypography.displayConfirm.withColor(p.text),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s18),
                  _Point(
                    child: Text.rich(
                      TextSpan(
                        children: templateSpans(l10n.calendarPermissionAdd('{title}'), {
                          'title': TextSpan(
                            text: '„$title”',
                            style: text.copyWith(fontWeight: FontWeight.w600),
                          ),
                        }),
                      ),
                      style: text,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s14),
                  _Point(child: Text(l10n.calendarPermissionUpdate, style: text)),
                  const SizedBox(height: AppSpacing.s14),
                  _Point(child: Text(l10n.calendarPermissionRead, style: text)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: AppIcon(AppIcons.check, size: 20, color: AppColors.volt, strokeWidth: 2.4),
        ),
        const SizedBox(width: AppSpacing.s12),
        Expanded(child: child),
      ],
    );
  }
}

/// Cardul de sus (doar vizual): săptămâna curentă cu zilele de antrenament și evenimentul
/// „Forma · Antrenament” al următoarei sesiuni.
class _WeekPreview extends ConsumerWidget {
  const _WeekPreview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final today = dateOnly(ref.watch(clockProvider)());
    final schedule = ref.watch(currentWeekScheduleProvider);
    final monday = WeekSchedule.mondayOf(today);
    final training = {
      for (final s in schedule?.slots ?? const <ScheduleSlot>[])
        if (s.session != null) s.date,
    };
    final next = schedule?.nextPlanned();
    final settings = ref.watch(calendarProvider).settings;
    final plan = ref.watch(savedWeeklyPlanProvider);
    final locale = l10n.localeName;
    final time = DateFormat.Hm(locale);
    final eventDay = next?.date ?? today;
    final start = eventDay.add(Duration(minutes: settings.startMinutes));
    final end = start.add(Duration(minutes: plan?.input.sessionLength.minutes ?? 45));
    final week =
        ((daysBetween(DateTime(monday.year, 1, 1), monday) + DateTime(monday.year, 1, 1).weekday - 1) ~/ 7) + 1;
    return ExcludeSemantics(
      child: Container(
        width: 240,
        padding: const EdgeInsets.all(AppSpacing.s14),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: AppRadii.circular(AppRadii.cardLarge),
          border: Border.all(color: p.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    DateFormat.MMMM(locale).format(monday).toUpperCase(),
                    style: AppTypography.eyebrowSmall.withColor(p.text3),
                  ),
                ),
                Text(
                  l10n.calendarPermissionWeek('$week').toUpperCase(),
                  style: AppTypography.eyebrowSmall.withColor(p.text3),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s10),
            Row(
              children: [
                for (var i = 0; i < 7; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.s4),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final day = WeekSchedule.addDays(monday, i);
                        final on = training.contains(day);
                        return Container(
                          height: 28,
                          alignment: Alignment.center,
                          decoration: on
                              ? BoxDecoration(color: AppColors.volt, borderRadius: AppRadii.circular(AppRadii.checkbox))
                              : null,
                          child: Text(
                            '${day.day}',
                            style: AppTypography.archivo(
                              size: 13,
                              weight: on ? 800 : 400,
                              width: 85,
                            ).withColor(on ? AppColors.ink : p.text3),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.s10),
            Row(
              children: [
                Container(
                  width: 4,
                  height: 30,
                  decoration: BoxDecoration(color: AppColors.volt, borderRadius: AppRadii.circular(2)),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.calendarEventTitle,
                        style: AppTypography.inter(size: 13, weight: 600).withColor(p.text),
                      ),
                      Text(
                        l10n.calendarPreviewWhen(
                          capitalize(DateFormat.EEEE(locale).format(eventDay)),
                          time.format(start),
                          time.format(end),
                        ),
                        style: AppTypography.inter(size: 13).withColor(p.text3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
