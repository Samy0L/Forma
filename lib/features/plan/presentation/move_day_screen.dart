import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../calendar/domain/free_days.dart';
import '../../calendar/presentation/calendar_controller.dart';
import '../../today/presentation/today_l10n.dart';
import '../../workout/presentation/workout_history_controller.dart';
import '../domain/week_schedule.dart';
import '../domain/weekday.dart';
import 'plan_l10n.dart';
import 'saved_plan_controller.dart';
import 'schedule_controller.dart';

/// Orele ocupate din zilele rămase ale săptămânii; `null` dacă „Sugerează zile libere” e oprit
/// sau calendarul nu poate fi citit.
final moveAvailabilityProvider = FutureProvider.autoDispose<Map<DateTime, DayAvailability>?>(
  (ref) => ref.read(calendarProvider.notifier).availabilityThisWeek(),
);

/// MutaZi: banda săptămânii, ziua de acum și zilele libere (cu orele ocupate din calendar, dacă
/// e pornită citirea lor), ce se schimbă în program și „Mută pe sâmbătă” / „Rămâne azi”.
///
/// [plannedOn] e ziua din plan a sesiunii (cheia mutărilor). Dacă ziua nu se mai poate muta
/// (ex. antrenamentul a fost făcut între timp), ecranul se închide.
class MoveDayScreen extends ConsumerStatefulWidget {
  const MoveDayScreen({super.key, required this.plannedOn});

  final DateTime plannedOn;

  @override
  ConsumerState<MoveDayScreen> createState() => _MoveDayScreenState();
}

class _MoveDayScreenState extends ConsumerState<MoveDayScreen> {
  DateTime? _selected;
  bool _saving = false;
  bool _leaving = false;

