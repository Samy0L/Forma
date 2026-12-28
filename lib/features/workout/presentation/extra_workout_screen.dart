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
import '../../telemetry/domain/telemetry_event.dart';
import '../../telemetry/presentation/telemetry_providers.dart';
import '../../today/presentation/today_l10n.dart';
import '../domain/extra_workout.dart';
import 'extra_workout_providers.dart';
import 'workout_history_controller.dart';

/// AntrenamentInPlus: grupele alese și de ce, starea celor 6 grupe din ultimele 3 zile, lista
/// exercițiilor, avertismentele, „Altă variantă” și „Începe”.
///
/// Sesiunea vine din [ExtraWorkoutPlanner], cu durata planului; intră în istoric, dar nu schimbă
/// programul.
class ExtraWorkoutScreen extends ConsumerStatefulWidget {
  const ExtraWorkoutScreen({super.key});

  @override
  ConsumerState<ExtraWorkoutScreen> createState() => _ExtraWorkoutScreenState();
}

class _ExtraWorkoutScreenState extends ConsumerState<ExtraWorkoutScreen> {
  int _variant = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final plan = ref.watch(savedWeeklyPlanProvider);
    if (plan == null) return const SizedBox.shrink();
    final history = ref.watch(workoutHistoryProvider);
    final now = ref.watch(clockProvider)();
    final today = dateOnly(now);
    final length = plan.input.sessionLength;
    final workout = ExtraWorkoutPlanner.plan(plan: plan, history: history, now: now, length: length, variant: _variant);
    final fatigue = MuscleFatigue.of(history, now);
    final exercises = workout.session.exercises;
    void another() => setState(() => _variant++);

    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: Row(
        children: [
          Expanded(
            child: SecondaryButton(label: l10n.extraOtherVariant, onPressed: another),
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: PrimaryButton.centered(
              label: l10n.extraStart,
              icon: AppIcons.play,
              onPressed: exercises.isEmpty ? null : () => _start(workout),
            ),
          ),
        ],
      ),
      children: [
        ScreenHeader(
          title: l10n.sessionExtra,
          trailing: AppIconButton(icon: AppIcons.refresh, semanticLabel: l10n.extraOtherVariant, onPressed: another),
        ),
        const SizedBox(height: AppSpacing.s16),
        Text(
          l10n
              .extraMeta(
                capitalize(DateFormat('EEEE d', l10n.localeName).format(today)),
                sessionLengthLabel(l10n, length),
                profileLabel(l10n, plan.input.profile),
              )
              .toUpperCase(),
          style: AppTypography.eyebrowSmall.withColor(p.text2),
        ),
        const SizedBox(height: AppSpacing.s4),
        Semantics(
          header: true,
          child: Text(_title(l10n, workout).toUpperCase(), style: AppTypography.displayWorkout.withColor(p.text)),
        ),
        const SizedBox(height: AppSpacing.s12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s14),
          decoration: BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.circular(AppRadii.cardLarge)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppIcon(AppIcons.star, size: 14, color: AppColors.volt, strokeWidth: 2.2),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: Text(
                      l10n.extraWhyTitle.toUpperCase(),
                      style: AppTypography.eyebrowSmall.withColor(AppColors.onDark3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s6),
              Text(
                _reason(l10n, workout, today),
                style: AppTypography.inter(size: 15, lineHeight: 21).withColor(AppColors.onDark),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s14),
        Text(l10n.extraMusclesTitle.toUpperCase(), style: AppTypography.eyebrowSmall.withColor(p.text2)),
        const SizedBox(height: AppSpacing.s8),
        _MuscleGrid(fatigue: fatigue, today: today),
        const SizedBox(height: AppSpacing.s14),
        ListCard(
          children: [
            if (workout.cardio case final cardio?)
              ListSummaryRow(
                icon: cardio.onBike ? AppIcons.bike : AppIcons.flame,
                title: l10n.extraCardio(l10n.minutesShort(cardio.minutes)),
                detail: cardio.onBike ? l10n.extraCardioBike : l10n.extraCardioWalk,
              ),
            for (var i = 0; i < exercises.length; i++)
              ListRow(
                leading: ListRowIndex((i + 1).toString().padLeft(2, '0')),
                title: exercises[i].exercise.name(l10n),
                trailing: ListRowValue(
                  value: doseLabel(l10n, exercises[i].prescription),
                  caption: plannedLoadCaption(l10n, exercises[i]),
                ),
                onTap: () => context.push(AppRoutes.exerciseOf(exercises[i].exercise.id)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        InlineNote(icon: AppIcons.info, text: _note(l10n, workout)),
      ],
    );
  }

  void _start(ExtraWorkout workout) {
    ref.read(pendingExtraWorkoutProvider.notifier).choose(workout.session);
    ref
        .read(telemetryProvider)
        .track(TelemetryEvent.extraWorkoutStarted(kind: workout.kind, warningShown: workout.warnings.isNotEmpty));
    context.push(AppRoutes.extraWorkoutStart);
  }

  /// „Spate și umeri”, „Corp întreg”, „Mobilitate și cardio ușor”.
  static String _title(AppLocalizations l10n, ExtraWorkout w) => switch (w.kind) {
    ExtraWorkoutKind.fullBody => l10n.extraTitleFullBody,
    ExtraWorkoutKind.recovery => l10n.extraTitleRecovery,
    ExtraWorkoutKind.focused => capitalize(_and(l10n, [for (final g in w.focus) g.label(l10n)])),
  };

  /// „Ai lucrat picioarele ieri și pieptul alaltăieri. Azi: spate și umeri.”
  static String _reason(AppLocalizations l10n, ExtraWorkout w, DateTime today) {
    switch (w.kind) {
      case ExtraWorkoutKind.fullBody:
        return l10n.extraWhyFullBody;
      case ExtraWorkoutKind.recovery:
        return l10n.extraWhyRecovery;
      case ExtraWorkoutKind.focused:
        final focus = _and(l10n, [for (final g in w.focus) g.label(l10n)]);
        if (w.recent.isEmpty) return l10n.extraWhyRested(focus);
        final byDay = <int, List<MuscleGroup>>{};
        for (final r in w.recent) {
          (byDay[r.daysAgo(today)] ??= []).add(r.group);
        }
        final worked = [
          for (final MapEntry(key: days, value: groups) in byDay.entries)
            l10n.extraWorkedOn(_and(l10n, [for (final g in groups) _definite(l10n, g)]), _when(l10n, days)),
        ];
        return l10n.extraWhyRecent(_and(l10n, worked), focus);
    }
  }

  /// Avertismentul (a 2-a / a 3-a zi la rând, peste 5 pe săptămână) și „Programul planificat
  /// nu se schimbă.”
  static String _note(AppLocalizations l10n, ExtraWorkout w) {
    final warning = w.warnings.contains(ExtraWorkoutWarning.overWeeklyLimit)
        ? l10n.extraOverWeekly('${ExtraWorkoutPlanner.maxWeeklyWorkouts}')
        : w.warnings.contains(ExtraWorkoutWarning.thirdDayInRow)
        ? l10n.extraThirdDay
        : w.trainedYesterday
        ? l10n.extraSecondDay
        : null;
    return warning == null ? l10n.extraScheduleUnchanged : '$warning ${l10n.extraScheduleUnchanged}';
  }

  /// „a”, „a și b”, „a, b și c”.
  static String _and(AppLocalizations l10n, List<String> items) {
    if (items.isEmpty) return '';
    if (items.length == 1) return items.single;
    return l10n.listAnd(items.sublist(0, items.length - 1).join(', '), items.last);
  }

  static String _when(AppLocalizations l10n, int daysAgo) => switch (daysAgo) {
    <= 0 => l10n.extraWhenToday,
    1 => l10n.extraWhenYesterday,
    _ => l10n.extraWhenTwoDaysAgo,
  };

  static String _definite(AppLocalizations l10n, MuscleGroup g) => switch (g) {
    MuscleGroup.legs => l10n.muscleGroupTheLegs,
    MuscleGroup.back => l10n.muscleGroupTheBack,
    MuscleGroup.chest => l10n.muscleGroupTheChest,
    MuscleGroup.shoulders => l10n.muscleGroupTheShoulders,
    MuscleGroup.arms => l10n.muscleGroupTheArms,
    MuscleGroup.abs => l10n.muscleGroupTheAbs,
  };
}

enum _MuscleState { rested, partial, tired }

/// Cele 6 grupe, câte două pe rând: odihnit / parțial / obosit, cu text (nu doar culoare).
class _MuscleGrid extends StatelessWidget {
  const _MuscleGrid({required this.fatigue, required this.today});

  final MuscleFatigue fatigue;
  final DateTime today;

  static const List<MuscleGroup> _order = [
    MuscleGroup.legs,
    MuscleGroup.back,
    MuscleGroup.chest,
    MuscleGroup.shoulders,
    MuscleGroup.arms,
    MuscleGroup.abs,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var row = 0; row < _order.length; row += 2) ...[
          if (row > 0) const SizedBox(height: AppSpacing.s6),
          Row(
            children: [
              Expanded(child: _tile(context, _order[row])),
              const SizedBox(width: AppSpacing.s6),
              Expanded(child: _tile(context, _order[row + 1])),
            ],
          ),
        ],
      ],
    );
  }

