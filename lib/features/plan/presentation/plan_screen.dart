import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/device/notification_permission.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/domain/equipment.dart';
import '../../onboarding/presentation/onboarding_controller.dart';
import '../../onboarding/presentation/onboarding_l10n.dart';
import '../../photos/domain/photo_schedule.dart';
import '../../photos/presentation/photo_providers.dart';
import '../../photos/presentation/reminder_widgets.dart';
import '../../telemetry/domain/telemetry_event.dart';
import '../../telemetry/presentation/telemetry_providers.dart';
import '../../today/presentation/session_options_sheet.dart';
import '../domain/exercise.dart';
import '../domain/exercise_catalog.dart';
import '../domain/saved_plan.dart';
import '../domain/week_schedule.dart';
import '../domain/weekday.dart';
import '../domain/warmup.dart';
import '../domain/weekly_plan.dart';
import 'plan_l10n.dart';
import 'saved_plan_controller.dart';
import 'schedule_controller.dart';
import '../../onboarding/domain/plan_redo.dart';

/// De unde e deschis Plan.
enum PlanScreenMode {
  /// Ultimul pas din onboarding: planul generat din răspunsuri, „Generează alt plan”
  /// și „Salvează și începe”.
  onboarding,

  /// Tabul Plan: planul salvat, fără „Înapoi” și fără acțiuni de onboarding.
  tab,
}

