import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/data_loss_notice.dart';
import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/domain/account_models.dart';
import '../../account/presentation/account_providers.dart';
import '../../account/presentation/consent_renewal_banner.dart';
import '../../account/presentation/pending_confirmation.dart';
import '../../nutrition/presentation/nutrition_controller.dart';
import '../../nutrition/presentation/nutrition_today_card.dart';
import '../../plan/domain/exercise_catalog.dart';
import '../../plan/domain/saved_plan.dart';
import '../../plan/domain/weekday.dart';
import '../../plan/domain/weekly_plan.dart';
import '../../plan/presentation/body_figure_provider.dart';
import '../../plan/presentation/plan_l10n.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../plan/presentation/schedule_controller.dart';
import '../../photos/presentation/photo_providers.dart';
import '../../progress/presentation/progress_providers.dart';
import '../../sync/presentation/health_sync_controller.dart';
import '../../telemetry/domain/telemetry_event.dart';
import '../../telemetry/presentation/telemetry_providers.dart';
import '../../workout/domain/workout_log.dart';
import '../../workout/presentation/workout_history_controller.dart';
import '../domain/today_summary.dart';
import 'session_options_sheet.dart';
import 'today_l10n.dart';
import 'today_providers.dart';

/// Azi (Azi.dc.html): salutul, seria de săptămâni, săptămâna curentă, cardul antrenamentului,
/// recordurile și reminderul pentru poze.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  /// Istoricul era stricat și a pornit gol: spunem o singură dată de ce.
  late final bool _showDataLoss = ref.read(dataLossNoticeProvider).take();

  /// Pozele de start n-au putut fi salvate la „Salvează și începe”.
  late final bool _showPhotoSaveFailed = ref.read(photoSaveNoticeProvider).take();

  /// Cât se vede mesajul de după „Anulează” (AziSarit.dc.html).
  static const Duration undoneNoticeDuration = Duration(seconds: 3);

  /// „Antrenamentul de azi e din nou în plan.”, 3 secunde după „Anulează”.
  Timer? _undoneNotice;

  final ScrollController _scroll = ScrollController();

  /// Rândul „Ai sărit peste ziua asta” (cu „Anulează”), ca să derulăm până la el.
  final GlobalKey _skippedKey = GlobalKey(debugLabel: 'today-skipped');

  @override
  void dispose() {
    _undoneNotice?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  /// „Mută sau sari peste”: dacă foaia s-a închis cu ziua de azi sărită, rândul cu „Anulează” trebuie
  /// să se vadă. Pe ecranele mici (sau cu textul mărit) lista rămâne derulată la card, iar rândul e
  /// mai sus, deci derulăm până la el. Rândul e o regiune live cu text, deci TalkBack și VoiceOver îl
  /// anunță când apare (un rând nevăzut nici nu e construit, lista fiind leneșă).
  Future<void> _openOptions(PlannedSession session, DateTime on) async {
    final wasSkipped = ref.read(todaySummaryProvider)?.todaySkipped ?? false;
    await showSessionOptions(context, session: session, on: on);
    if (!mounted || wasSkipped) return;
    final summary = ref.read(todaySummaryProvider);
    if (summary == null || !summary.todaySkipped || summary.open != null) return;
    await _revealSkipped();
  }

  Future<void> _revealSkipped() async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_scroll.hasClients) return;
    final animate = !MediaQuery.disableAnimationsOf(context);
    const duration = Duration(milliseconds: 300);
    if (_skippedKey.currentContext == null) {
      // Prea sus ca să fie construit: întâi spre începutul listei, unde stă (sub banda zilelor).
      if (animate) {
        await _scroll.animateTo(0, duration: duration, curve: Curves.easeOutCubic);
      } else {
        _scroll.jumpTo(0);
      }
      await WidgetsBinding.instance.endOfFrame;
    }
    // Doar cât să se vadă întreg: de obicei rândul e deasupra, deci îl aducem sus. A doua trecere
    // prinde corecția listei: rândul apare deasupra elementelor construite, care își află abia acum
    // înălțimea reală.
    for (var pass = 0; pass < 2; pass++) {
      for (final policy in [
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ]) {
        final row = _skippedKey.currentContext;
        if (!mounted || row == null || !row.mounted) return;
        await Scrollable.ensureVisible(
          row,
          duration: animate ? duration : Duration.zero,
          curve: Curves.easeOutCubic,
          alignmentPolicy: policy,
        );
      }
      await WidgetsBinding.instance.endOfFrame;
    }
    // Adus sus, rândul ar sta lipit de margine: îi lăsăm spațiul de deasupra, dacă încape întreg.
    final row = _skippedKey.currentContext;
    if (!mounted || row == null || !row.mounted) return;
    final box = row.findRenderObject();
    final list = Scrollable.maybeOf(row)?.context.findRenderObject();
    if (box is! RenderBox || list is! RenderBox || !box.hasSize || !_scroll.hasClients) return;
    final position = _scroll.position;
    final top = box.localToGlobal(Offset.zero, ancestor: list).dy;
    if (top.abs() > 1 || position.pixels <= 0) return;
    if (box.size.height + AppSpacing.s16 > position.viewportDimension) return;
    final target = math.max(0.0, position.pixels - AppSpacing.s16);
    if (animate) {
      await _scroll.animateTo(target, duration: duration, curve: Curves.easeOutCubic);
    } else {
      _scroll.jumpTo(target);
    }
  }

  Future<void> _undoSkip() async {
    if (!await ref.read(scheduleChangesProvider.notifier).undoSkip() || !mounted) return;
    _undoneNotice?.cancel();
    setState(() => _undoneNotice = Timer(undoneNoticeDuration, () => setState(() => _undoneNotice = null)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(todaySummaryProvider);
    final saved = ref.watch(savedPlanProvider);
    // Fără plan, routerul duce la Bun venit.
    if (summary == null || saved == null) return const SizedBox.shrink();

    final card = _workoutCard(context, l10n, summary, saved);
    final renewals = ref.watch(
      accountConsentsProvider.select((c) => c.value?.pendingRenewals ?? const <ConsentKind>[]),
    );
    final layout = ScreenLayout(
      controller: _scroll,
      horizontalPadding: AppSpacing.pageTabs,
      children: [
        _Header(summary: summary),
        const SizedBox(height: AppSpacing.s18),
        _WeekStrip(week: summary.week),
        // „Sari peste” azi: se poate anula până la miezul nopții (nu cu un antrenament deschis).
        if (summary.todaySkipped && summary.open == null) ...[
          const SizedBox(height: AppSpacing.s12),
          _SkippedNotice(key: _skippedKey, onUndo: () => unawaited(_undoSkip())),
        ],
        if (summary.nextPauseFrom case final nextPause?) ...[
          const SizedBox(height: AppSpacing.s10),
          InlineNote(icon: AppIcons.flame, text: l10n.todayPauseUsed(dayAndMonth(l10n, nextPause))),
        ],
        // Contul creat la prima pornire așteaptă confirmarea; sincronizarea pornește după. După
        // 8 zile fără confirmare, contul nu mai există pe server: bannerul spune că linkul a expirat.
        if (ref.watch(awaitingConfirmationProvider)) ...[
          const SizedBox(height: AppSpacing.s16),
          ListCard(
            children: [
              ListRow(
                title: pendingConfirmationExpired(ref) ? l10n.confirmExpiredBanner : l10n.confirmEmailBanner,
                subtitle: pendingConfirmationExpired(ref)
                    ? l10n.confirmExpiredBannerDetail
                    : l10n.confirmEmailBannerDetail,
                subtitleSize: 12,
                leading: AppIcon(AppIcons.mail, size: 20, color: context.palette.text),
                trailing: AppIcon(AppIcons.chevronRight, size: 18, color: context.palette.text3),
                onTap: () => context.push(AppRoutes.accountConfirm),
              ),
            ],
          ),
        ],
        // Acorduri cu „da” pentru un text vechi: prelucrarea e oprită până la un răspuns nou. Un
        // singur banner, oricâte sunt; duce în Acordurile tale, unde ele stau primele.
        if (renewals.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s12),
          ConsentRenewalBanner(
            key: const Key('today-consent-renewals'),
            kinds: renewals,
            onTap: () => context.push(AppRoutes.profileConsents),
          ),
        ],
        // Contul are alt plan decât telefonul (AduPlanul): planul și programul așteaptă alegerea, ca
        // bannerul acordurilor. Dispare după alegere.
        if (ref.watch(healthSyncProvider.select((s) => s.conflict != null))) ...[
          const SizedBox(height: AppSpacing.s16),
          ListCard(
            children: [
              ListRow(
                key: const Key('today-two-plans'),
                title: l10n.todayTwoPlansBanner,
                subtitle: l10n.todayTwoPlansBannerDetail,
                subtitleSize: 12,
                leading: AppIcon(AppIcons.alert, size: 20, color: context.palette.text),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.todayTwoPlansChoose,
                      style: AppTypography.inter(size: 13).withColor(context.palette.text2),
                    ),
                    const SizedBox(width: AppSpacing.s4),
                    AppIcon(AppIcons.chevronRight, size: 18, color: context.palette.text3),
                  ],
                ),
                onTap: () => context.push(AppRoutes.profileTwoPlans),
              ),
            ],
          ),
        ],
        if (_showDataLoss) ...[
          const SizedBox(height: AppSpacing.s16),
          Semantics(
            liveRegion: true,
            child: InlineNote(icon: AppIcons.alert, text: l10n.historyLossNotice),
          ),
        ],
        if (_showPhotoSaveFailed) ...[
          const SizedBox(height: AppSpacing.s16),
          Semantics(
            liveRegion: true,
            child: InlineNote(icon: AppIcons.alert, text: l10n.photosSaveFailedNotice),
          ),
        ],
        if (card != null) ...[const SizedBox(height: AppSpacing.s16), card],
        // Opțional, din Profil › Nutriție.
        if (ref.watch(nutritionEnabledProvider)) ...[
          const SizedBox(height: AppSpacing.s12),
          const NutritionTodayCard(key: Key('today-nutrition')),
        ],
        const SizedBox(height: AppSpacing.s12),
        _StatCards(summary: summary, onTap: _openProgress),
        if (summary.photoReminder != null) ...[
          const SizedBox(height: AppSpacing.s8),
          _PhotosCard(summary: summary, onTap: () => context.push(AppRoutes.comparator)),
        ],
      ],
    );
    return Stack(
      children: [
        layout,
        // Deasupra barei de taburi, la 16 de ea (100 de jos în design, cu bara de 84).
        if (_undoneNotice != null)
          Positioned(
            left: AppSpacing.pageTabs,
            right: AppSpacing.pageTabs,
            bottom: AppSpacing.s16,
            child: _StatusToast(text: l10n.todaySkippedUndone),
          ),
      ],
    );
  }

  /// Antrenamentul neterminat, altfel sesiunea de azi sau următoarea.
  Widget? _workoutCard(BuildContext context, AppLocalizations l10n, TodaySummary summary, SavedPlan saved) {
    String meta(DateTime day) => l10n.todayCardMeta(
      whenLabel(l10n, summary.today, day),
      sessionLengthLabel(l10n, saved.input.sessionLength),
      profileLabel(l10n, saved.input.profile),
    );

    final open = summary.open;
    if (open != null) {
      final done = open.exercises.where((e) => e.isDone).length;
      return _WorkoutCard(
        eyebrow: meta(open.startedAt),
        title: open.session.label(l10n),
        muscles: SessionMuscles([for (final e in open.exercises) ExerciseCatalog.byId(e.exercise)]),
        isToday: dateOnly(open.startedAt) == summary.today,
        detail: l10n.todayExercisesDone(done, open.exercises.length),
        action: l10n.todayContinue,
        onAction: () => context.push(AppRoutes.workout),
        link: l10n.todayEndWorkout,
        onLink: () => _end(open),
      );
    }

    final next = summary.next;
    if (next == null) return null;
    if (summary.todaySkipped) {
      return _RestCard(
        day: next.on,
        session: l10n.todayRestSession(next.session.schedule.label(l10n), sessionLengthLabel(l10n, saved.input.sessionLength)),
      );
    }
    return _WorkoutCard(
      eyebrow: meta(next.on),
      title: next.session.schedule.label(l10n),
      muscles: next.muscles,
      isToday: next.on == summary.today,
      detail: l10n.todayExercisesWarmup(next.exerciseCount),
      action: l10n.workoutStart,
      onAction: () => context.push(AppRoutes.startWorkout(next.session.day)),
      link: l10n.workoutSeeExercises,
      onLink: next.session.exercises.isEmpty
          ? null
          : () => context.push(AppRoutes.exerciseOf(next.session.exercises.first.exercise.id, day: next.session.day)),
      optionsLink: l10n.todayOptionsLink,
      onOptions: () => unawaited(_openOptions(next.session, next.on)),
    );
  }

  Future<void> _end(WorkoutLog open) async {
    await ref.read(workoutHistoryProvider.notifier).end(open.id);
    // Încheiat cu măcar o serie de lucru (fără serii, antrenamentul dispare).
    final ended = ref.read(workoutHistoryProvider).byId(open.id);
    if (ended != null && ended.counts) ref.read(telemetryProvider).track(workoutCompletedEvent(ended));
  }

  /// Progres pe luna curentă, chiar dacă acolo era deschisă altă lună („Recorduri în decembrie”).
  void _openProgress() {
    ref.read(progressMonthProvider.notifier).showCurrent();
    context.go(AppRoutes.progress);
  }
}

