import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/device/keep_screen_on.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/domain/exercise.dart';
import '../../plan/domain/exercise_catalog.dart';
import '../../plan/domain/plan_generator.dart';
import '../../plan/domain/plan_replacements.dart';
import '../../plan/domain/start_weight.dart';
import '../../plan/domain/warmup.dart';
import '../../plan/domain/weekday.dart';
import '../../plan/domain/weekly_plan.dart';
import '../../plan/presentation/plan_l10n.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../telemetry/domain/telemetry_event.dart';
import '../../telemetry/presentation/telemetry_providers.dart';
import '../domain/guided_workout.dart';
import '../data/rest_notifications.dart';
import '../domain/progression.dart';
import '../domain/replacement_finder.dart';
import '../domain/rest_alert.dart';
import '../domain/workout_hint.dart';
import '../domain/workout_launch.dart';
import '../domain/workout_log.dart';
import 'extra_workout_providers.dart';
import 'workout_history_controller.dart';
import 'replacement_sheet.dart';
import 'warmup_sheet.dart';
import 'workout_l10n.dart';

/// Antrenamentul ghidat (Ghidat.dc.html), pe temă închisă: încălzirea, apoi seriile fiecărui
/// exercițiu cu steppere, pauza de 90 s și sfatul de progresie.
///
/// Fiecare serie se salvează imediat în istoric. X (sau gestul de întoarcere) păstrează seriile
/// și lasă antrenamentul deschis: Azi arată „Continuă antrenamentul”. Ecranul rămâne aprins
/// cât timp e deschis.
class WorkoutScreen extends ConsumerStatefulWidget {
  const WorkoutScreen({super.key, this.day, this.extra = false, this.start});

  /// Sesiunea din ziua respectivă; `null` = antrenamentul rămas deschis.
  final Weekday? day;

  /// Antrenamentul în plus ales în AntrenamentInPlus (`pendingExtraWorkoutProvider`).
  final bool extra;

  /// Exercițiul de la care pornește („Începe seria” din Exercițiu).
  final int? start;