  Widget _tile(BuildContext context, MuscleGroup group) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final state = fatigue.isTired(group)
        ? _MuscleState.tired
        : (fatigue.score[group]! > 0 ? _MuscleState.partial : _MuscleState.rested);
    final last = fatigue.lastWorked[group];
    final label = switch (state) {
      _MuscleState.rested => l10n.extraRested,
      _MuscleState.partial => l10n.extraPartial,
      _MuscleState.tired =>
        last == null
            ? l10n.extraTired
            : l10n.extraTiredWhen(_ExtraWorkoutScreenState._when(l10n, daysBetween(dateOnly(last), today))),
    };
    final name = capitalize(group.label(l10n));
    return Semantics(
      container: true,
      label: l10n.extraMuscleLabel(name, label),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s6),
        decoration: BoxDecoration(
          color: state == _MuscleState.tired ? p.lineSoft : p.surface,
          borderRadius: AppRadii.circular(AppRadii.control),
          border: Border.all(color: p.line),
        ),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: switch (state) {
                  _MuscleState.rested => AppColors.volt,
                  _MuscleState.partial => AppColors.checkboxLine,
                  _MuscleState.tired => AppColors.transparent,
                },
                border: switch (state) {
                  _MuscleState.rested => Border.all(color: AppColors.ink),
                  _MuscleState.partial => null,
                  _MuscleState.tired => Border.all(color: p.text, width: 1.5),
                },
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            // Starea stă în dreapta; dacă nu încape lângă nume, trece pe rândul următor.
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.s4,
                children: [
                  Text(name, style: AppTypography.inter(size: 14, weight: 600).withColor(p.text)),
                  Text(label, style: AppTypography.inter(size: 12).withColor(p.text2)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