/// Data, „Salut!” și pastila cu seria de săptămâni.
class _Header extends StatelessWidget {
  const _Header({required this.summary});

  final TodaySummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(longDate(l10n, summary.today), style: AppTypography.inter(size: 14).withColor(p.text2)),
              const SizedBox(height: AppSpacing.s2),
              Semantics(
                header: true,
                child: Text(l10n.todayGreeting.toUpperCase(), style: AppTypography.displayHero.withColor(p.text)),
              ),
            ],
          ),
        ),
        if (summary.streakWeeks > 0) ...[
          const SizedBox(width: AppSpacing.s12),
          AppPill(
            label: l10n.streakWeeks(summary.streakWeeks),
            icon: AppIcons.flame,
            variant: AppPillVariant.filled,
            size: AppPillSize.lg,
          ),
        ],
      ],
    );
  }
}

/// Lu … Du: zilele făcute bifate, azi cu contur.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.week});

  final List<WeekDayMark> week;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: l10n.todayWeekLabel,
      child: Row(
        children: [
          for (final (i, mark) in week.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpacing.s6),
            Expanded(child: _DayCell(mark: mark)),
          ],
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.mark});

  final WeekDayMark mark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final day = mark.day.label(l10n);
    final base = switch ((mark.isToday, mark.done)) {
      (true, true) => l10n.todayDayTodayDone(day),
      (true, false) => l10n.todayDayToday(day),
      (false, true) => l10n.todayDayDone(day),
      (false, false) => day,
    };
    final skipped = mark.skipped && !mark.done;
    final semantics = skipped ? l10n.todayDaySkipped(base) : base;
    // Ziua sărită are semnul » pe gri, și azi (AziSarit.dc.html).
    final dot = mark.done ? p.text : (skipped ? p.track : (mark.isToday ? AppColors.volt : p.track));
    return Semantics(
      container: true,
      label: semantics,
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
        decoration: BoxDecoration(
          color: mark.isToday ? p.surface : null,
          borderRadius: AppRadii.circular(AppRadii.control),
          border: Border.all(color: mark.isToday ? p.text : p.line, width: mark.isToday ? 2 : 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              mark.day.short(l10n),
              maxLines: 1,
              style: AppTypography.microStrong.withColor(mark.done || mark.isToday ? p.text : p.text3),
            ),
            const SizedBox(height: 5),
            Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              child: mark.done
                  ? AppIcon(AppIcons.check, size: 11, color: p.background, strokeWidth: 4)
                  // „Sari peste”: semnul din OptiuniSesiune, ca ziua să nu pară ratată.
                  : skipped
                  ? AppIcon(AppIcons.chevronsRight, size: 11, color: p.text2, strokeWidth: 3)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Cardul închis: ziua, sesiunea, mușchii, harta corpului și „Începe antrenamentul”.
class _WorkoutCard extends ConsumerWidget {
  const _WorkoutCard({
    required this.eyebrow,
    required this.title,
    required this.muscles,
    required this.isToday,
    required this.detail,
    required this.action,
    required this.onAction,
    required this.link,
    required this.onLink,
    this.optionsLink,
    this.onOptions,
  });

  final String eyebrow;
  final String title;
  final SessionMuscles muscles;
  final bool isToday;

  /// „6 exerciții + încălzire” sau „2 din 6 exerciții făcute”.
  final String detail;
  final String action;
  final VoidCallback onAction;
  final String link;
  final VoidCallback? onLink;

  /// „Mută sau sari peste” (OptiuniSesiune); lipsește la antrenamentul deschis.
  final String? optionsLink;
  final VoidCallback? onOptions;

  /// Harta corpului: 88 ca în design; 72 pe ecranele înguste, ca titlul să aibă loc.
  static const double _bodyWidth = 88;
  static const double _bodyWidthNarrow = 72;
  static const double _narrowCard = 280;

  /// Lățimile din design: titlul 200, liniile de mușchi 190.
  static const double _titleWidth = 200;
  static const double _linesWidth = 190;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final figure = ref.watch(bodyFigureProvider);
    final primary = muscles.primaryGroups;
    final secondary = muscles.secondaryGroups;
    final all = [...primary, ...secondary].map((g) => g.label(l10n)).join(', ');
    return AppHeroCard(
      child: Builder(
        builder: (context) {
          final p = context.palette;
          return LayoutBuilder(
            builder: (context, constraints) {
              // Textul nu intră sub harta corpului (pe ecranele înguste se rupe pe mai multe rânduri).
              final bodyWidth = constraints.maxWidth < _narrowCard ? _bodyWidthNarrow : _bodyWidth;
              final room = constraints.maxWidth - bodyWidth - AppSpacing.s8;
              final lineStyle = AppTypography.inter(size: 14).withColor(p.text2);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: room,
                            child: Text(eyebrow.toUpperCase(), style: AppTypography.eyebrowSmall.withColor(p.text3)),
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          SizedBox(
                            width: math.min(_titleWidth, room),
                            child: Semantics(
                              header: true,
                              child: Text(
                                _keepLastWordTogether(title.toUpperCase()),
                                style: AppTypography.displayToday.withColor(p.text),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          SizedBox(
                            width: math.min(_linesWidth, room),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (primary.isNotEmpty) ...[
                                  _LegendLine(color: AppColors.muscle, text: muscleGroupsLine(l10n, primary)),
                                  const SizedBox(height: AppSpacing.s6),
                                ],
                                if (secondary.isNotEmpty) ...[
                                  _LegendLine(color: AppColors.muscleSoft, text: muscleGroupsLine(l10n, secondary)),
                                  const SizedBox(height: AppSpacing.s6),
                                ],
                                const SizedBox(height: AppSpacing.s4),
                                Text(detail, style: lineStyle),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Positioned(
                        top: AppSpacing.s2,
                        right: AppSpacing.s2,
                        child: BodyMap(
                          figure: figure,
                          width: bodyWidth,
                          semanticLabel: isToday ? l10n.todayMusclesLabel(all) : l10n.sessionMusclesLabel(all),
                          primary: muscles.primaryMuscles,
                          secondary: muscles.secondaryMuscles,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s18),
                  PrimaryButton.centered(
                    label: action,
                    icon: AppIcons.play,
                    size: PrimaryButtonSize.compact,
                    onPressed: onAction,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  if (optionsLink == null)
                    GhostLink(label: link, compact: true, onPressed: onLink)
                  else
                    Row(
                      children: [
                        Expanded(child: GhostLink(label: link, compact: true, onPressed: onLink)),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(child: GhostLink(label: optionsLink!, compact: true, onPressed: onOptions)),
                      ],
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// „CORP ÎNTREG B” se rupe „CORP / ÎNTREG B”, nu „CORP ÎNTREG / B”: ultimul cuvânt rămâne
/// lângă cel dinainte (spațiu care nu se rupe).
String _keepLastWordTogether(String text) {
  final i = text.lastIndexOf(' ');
  return i <= 0 ? text : '${text.substring(0, i)}\u00A0${text.substring(i + 1)}';
}

/// Pătrățel colorat (mușchi principal / secundar) + „Picioare, spate”.
class _LegendLine extends StatelessWidget {
  const _LegendLine({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, borderRadius: AppRadii.circular(2)),
        ),
        const SizedBox(width: AppSpacing.s8),
        Flexible(child: Text(text, style: AppTypography.inter(size: 14).withColor(context.palette.text2))),
      ],
    );
  }
}

/// „Recorduri în decembrie” și „Antrenamente 9 / 12”. Duc la Progres ([onTap]).
class _StatCards extends StatelessWidget {
  const _StatCards({required this.summary, required this.onTap});

  final TodaySummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final last = summary.lastRecord;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StatCard(
              onTap: onTap,
              child: StatBlock(
                label: l10n.todayRecordsIn(monthName(l10n, summary.today)),
                value: '${summary.recordsThisMonth}',
                caption: last == null ? l10n.todayNoRecords : l10n.todayLastRecord(recordLabel(l10n, last)),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: _StatCard(
              onTap: onTap,
              child: StatBlock(
                label: l10n.statWorkouts,
                value: '${summary.workoutsLast4Weeks}',
                suffix: l10n.statOutOf(summary.plannedLast4Weeks),
                suffixMuted: true,
                caption: l10n.statLastFourWeeks,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  /// Un singur nod pentru cititorul de ecran: „Recorduri în decembrie, 0, încă niciunul, buton”
  /// (altfel butonul rămâne fără etichetă, iar textul lui e un nod separat).
  @override
  Widget build(BuildContext context) => MergeSemantics(child: Pressable(onTap: onTap, child: AppCard(child: child)));
}

/// „Următoarele poze: duminică, 3 ianuarie / Peste 14 zile · doar tu le vezi”. Duce la Comparator ([onTap]).
class _PhotosCard extends StatelessWidget {
  const _PhotosCard({required this.summary, required this.onTap});

  final TodaySummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final days = summary.daysToPhotos!;
    return Pressable(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s8),
        decoration: BoxDecoration(
          borderRadius: AppRadii.circular(AppRadii.card),
          border: Border.all(color: p.line),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: p.track, borderRadius: AppRadii.circular(AppRadii.innerLarge)),
              child: AppIcon(AppIcons.camera, size: 20, color: p.text, strokeWidth: 1.8),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.comparatorNextPhotos(photoDayLabel(l10n, summary.photoReminder!)),
                    style: AppTypography.bodyStrong.withColor(p.text),
                  ),
                  Text(l10n.todayPhotosWhen(days), style: AppTypography.inter(size: 13).withColor(p.text2)),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            AppIcon(AppIcons.chevronRight, size: 18, color: p.text, strokeWidth: 2),
          ],
        ),
      ),
    );
  }
}

/// „Ai sărit peste ziua asta · Poți anula până la miezul nopții.” + „Anulează” (AziSarit.dc.html):
/// min. 64, rază 16, alb cu contur, iconița „sari peste” pe `track` 36 × 36; butonul cu contur de
/// 1,5, 44 înălțime. E `role="status"`.
class _SkippedNotice extends StatelessWidget {
  const _SkippedNotice({super.key, required this.onUndo});

  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Semantics(
      key: const Key('today-skipped-undo'),
      container: true,
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.fromLTRB(AppSpacing.s14, AppSpacing.s10, AppSpacing.s10, AppSpacing.s10),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: AppRadii.circular(AppRadii.card),
          border: Border.all(color: p.line),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: p.track, borderRadius: AppRadii.circular(AppRadii.innerLarge)),
              child: AppIcon(AppIcons.skip, size: 20, color: p.text),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.todaySkippedTitle, style: AppTypography.bodyStrong.withColor(p.text)),
                  const SizedBox(height: AppSpacing.s2),
                  Text(l10n.todaySkippedDetail, style: AppTypography.inter(size: 13).withColor(p.text2)),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            Pressable.builder(
              onTap: onUndo,
              semanticLabel: l10n.todaySkippedUndo,
              excludeChildSemantics: true,
              builder: (context, pressed) => Container(
                constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: pressed ? p.pressedFill : null,
                  borderRadius: AppRadii.circular(AppRadii.control),
                  border: Border.all(color: p.text, width: 1.5),
                ),
                child: Text(l10n.todaySkippedUndo, style: AppTypography.inter(size: 14, weight: 700).withColor(p.text)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cardul luminos după „Sari peste” (AziSarit.dc.html): „Azi · zi liberă”, „Odihnește-te, reluăm
/// luni” și rândul cu sesiunea următoare (data, numele, durata).
class _RestCard extends StatelessWidget {
  const _RestCard({required this.day, required this.session});

  /// Ziua sesiunii cu care se reia.
  final DateTime day;

  /// „Corp întreg B · 45 min”.
  final String session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final weekday = DateFormat.EEEE(l10n.localeName).format(day);
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s18, AppSpacing.s20, AppSpacing.s20),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.circular(AppRadii.heroLarge),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.todayRestEyebrow.toUpperCase(), style: AppTypography.eyebrowSmall.withColor(p.text2)),
          const SizedBox(height: AppSpacing.s8),
          Semantics(
            header: true,
            child: Text(
              l10n.todayRestTitle(weekday).toUpperCase(),
              style: AppTypography.archivo(size: 36, weight: 850, width: 66, height: 0.94).withColor(p.text),
            ),
          ),
          const SizedBox(height: AppSpacing.s14),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.s14),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: p.lineSoft))),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.circular(AppRadii.control)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          Weekday.of(day).short(l10n).toUpperCase(),
                          style: AppTypography.archivo(size: 11, weight: 800, width: 80, height: 1).withColor(AppColors.onDark2),
                        ),
                        Text('${day.day}', style: AppTypography.numberS.copyWith(height: 1).withColor(AppColors.volt)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(session, style: AppTypography.bodyStrong.withColor(p.text)),
                      const SizedBox(height: AppSpacing.s2),
                      Text(l10n.todayRestNote, style: AppTypography.caption.withColor(p.text2)),
                    ],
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

/// Mesajul scurt de jos (AziSarit.dc.html): min. 48, rază 14, fundal `ink`, bifa `volt`. E
/// `role="status"`, deci cititorul de ecran îl spune singur.
class _StatusToast extends StatelessWidget {
  const _StatusToast({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s12),
        decoration: BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.circular(AppRadii.button)),
        child: Row(
          children: [
            const AppIcon(AppIcons.check, size: 18, color: AppColors.volt, strokeWidth: 2.4),
            const SizedBox(width: AppSpacing.s10),
            Expanded(child: Text(text, style: AppTypography.smallTight.withColor(AppColors.onDark))),
          ],
        ),
      ),
    );
  }
}