  @override
  ConsumerState<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends ConsumerState<WorkoutScreen> {
  GuidedWorkout? _workout;

  /// Sesiunea nou pornită, de scris în istoric după primul cadru.
  PlannedSession? _started;

  /// Cardio-ul din încălzire, din echipamentul planului.
  WarmupCardio _warmup = WarmupCardio.easyMarch;
  final Map<ExerciseId, ExerciseTarget> _targets = {};

  late final KeepScreenOn _screen;
  late final RestNotifications _restNotifications;
  late final AppLifecycleListener _lifecycle;
  Timer? _ticker;

  /// Vibrația de la finalul pauzei, cu aplicația deschisă.
  Timer? _restTimer;

  /// Aplicația e în prim-plan (altfel finalul pauzei vine ca notificare).
  bool _foreground = true;

  /// Momentul notificării programate acum; `null` = niciuna.
  DateTime? _notificationAt;

  DateTime _now() => ref.read(clockProvider)();

  @override
  void initState() {
    super.initState();
    _screen = ref.read(keepScreenOnProvider);
    _restNotifications = ref.read(restNotificationsProvider);
    final plan = ref.read(savedWeeklyPlanProvider);
    final history = ref.read(workoutHistoryProvider);
    final now = _now();
    if (plan != null) {
      _warmup = WarmupPlanner.defaultFor(equipment: plan.input.equipment, injuries: plan.input.injuries);
      final launch = WorkoutLaunch.resolve(
        plan: plan,
        history: history,
        now: now,
        day: widget.day,
        extra: widget.extra ? ref.read(pendingExtraWorkoutProvider) : null,
        start: widget.start,
      );
      switch (launch) {
        case ResumeWorkout(:final log, :final goTo):
          final resumed = GuidedWorkout.resume(log, now: now);
          _workout = goTo == null ? resumed : resumed.goTo(goTo);
        case StartWorkout(:final session, :final startAt):
          _workout = GuidedWorkout.start(
            id: 'w${now.microsecondsSinceEpoch}-${history.workouts.length}',
            session: session,
            history: history,
            now: now,
            startAt: startAt,
          );
          _started = session;
        case NoWorkout():
          break;
      }
    }
    // Istoricul și planul se schimbă după primul cadru (nu în timpul construirii).
    WidgetsBinding.instance.addPostFrameCallback((_) => _afterOpen());
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _saveProgress();
        _foreground = false;
        _syncRestAlert();
      },
      onShow: () {
        _foreground = true;
        _syncRestAlert();
      },
    );
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _restTimer?.cancel();
    if (_notificationAt != null) unawaited(_restNotifications.cancel());
    _lifecycle.dispose();
    _screen.disable();
    super.dispose();
  }

  Future<void> _afterOpen() async {
    if (!mounted) return;
    final workout = _workout;
    if (workout == null) {
      context.go(AppRoutes.today);
      return;
    }
    _screen.enable();
    _syncRestAlert();
    final started = _started;
    if (started == null) return;
    await ref.read(workoutHistoryProvider.notifier).begin(workout.log);
    // Antrenamentul în plus are evenimentul lui (`extra_workout_started`, din ecranul de alegere).
    if (!workout.log.isExtra) {
      ref
          .read(telemetryProvider)
          .track(
            TelemetryEvent.workoutStarted(
              sessionKind: started.kind,
              exerciseCount: workout.log.exercises.length,
              // Făcută în altă zi decât cea din plan (mutată sau începută din tabul Plan).
              rescheduled: started.day != Weekday.of(workout.log.startedAt),
            ),
          );
    }
    // „Doar data viitoare” (din tabul Plan) se consumă când pornește sesiunea.
    final saved = ref.read(savedPlanProvider);
    if (saved != null && saved.replacements.nextTime.containsKey(started.key)) {
      await ref.read(savedPlanProvider.notifier).setReplacements(saved.replacements.consumeNextTime(started.key));
    }
  }

  // ── Acțiuni ─────────────────────────────────────────────────────────

  /// Aplică [action] pe starea de acum (nu pe cea din ultimul cadru: două atingeri rapide
  /// înainte de reconstruire nu se pierd una pe alta).
  void _apply(GuidedWorkout Function(GuidedWorkout w) action, {bool save = false}) {
    final current = _workout;
    if (current == null) return;
    setState(() => _workout = action(current));
    _syncRestAlert();
    if (save) _saveProgress();
  }

  // ── Finalul pauzei ──────────────────────────────────────────────────

  /// În prim-plan: vibrația la finalul pauzei, fără notificare. În fundal: notificarea programată
  /// la finalul pauzei (dacă mai e pauză), anulată la revenire, la „Sari peste” sau la ieșire.
  void _syncRestAlert() {
    _restTimer?.cancel();
    _restTimer = null;
    final w = _workout;
    final now = _now();
    if (_foreground || w == null) {
      _setNotification(null, w);
      final delay = w == null ? null : RestAlert.vibrationIn(w, now);
      if (delay != null) {
        final end = w!.restEndsAt;
        _restTimer = Timer(delay, () => _restEnded(end));
      }
    } else {
      _setNotification(RestAlert.notificationAt(w, now), w);
    }
  }

  void _setNotification(DateTime? at, GuidedWorkout? w) {
    if (at == _notificationAt) return;
    _notificationAt = at;
    if (at == null || w == null) {
      unawaited(_restNotifications.cancel());
      return;
    }
    final l10n = AppLocalizations.of(context);
    unawaited(
      _restNotifications.schedule(
        at,
        RestNotificationTexts(
          title: l10n.restNotificationTitle,
          body: l10n.restNotificationBody(w.setNumber, w.exerciseLog.targetSets, w.exerciseLog.exercise.name(l10n)),
          channelName: l10n.restNotificationChannel,
          channelDescription: l10n.restNotificationChannelDescription,
        ),
      ),
    );
  }

  /// Pauza s-a terminat cu aplicația deschisă: o vibrație scurtă (dacă pauza nu s-a schimbat
  /// între timp, de ex. cu „Sari peste”).
  void _restEnded(DateTime? end) {
    _restTimer = null;
    if (!mounted || !_foreground || _workout?.restEndsAt != end) return;
    unawaited(HapticFeedback.vibrate());
    setState(() {});
  }

  /// Salvează ce s-a făcut, cu timpul activ de până acum; antrenamentul rămâne deschis.
  void _saveProgress() {
    final workout = _workout;
    if (workout == null || workout.phase == WorkoutPhase.finished) return;
    ref.read(workoutHistoryProvider.notifier).save(workout.leave(_now()));
  }

  void _close() {
    _saveProgress();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.today);
    }
  }

  /// „Încheie antrenamentul” după ultima serie: salvează și deschide rezumatul.
  Future<void> _finish() async {
    final finished = _workout!.finish(_now());
    setState(() => _workout = finished);
    _syncRestAlert();
    await ref.read(workoutHistoryProvider.notifier).save(finished.log);
    ref.read(telemetryProvider).track(workoutCompletedEvent(finished.log));
    if (mounted) context.go(AppRoutes.workoutSummaryOf(finished.log.id));
  }

  void _primary() {
    final w = _workout;
    if (w == null || w.phase != WorkoutPhase.exercise) return;
    if (!w.isExerciseDone) {
      _apply((w) => w.completeSet(_now()), save: true);
    } else if (w.hasPendingAfterCurrent) {
      _apply((w) => w.nextExercise(_now()), save: true);
    } else {
      _finish();
    }
  }

  /// „Aparat ocupat?”: înlocuiește exercițiul curent. „Doar azi” îl schimbă doar în antrenamentul
  /// ăsta; „Permanent în plan” și în plan, pentru antrenamentele următoare.
  Future<void> _replace() async {
    final w = _workout;
    final saved = ref.read(savedPlanProvider);
    if (w == null || saved == null) return;
    final l10n = AppLocalizations.of(context);
    final choice = await showReplacementSheet(
      context,
      current: w.exerciseLog.exercise,
      inSession: {for (final e in w.log.exercises) e.exercise},
      input: saved.input,
      onceLabel: l10n.replaceScopeToday,
      initialReason: w.exercise.gear == null ? ReplacementReason.dislike : ReplacementReason.busy,
      allowPermanent: !w.log.isExtra,
    );
    final current = _workout;
    if (choice == null || current == null || !mounted) return;
    // Exercițiul din plan din spatele celui de acum (poate fi deja o înlocuire de azi).
    final original = current.exerciseLog.replacedFrom ?? current.exerciseLog.exercise;
    final target = Progression.target(
      planned: PlanGenerator.planExercise(ExerciseCatalog.byId(choice.exercise), saved.input),
      history: ref.read(workoutHistoryProvider).logsFor(choice.exercise, except: current.log.id),
    );
    _targets[choice.exercise] = target;
    _apply((w) => w.replaceCurrent(choice.exercise, target), save: true);
    ref
        .read(telemetryProvider)
        .track(
          TelemetryEvent.exerciseReplaced(
            from: current.exerciseLog.exercise,
            to: choice.exercise,
            optionRank: choice.rank,
          ),
        );
    if (choice.scope == ReplacementScope.permanent) {
      final latest = ref.read(savedPlanProvider) ?? saved;
      await ref
          .read(savedPlanProvider.notifier)
          .setReplacements(latest.replacements.withPermanent(original, choice.exercise));
    }
  }

  /// „Altă variantă” la cardio-ul din încălzire: doar pentru acum (nu se salvează).
  Future<void> _chooseWarmup() async {
    final saved = ref.read(savedPlanProvider);
    if (saved == null) return;
    final choice = await showWarmupSheet(context, current: _warmup, input: saved.input);
    if (choice != null && mounted) setState(() => _warmup = choice);
  }

  ExerciseTarget _targetFor(GuidedWorkout w) {
    final id = w.exerciseLog.exercise;
    return _targets[id] ??= Progression.target(
      planned: PlanGenerator.planExercise(ExerciseCatalog.byId(id), ref.read(savedPlanProvider)!.input),
      history: ref.read(workoutHistoryProvider).logsFor(id, except: w.log.id),
    );
  }

  // ── Construire ──────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final w = _workout;
    return AppPaletteScope.dark(
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: PopScope(
          // Gestul de întoarcere face ce face X: seriile rămân salvate.
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) _saveProgress();
          },
          child: ColoredBox(
            color: AppPalette.dark.background,
            child: SafeArea(
              minimum: const EdgeInsets.only(bottom: AppSpacing.s16),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.pageTabs, AppSpacing.s8, AppSpacing.pageTabs, 0),
                // `Builder`: textele de aici citesc paleta închisă de mai sus.
                child: Builder(
                  builder: (context) => w == null || w.phase == WorkoutPhase.finished
                      ? const SizedBox.expand()
                      : w.phase == WorkoutPhase.warmup
                      ? _buildWarmup(context, w)
                      : _buildExercise(context, w),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Cât trece zona de atingere de 48 a lui X sub rândul de 44 al antetului.
  static const double _headerZoneGap = (AppSizes.touchZone - AppSizes.minTouchTarget) / 2;

  Widget _header(BuildContext context, GuidedWorkout w, {required String progress, required int filled}) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final elapsed = clockText(w.elapsed(_now()));
    return Row(
      children: [
        AppIconButton(icon: AppIcons.close, semanticLabel: l10n.workoutClose, onPressed: _close),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(progress, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.inter(size: 13).withColor(p.text3)),
              const SizedBox(height: AppSpacing.s6),
              ProgressSegments(count: w.log.exercises.length, filled: filled),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        // Butonul „Indicații vocale” e ascuns până există vocea (TODO.md).
        Semantics(
          label: l10n.workoutElapsedLabel(elapsed),
          excludeSemantics: true,
          child: Text(elapsed, style: AppTypography.numberClock.withColor(p.text)),
        ),
      ],
    );
  }

  Widget _buildWarmup(BuildContext context, GuidedWorkout w) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final left = _countdown(w.warmupRemaining(_now()));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(context, w, progress: l10n.workoutWarmupProgress(w.log.session.label(l10n)), filled: 0),
        // 2 din cei 22 px stau deasupra listei: zona de 48 a lui X nu intră în ce derulează sub antet.
        const SizedBox(height: _headerZoneGap),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.s22 - _headerZoneGap),
                Semantics(
                  header: true,
                  child: Text(l10n.workoutWarmupTitle.toUpperCase(), style: AppTypography.displayWorkout.withColor(p.text)),
                ),
                // Ca la exerciții: cei 6 px în plus ai zonei pastilei intră în margini.
                const SizedBox(height: AppSpacing.s2),
                Align(
                  alignment: Alignment.centerLeft,
                  child: _PillButton(label: l10n.extraOtherVariant, icon: AppIcons.swap, onTap: _chooseWarmup),
                ),
                const SizedBox(height: AppSpacing.s14),
                AppCard(
                  radius: AppRadii.cardLarge,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s14),
                  child: Semantics(
                    container: true,
                    label: '${l10n.workoutWarmupTimeLeft}: $left',
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        Text(l10n.workoutWarmupTimeLeft, style: AppTypography.inter(size: 13).withColor(p.text3)),
                        const SizedBox(height: AppSpacing.s8),
                        Text(left, style: AppTypography.numberXL.withColor(p.text)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s14),
                StepList(steps: warmupSteps(l10n, _warmup)),
                const SizedBox(height: AppSpacing.s16),
              ],
            ),
          ),
        ),
        SecondaryButton(
          label: l10n.workoutWarmupSkip,
          variant: SecondaryButtonVariant.subtle,
          onPressed: () => _apply((w) => w.skipWarmup(), save: true),
        ),
        const SizedBox(height: AppSpacing.s10),
        PrimaryButton.centered(
          label: l10n.workoutWarmupDone,
          icon: AppIcons.check,
          iconStrokeWidth: 2.6,
          size: PrimaryButtonSize.large,
          onPressed: () => _apply((w) => w.finishWarmup(), save: true),
        ),
      ],
    );
  }

  Widget _buildExercise(BuildContext context, GuidedWorkout w) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final exercise = w.exercise;
    final log = w.exerciseLog;
    final done = w.isExerciseDone;
    final hold = w.isHold;
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final rest = w.restRemaining(_now());
    final hint = WorkoutHint.of(log: log, target: _targetFor(w), stepKg: exercise.load.stepKg);
    final weight = w.isWeighted ? w.weightKg : null;
    final title = done
        ? l10n.workoutExerciseDone
        : w.isTestSetNext
        ? l10n.workoutTestSet
        : w.isWarmupSetNext
        ? l10n.workoutWarmupSet
        : l10n.workoutSetOf(w.setNumber, log.targetSets);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(
          context,
          w,
          progress: l10n.workoutProgress(w.log.session.label(l10n), w.current + 1, w.log.exercises.length),
          filled: w.current + 1,
        ),
        const SizedBox(height: _headerZoneGap),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.s22 - _headerZoneGap),
                Semantics(
                  header: true,
                  child: Text(exercise.id.name(l10n).toUpperCase(), style: AppTypography.displayWorkout.withColor(p.text)),
                ),
                // Pastilele au zona de atingere de 44: cei 6 px în plus de sus și de jos intră în margini.
                const SizedBox(height: AppSpacing.s2),
                Wrap(
                  spacing: AppSpacing.s8,
                  children: [
                    _PillButton(
                      label: l10n.workoutHowTo,
                      icon: AppIcons.play,
                      onTap: () => context.push(AppRoutes.exerciseOf(exercise.id)),
                    ),
                    _PillButton(
                      label: exercise.gear == null ? l10n.replaceAction : l10n.workoutMachineBusy,
                      icon: AppIcons.swap,
                      onTap: _replace,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s14),
                Text(title.toUpperCase(), style: AppTypography.eyebrowWide.withColor(p.text3)),
                const SizedBox(height: AppSpacing.s10),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (weight != null) ...[
                        Expanded(
                          child: AppStepper.card(
                            label: exercise.load == LoadKind.dumbbellPair
                                ? l10n.workoutWeightPerHand
                                : l10n.weightLabel,
                            valueText: number.format(weight),
                            unit: l10n.unitKg,
                            decrementLabel: l10n.weightDecreaseFor(exercise.id.name(l10n)),
                            incrementLabel: l10n.weightIncreaseFor(exercise.id.name(l10n)),
                            onDecrement: done || weight <= 0 ? null : () => _apply((w) => w.adjustWeight(-1)),
                            onIncrement: done ? null : () => _apply((w) => w.adjustWeight(1)),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                      ],
                      Expanded(
                        child: AppStepper.card(
                          label: hold ? l10n.workoutSecondsLabel : l10n.repsLabel,
                          valueText: '${w.amount}',
                          decrementLabel: hold ? l10n.secondsDecrease : l10n.repsDecreaseFor(exercise.id.name(l10n)),
                          incrementLabel: hold ? l10n.secondsIncrease : l10n.repsIncreaseFor(exercise.id.name(l10n)),
                          onDecrement: done || w.amount <= (hold ? GuidedWorkout.minSeconds : GuidedWorkout.minReps)
                              ? null
                              : () => _apply((w) => w.adjustAmount(-1)),
                          onIncrement: done || w.amount >= (hold ? GuidedWorkout.maxSeconds : GuidedWorkout.maxReps)
                              ? null
                              : () => _apply((w) => w.adjustAmount(1)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppIcon(AppIcons.trendingUp, size: 18, color: AppColors.volt, strokeWidth: 2),
                    const SizedBox(width: AppSpacing.s10),
                    Expanded(
                      child: Text(
                        w.isWarmupSetNext
                            ? l10n.workoutHintWarmupSet(setValue(l10n, amount: log.targetAmount, weightKg: w.workingWeightKg, hold: hold))
                            : hintText(l10n, hint, hold: hold),
                        style: AppTypography.smallTight.withColor(p.text2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s14),
                _SetList(rows: _setRows(l10n, w, weight)),
                const SizedBox(height: AppSpacing.s16),
              ],
            ),
          ),
        ),
        if (rest != null) ...[
          _RestCard(remaining: _countdown(rest), onSkip: () => _apply((w) => w.skipRest())),
          const SizedBox(height: AppSpacing.s10),
        ],
        if (w.isWarmupSetNext) ...[
          SecondaryButton(
            label: l10n.workoutWarmupSkip,
            variant: SecondaryButtonVariant.subtle,
            onPressed: () => _apply((w) => w.skipWarmupSet()),
          ),
          const SizedBox(height: AppSpacing.s10),
        ],
        PrimaryButton.centered(
          label: !done
              ? l10n.workoutSetDone
              : w.hasPendingAfterCurrent
              ? l10n.workoutNextExercise
              : l10n.todayEndWorkout,
          icon: AppIcons.check,
          iconStrokeWidth: 2.6,
          size: PrimaryButtonSize.large,
          haptic: !done,
          onPressed: _primary,
        ),
      ],
    );
  }

  /// Seriile exercițiului: făcute (cu ce s-a făcut), cea curentă (valorile din steppere) și
  /// cele care urmează (ținta). Seria de încălzire sau setul de test, dacă există, e pe primul rând.
  List<_SetRowData> _setRows(AppLocalizations l10n, GuidedWorkout w, double? weight) {
    final log = w.exerciseLog;
    final hold = w.isHold;
    String value(int amount, double? kg) => setValue(l10n, amount: amount, weightKg: kg, hold: hold);
    SetLog? test;
    for (final s in log.sets) {
      if (s.kind == SetKind.test) test = s;
    }
    final work = log.workSets.toList();
    final warmingUp = w.isWarmupSetNext;
    final warmup = w.warmupSetDone;
    // În timpul seriei de încălzire, seriile de lucru arată greutatea lor, nu cea din stepper.
    final nextWeight = warmingUp ? w.workingWeightKg : weight;
    return [
      if (warmingUp)
        _SetRowData(l10n.workoutWarmupSet, value(w.amount, weight), _SetState.current)
      else if (warmup != null && warmup.exercise == log.exercise)
        _SetRowData(l10n.workoutWarmupSet, value(warmup.amount, warmup.weightKg), _SetState.done),
      if (log.testSet)
        test == null
            ? _SetRowData(l10n.workoutTestSet, value(w.amount, weight), _SetState.current)
            : _SetRowData(l10n.workoutTestSet, value(test.amount, test.weightKg), _SetState.done),
      for (var n = 1; n <= log.targetSets; n++)
        if (n <= work.length)
          _SetRowData(l10n.workoutSetRow(n), value(work[n - 1].amount, work[n - 1].weightKg), _SetState.done)
        else if (n == work.length + 1 && !log.testPending && !warmingUp)
          _SetRowData(l10n.workoutSetRow(n), value(w.amount, weight), _SetState.current)
        else
          _SetRowData(l10n.workoutSetRow(n), value(log.targetAmount, nextWeight), _SetState.next),
    ];
  }

  /// Numărătoarea inversă arată secunda începută („01:30” imediat după pornire).
  static String _countdown(Duration left) =>
      clockText(Duration(seconds: (left.inMilliseconds / Duration.millisecondsPerSecond).ceil()));
}

/// Pastilă apăsabilă („Cum se face”, „Aparat ocupat?”), cu zona de atingere de 44.
class _PillButton extends StatelessWidget {
  const _PillButton({required this.label, required this.icon, required this.onTap});

  final String label;
  final AppIconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      excludeChildSemantics: true,
      child: MinTouchTarget(child: AppPill(label: label, icon: icon)),
    );
  }
}