  void _leave() {
    if (_leaving) return;
    _leaving = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.today);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final schedule = ref.watch(currentWeekScheduleProvider);
    final plan = ref.watch(savedWeeklyPlanProvider);
    final slot = schedule?.slots.where((s) => s.plannedOn == dateOnly(widget.plannedOn)).firstOrNull;
    if (schedule == null || plan == null || slot == null || slot.session == null || !schedule.canChange(slot)) {
      if (!_saving) _leave();
      return const SizedBox.shrink();
    }
    final session = slot.session!;
    final availability = ref.watch(moveAvailabilityProvider).value;
    final options = MoveSuggestions.of(schedule: schedule, slot: slot, availability: availability);
    final recommended = options.where((o) => o.recommended).firstOrNull;
    final selected = options.any((o) => o.date == _selected) ? _selected! : (recommended?.date ?? slot.date);
    final locale = l10n.localeName;
    String weekday(DateTime d) => DateFormat.EEEE(locale).format(d);
    final name = session.schedule.label(l10n);
    final length = sessionLengthLabel(l10n, plan.input.sessionLength);
    final today = schedule.today;

    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _preview(l10n, schedule, slot, selected),
            style: AppTypography.inter(size: 13, lineHeight: 18).withColor(p.text2),
          ),
          const SizedBox(height: AppSpacing.s10),
          PrimaryButton.centered(
            label: selected == slot.date
                ? (slot.date == today ? l10n.moveStaysToday : l10n.moveStaysOn(weekday(slot.date)))
                : l10n.moveTo(weekday(selected)),
            onPressed: _saving ? null : () => _confirm(slot, selected),
          ),
        ],
      ),
      children: [
        ScreenHeader(title: l10n.moveHeader),
        const SizedBox(height: AppSpacing.s20),
        Semantics(
          header: true,
          child: Text(l10n.moveTitle.toUpperCase(), style: AppTypography.displayTab.withColor(p.text)),
        ),
        const SizedBox(height: AppSpacing.s6),
        Text(
          slot.date == today ? l10n.moveSubtitleToday(name, length) : l10n.moveSubtitle(name, length),
          style: AppTypography.inter(size: 15, lineHeight: 22).withColor(p.text2),
        ),
        const SizedBox(height: AppSpacing.s16),
        _WeekStrip(
          monday: schedule.monday,
          today: today,
          selected: selected,
          done: ref.watch(workoutHistoryProvider).doneDays,
        ),
        const SizedBox(height: AppSpacing.s14),
        Semantics(
          container: true,
          explicitChildNodes: true,
          label: l10n.moveDaysLabel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, option) in options.indexed) ...[
                if (i > 0) const SizedBox(height: AppSpacing.s8),
                _DayOption(
                  title: option.date == today
                      ? l10n.moveDayToday(DateFormat('EEEE d', locale).format(option.date))
                      : capitalize(DateFormat('EEEE d', locale).format(option.date)),
                  status: _status(l10n, option),
                  dot: _dot(option),
                  recommended: option.recommended,
                  selected: option.date == selected,
                  onTap: () => setState(() => _selected = option.date),
                ),
              ],
            ],
          ),
        ),
        if (availability != null) ...[
          const SizedBox(height: AppSpacing.s12),
          InlineNote(icon: AppIcons.calendar, text: l10n.moveCalendarNote),
        ],
      ],
    );
  }

  Future<void> _confirm(ScheduleSlot slot, DateTime selected) async {
    if (selected != slot.date) {
      setState(() => _saving = true);
      await ref.read(scheduleChangesProvider.notifier).move(slot, selected);
    }
    if (!mounted) return;
    _leave();
  }

  /// „După mutare: Corp întreg B sâmbătă, apoi Corp întreg A luni. Evenimentul din calendar se
  /// actualizează.” Ordinea sesiunilor se păstrează, deci după mutare ziua aleasă poate primi
  /// altă sesiune decât cea mutată.
  String _preview(AppLocalizations l10n, WeekSchedule schedule, ScheduleSlot slot, DateTime selected) {
    if (selected == slot.date) return l10n.moveUnchanged;
    final plan = ref.read(savedWeeklyPlanProvider)!;
    final after = WeekSchedule.of(
      plan: plan,
      changes: ref.read(scheduleChangesProvider).withMove(slot.plannedOn, selected),
      week: schedule.today,
      today: schedule.today,
      plannedDoneDays: ref.read(workoutHistoryProvider).plannedDoneDays,
    );
    final locale = l10n.localeName;
    String weekday(DateTime d) => DateFormat.EEEE(locale).format(d);
    final moved = after.slotOn(selected)?.session ?? slot.session!;
    final next = after.nextPlanned(from: WeekSchedule.addDays(selected, 1));
    final text = next?.session == null
        ? l10n.movePreviewLast(moved.schedule.label(l10n), weekday(selected))
        : l10n.movePreview(
            moved.schedule.label(l10n),
            weekday(selected),
            next!.session!.schedule.label(l10n),
            weekday(next.date),
          );
    return ref.read(calendarProvider).settings.enabled ? '$text ${l10n.moveCalendarUpdates}' : text;
  }

  /// „Ziua planificată · liber la 18:00”, „Liber toată după-amiaza”, „Ocupat 17:30–19:00 · liber
  /// dimineața”; fără orele ocupate: „Ziua planificată” / „Zi fără antrenament”.
  String _status(AppLocalizations l10n, MoveOption option) {
    final free = option.availability == null ? null : _availability(l10n, option.availability!);
    if (option.isPlannedDay) return free == null ? l10n.movePlannedDay : l10n.moveStatusPair(l10n.movePlannedDay, free);
    return free == null ? l10n.moveNoWorkoutDay : capitalize(free);
  }

  static String _availability(AppLocalizations l10n, DayAvailability a) {
    final time = DateFormat.Hm(l10n.localeName);
    final conflicts = a.conflicts;
    if (conflicts.isNotEmpty) {
      final busy = l10n.moveBusy('${time.format(conflicts.first.start)}–${time.format(conflicts.last.end)}');
      final part = DayPart.values.where(a.freeParts.contains).firstOrNull;
      return part == null ? busy : l10n.moveStatusPair(busy, _freeIn(l10n, part));
    }
    if (a.freeAllDay) return l10n.moveFreeAllDay;
    final hour = a.workout.start.hour;
    final part = DayPart.values.where((p) => hour >= p.fromHour && hour < p.toHour).firstOrNull;
    if (part != null && a.freeParts.contains(part)) {
      return switch (part) {
        DayPart.morning => l10n.moveFreeWholeMorning,
        DayPart.afternoon => l10n.moveFreeWholeAfternoon,
        DayPart.evening => l10n.moveFreeWholeEvening,
      };
    }
    return l10n.moveFreeAt(time.format(a.workout.start));
  }

  static String _freeIn(AppLocalizations l10n, DayPart part) => switch (part) {
    DayPart.morning => l10n.moveFreeMorning,
    DayPart.afternoon => l10n.moveFreeAfternoon,
    DayPart.evening => l10n.moveFreeEvening,
  };

  static _StatusDot _dot(MoveOption option) {
    if (option.isPlannedDay) return _StatusDot.planned;
    final a = option.availability;
    if (a == null) return _StatusDot.unknown;
    return a.freeAtWorkoutTime ? _StatusDot.free : _StatusDot.busy;
  }
}