/// Planul generat (Plan.dc.html).
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key, this.mode = PlanScreenMode.onboarding});

  final PlanScreenMode mode;

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  int _day = 0;
  bool _saving = false;

  /// Pozele de start se pregătesc și se criptează (poate dura o secundă-două).
  bool _savingPhotos = false;

  bool get _onboarding => widget.mode == PlanScreenMode.onboarding;

  Future<void> _save() async {
    final answers = ref.read(onboardingProvider);
    setState(() {
      _saving = true;
      _savingPhotos = answers.photos.isNotEmpty;
    });
    final now = ref.read(clockProvider)();
    final previous = ref.read(savedPlanProvider);
    final firstPlan = previous == null;
    // „Refă planul”: planul vechi se încheie abia acum, iar pozele și setările lor rămân.
    if (answers.redo && previous != null) {
      await ref
          .read(savedPlanProvider.notifier)
          .save(
            PlanRedo.next(
              previous: previous,
              input: ref.read(planInputProvider),
              variant: answers.planVariant,
              today: now,
              retired: ExerciseCatalog.retired,
            ),
          );
      await ref.read(scheduleChangesProvider.notifier).startNewPlan();
      _trackPlanCreated(firstPlan: false);
      ref.invalidate(onboardingProvider);
      if (!mounted) return;
      setState(() => _saving = _savingPhotos = false);
      context.go(AppRoutes.today);
      return;
    }
    if (answers.photos.isNotEmpty) {
      // Micșorate, fără EXIF și criptate pe disc; din memorie dispar.
      final saved = await ref.read(photoLibraryProvider.notifier).importAll(answers.photos, now);
      if (!saved) ref.read(photoSaveNoticeProvider).raise();
      ref.read(onboardingProvider.notifier).clearPhotos();
    }
    await ref
        .read(savedPlanProvider.notifier)
        .save(
          SavedPlan(
            input: ref.read(planInputProvider),
            variant: answers.planVariant,
            startedOn: dateOnly(now),
            photoReminder: answers.photoReminder,
            photosLocalOnly: answers.photosLocalOnly,
            // Aceeași listă cu care s-a generat planul afișat.
            retired: ExerciseCatalog.retired,
          ),
        );
    _trackPlanCreated(firstPlan: firstPlan);
    if (answers.photoReminder) await _askForNotifications();
    if (!mounted) return;
    setState(() => _saving = _savingPhotos = false);
    context.go(AppRoutes.today);
  }

  /// Doar cu acordul „Statistici anonime” (altfel nu pleacă nimic). Fără sex, vârstă, greutăți sau zone cu dureri.
  void _trackPlanCreated({required bool firstPlan}) {
    final plan = ref.read(generatedPlanProvider);
    final split = plan.split;
    if (split == null) return;
    final input = plan.input;
    ref
        .read(telemetryProvider)
        .track(
          TelemetryEvent.planCreated(
            firstPlan: firstPlan,
            goal: input.goal,
            level: input.level,
            sessionLength: input.sessionLength,
            daysPerWeek: input.days.length,
            split: split,
            profile: input.profile,
            equipmentCount: input.equipment.length,
            focus: input.focus,
          ),
        );
  }

  /// Reminderul pentru poze e pornit: întâi explicația, apoi (dacă vrea) dialogul sistemului. O singură
  /// dată; dacă permisiunea e deja dată sau refuzată, nu apare nimic (Comparatorul arată starea).
  Future<void> _askForNotifications() async {
    final NotificationAccess access;
    try {
      access = await ref.read(notificationAccessProvider.future);
    } on Object {
      return;
    }
    if (access != NotificationAccess.askable || !mounted) return;
    if (!await showNotificationExplainer(context, PhotoInterval.fourWeeks) || !mounted) return;
    await ref.read(notificationAccessProvider.notifier).request();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final saved = _onboarding ? null : ref.watch(savedPlanProvider);
    final plan = _onboarding ? ref.watch(generatedPlanProvider) : ref.watch(savedWeeklyPlanProvider);
    // Tabul Plan e accesibil doar cu un plan salvat (vezi redirect-ul din router).
    if (plan == null) return const SizedBox.shrink();
    ref.watch(currentDayProvider);
    final week = saved?.weekOn(ref.watch(clockProvider)()) ?? 1;
    final sessions = plan.sessions;
    final day = sessions.isEmpty ? 0 : _day.clamp(0, sessions.length - 1);

    return ScreenLayout(
      horizontalPadding: AppSpacing.pageTabs,
      footer: _onboarding
          ? PrimaryButton(
              label: _savingPhotos ? l10n.photosSavingSecurely : l10n.planSaveAndStart,
              onPressed: _saving || sessions.isEmpty ? null : _save,
            )
          : null,
      children: [
        ScreenHeader(
          title: l10n.planTitle,
          showBack: _onboarding,
          trailing: _onboarding
              ? AppIconButton(
                  icon: AppIcons.refresh,
                  semanticLabel: l10n.actionRegeneratePlan,
                  onPressed: ref.read(onboardingProvider.notifier).regeneratePlan,
                )
              : null,
        ),
        const SizedBox(height: AppSpacing.s14),
        _PlanHero(plan: plan, week: week),
        if (sessions.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s14),
          DayTabs(
            semanticLabel: l10n.planDaysLabel,
            selectedIndex: day,
            onSelected: (i) => setState(() => _day = i),
            tabs: [for (final s in sessions) DayTab(title: s.day.label(l10n), subtitle: s.schedule.label(l10n))],
          ),
          if (!_onboarding) _WeekChange(day: sessions[day].day),
          const SizedBox(height: AppSpacing.s12),
          _SessionList(
            session: sessions[day],
            equipment: plan.input.equipment,
            // În onboarding planul nu e încă salvat, deci exercițiile nu au ecran propriu.
            onOpen: _onboarding
                ? null
                : (exercise) => context.push(AppRoutes.exerciseOf(exercise, day: sessions[day].day)),
          ),
        ],
        if (plan.avoidedAreas.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s12),
          InlineNote(
            icon: AppIcons.alert,
            style: InlineNoteStyle.body,
            text: l10n.planInjuryNote(bodyAreaList(l10n, plan.avoidedAreas)),
          ),
        ],
        const SizedBox(height: AppSpacing.s12),
        Callout(icon: AppIcons.trendingUp, strong: l10n.planProgressionTitle, text: l10n.planProgressionBody),
      ],
    );
  }
}

class _PlanHero extends StatelessWidget {
  const _PlanHero({required this.plan, required this.week});

  final WeeklyPlan plan;