enum _SetState { done, current, next }

class _SetRowData {
  const _SetRowData(this.label, this.value, this.state);

  final String label;
  final String value;
  final _SetState state;
}

/// Lista seriilor: rânduri de 46, contur `line`, rază 16; rândul curent pe `surface`.
class _SetList extends StatelessWidget {
  const _SetList({required this.rows});

  final List<_SetRowData> rows;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: AppRadii.circular(AppRadii.card),
        border: Border.all(color: p.line),
      ),
      child: Column(
        children: [
          for (final (i, row) in rows.indexed) _SetRow(row: row, divider: i < rows.length - 1),
        ],
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({required this.row, required this.divider});

  final _SetRowData row;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final active = row.state != _SetState.next;
    final color = active ? p.text : p.text3;
    final current = row.state == _SetState.current;
    return Semantics(
      container: true,
      label: switch (row.state) {
        _SetState.done => l10n.workoutSetStateDone(row.label, row.value),
        _SetState.current => l10n.workoutSetStateCurrent(row.label, row.value),
        _SetState.next => l10n.workoutSetStateNext(row.label, row.value),
      },
      excludeSemantics: true,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
        decoration: BoxDecoration(
          color: current ? p.surface : null,
          border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: row.state == _SetState.done ? AppColors.volt : null,
                border: switch (row.state) {
                  _SetState.done => null,
                  _SetState.current => Border.all(color: AppColors.volt, width: 2),
                  _SetState.next => Border.all(color: p.radioRing, width: 1.5),
                },
              ),
              child: row.state == _SetState.done
                  ? const AppIcon(AppIcons.check, size: 11, color: AppColors.ink, strokeWidth: 4)
                  : null,
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Text(
                row.label,
                style: AppTypography.inter(size: 15, weight: current ? 700 : 500).withColor(color),
              ),
            ),
            Text(row.value, style: AppTypography.numberClock.withColor(color)),
          ],
        ),
      ),
    );
  }
}