enum _StatusDot { planned, free, busy, unknown }

/// Lu … Du (doar vizual): zilele trecute estompate, cele cu antrenament pe fundal `track`,
/// ziua aleasă pe negru.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.monday, required this.today, required this.selected, required this.done});

  final DateTime monday;
  final DateTime today;
  final DateTime selected;
  final Set<DateTime> done;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < 7; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.s4),
            Expanded(
              child: Builder(
                builder: (context) {
                  final day = WeekSchedule.addDays(monday, i);
                  final isSelected = day == selected;
                  final past = day.isBefore(today);
                  final color = isSelected ? AppColors.onDark : (past ? p.text3 : p.text);
                  return Container(
                    constraints: const BoxConstraints(minHeight: 52),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? p.text : (done.contains(day) ? p.track : null),
                      borderRadius: AppRadii.circular(AppRadii.innerLarge),
                      border: Border.all(color: isSelected ? p.text : p.line, width: isSelected ? 2 : 1),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(Weekday.of(day).short(l10n), style: AppTypography.microStrong.withColor(color)),
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          '${day.day}',
                          style: AppTypography.archivo(size: 15, weight: 800, width: 80).withColor(color),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// O zi din listă: bulina radio, ziua, „RECOMANDAT” și starea din calendar.
class _DayOption extends StatelessWidget {
  const _DayOption({
    required this.title,
    required this.status,
    required this.dot,
    required this.recommended,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String status;
  final _StatusDot dot;
  final bool recommended;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Pressable.builder(
      onTap: onTap,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      semanticLabel: [title, if (recommended) l10n.moveRecommended, status].join(', '),
      excludeChildSemantics: true,
      builder: (context, pressed) => Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s12),
        decoration: BoxDecoration(
          color: pressed ? p.pressedFill : p.surface,
          borderRadius: AppRadii.circular(AppRadii.card),
          border: Border.all(color: selected ? p.text : p.line, width: selected ? 2 : 1),
        ),
        child: Row(
          children: [
            RadioDot(selected: selected),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.s8,
                    runSpacing: AppSpacing.s4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(title, style: AppTypography.inter(size: 16, weight: 600).withColor(p.text)),
                      if (recommended) AppTag(label: l10n.moveRecommended.toUpperCase(), size: AppTagSize.sm),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: switch (dot) {
                            _StatusDot.planned => p.text,
                            _StatusDot.free => AppColors.volt,
                            _StatusDot.busy => AppColors.transparent,
                            _StatusDot.unknown => p.track,
                          },
                          border: switch (dot) {
                            _StatusDot.free => Border.all(color: AppColors.ink),
                            _StatusDot.busy => Border.all(color: p.text2, width: 1.5),
                            _ => null,
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s6),
                      Expanded(child: Text(status, style: AppTypography.inter(size: 13).withColor(p.text2))),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