  /// „Săptămâna [week] din 8”.
  final int week;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final input = plan.input;
    final split = plan.split;
    return AppHeroCard(
      radius: AppRadii.hero,
      padding: const EdgeInsets.fromLTRB(AppSpacing.s18, AppSpacing.s18, AppSpacing.s18, AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.planWeekOf(week, WeeklyPlan.totalWeeks).toUpperCase(),
                  style: AppTypography.eyebrowSmall.withColor(AppColors.onDark3),
                ),
              ),
              AppTag(label: input.goal.badge(l10n).toUpperCase(), size: AppTagSize.md),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          if (split != null)
            Semantics(
              header: true,
              child: Text(
                l10n.planHeroTitle(split.label(l10n), plan.sessions.length).toUpperCase(),
                style: AppTypography.displayHero.withColor(AppColors.onDark),
              ),
            ),
          const SizedBox(height: AppSpacing.s14),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.s12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.darkLineMid)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: StatBlock(
                    value: l10n.minutesShort(input.sessionLength.minutes),
                    caption: l10n.planPerWorkout,
                    size: StatBlockSize.small,
                  ),
                ),
                Expanded(
                  child: StatBlock(
                    value: '${plan.equipmentCount}',
                    caption: input.profile == EquipmentProfileKind.gym
                        ? l10n.planMachinesFromGym
                        : l10n.planMachinesFromHome,
                    size: StatBlockSize.small,
                  ),
                ),
                Expanded(
                  child: StatBlock(
                    value: input.level.planLabel(l10n),
                    caption: l10n.planLevel,
                    size: StatBlockSize.small,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionList extends StatelessWidget {
  const _SessionList({required this.session, required this.equipment, required this.onOpen});

  final PlannedSession session;

  /// Echipamentul planului, pentru numele aparatelor.
  final Set<EquipmentType> equipment;

  /// Deschide ecranul Exercițiu; `null` = rânduri fără acțiune.
  final void Function(ExerciseId exercise)? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final exercises = session.exercises;
    return ListCard(
      children: [
        ListSummaryRow(
          icon: AppIcons.flame,
          title: l10n.planWarmup(PlannedSession.warmupMinutes),
          detail: switch (session.warmup) {
            WarmupCardio.exerciseBike => l10n.planWarmupDetail,
            WarmupCardio.treadmillWalk => l10n.planWarmupTreadmillDetail,
            _ => l10n.planWarmupMobilityDetail,
          },
          trailingLabel: l10n.planAuto,
        ),
        for (var i = 0; i < exercises.length; i++)
          ListRow(
            leading: ListRowIndex((i + 1).toString().padLeft(2, '0')),
            title: exercises[i].exercise.name(l10n),
            subtitle: exercises[i].exercise.gearLabel(l10n, equipment),
            subtitleSize: 12,
            trailing: ListRowValue(
              value: doseLabel(l10n, exercises[i].prescription),
              caption: plannedLoadCaption(l10n, exercises[i]),
            ),
            onTap: onOpen == null ? null : () => onOpen!(exercises[i].exercise.id),
          ),
        ListSummaryRow(
          icon: AppIcons.cooldown,
          title: l10n.planCooldown(PlannedSession.cooldownMinutes),
          detail: l10n.planCooldownDetail,
          trailingLabel: l10n.planAuto,
        ),
      ],
    );
  }
}

/// Sub zilele din Plan: ce s-a schimbat săptămâna asta la ziua aleasă („mutat pe sâmbătă”,
/// „sărit”) și „Mută sau sari peste”, cât timp ziua se mai poate schimba.
class _WeekChange extends ConsumerWidget {
  const _WeekChange({required this.day});

  final Weekday day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final schedule = ref.watch(currentWeekScheduleProvider);
    if (schedule == null) return const SizedBox.shrink();
    final plannedOn = WeekSchedule.addDays(schedule.monday, day.index);
    final slot = schedule.slots.where((s) => s.plannedOn == plannedOn).firstOrNull;
    if (slot == null) return const SizedBox.shrink();
    final status = slot.status == SlotStatus.skipped
        ? l10n.planWeekSkipped
        : slot.isMoved
        ? l10n.planWeekMoved(DateFormat.EEEE(l10n.localeName).format(slot.date))
        : null;
    final changeable = slot.session != null && schedule.canChange(slot);
    if (status == null && !changeable) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s4),
      child: Row(
        children: [
          Expanded(
            child: status == null
                ? const SizedBox.shrink()
                : Text(status, style: AppTypography.inter(size: 13).withColor(p.text2)),
          ),
          if (changeable)
            GhostLink(
              label: l10n.todayOptionsLink,
              compact: true,
              onPressed: () => showSessionOptions(context, session: slot.session!, on: slot.date),
            ),
        ],
      ),
    );
  }
}