/// „Pauză 01:30 · Sari peste” deasupra butonului principal.
class _RestCard extends StatelessWidget {
  const _RestCard({required this.remaining, required this.onSkip});

  final String remaining;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Container(
      height: 60,
      padding: const EdgeInsets.fromLTRB(AppSpacing.s16, 0, AppSpacing.s8, 0),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.circular(AppRadii.card),
        border: Border.all(color: p.line),
      ),
      child: Row(
        children: [
          // Fără `liveRegion`: cititorul de ecran ar anunța fiecare secundă.
          // Cu text mărit pe ecranul mic, „Pauză 01:30” se micșorează cât să încapă lângă buton.
          Expanded(
            child: Semantics(
              container: true,
              label: l10n.workoutRestLabel(remaining),
              excludeSemantics: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Text(l10n.workoutRest, style: AppTypography.inter(size: 14).withColor(p.text3)),
                    const SizedBox(width: AppSpacing.s12),
                    Text(remaining, style: AppTypography.numberTimer.withColor(p.text)),
                  ],
                ),
              ),
            ),
          ),
          SecondaryButton(
            label: l10n.workoutSkipRest,
            variant: SecondaryButtonVariant.subtle,
            height: AppSizes.control,
            onPressed: onSkip,
          ),
        ],
      ),
    );
  }
}

/// Notificarea de la finalul pauzei (în teste, una falsă).
final restNotificationsProvider = Provider<RestNotifications>((ref) => LocalRestNotifications());
