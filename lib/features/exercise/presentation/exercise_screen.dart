import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../catalog/presentation/catalog_providers.dart';
import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/domain/equipment.dart';
import '../../plan/domain/exercise.dart';
import '../../plan/domain/exercise_catalog.dart';
import '../../plan/domain/plan_generator.dart';
import '../../plan/domain/weekday.dart';
import '../../plan/domain/weekly_plan.dart';
import '../../plan/presentation/plan_l10n.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../telemetry/domain/telemetry_event.dart';
import '../../telemetry/presentation/telemetry_providers.dart';
import '../../today/presentation/today_l10n.dart';
import '../../workout/domain/guided_workout.dart';
import '../../workout/domain/replacement_finder.dart';
import '../../workout/presentation/replacement_sheet.dart';
import '../../workout/presentation/workout_history_controller.dart';
import '../domain/exercise_media_catalog.dart';
import 'exercise_l10n.dart';
import 'exercise_player_view.dart';

/// Exercițiu (Exercitiu.dc.html): playerul în buclă, mușchii lucrați, pașii și greșeala frecventă.
///
/// Cu [day], arată exercițiile sesiunii din ziua respectivă („05 / 06”, glisare între ele) și
/// acțiunile „Înlocuiește” și „Începe seria”. Fără [day], doar exercițiul cerut.
class ExerciseScreen extends ConsumerStatefulWidget {
  const ExerciseScreen({super.key, required this.exercise, this.day});

  final ExerciseId exercise;
  final Weekday? day;

  @override
  ConsumerState<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends ConsumerState<ExerciseScreen> {
  PageController? _pages;
  int _index = 0;

  /// Exercițiul cerut era în sesiunea din [ExerciseScreen.day] (decis la prima construire;
  /// după o înlocuire, sesiunea rămâne aceeași, cu alt exercițiu pe același loc).
  bool _inSession = false;

  /// Exercițiile deja raportate în această deschidere (`exercise_guide_opened`, o dată pe exercițiu).
  final Set<ExerciseId> _reported = {};

  void _reportShown(ExerciseId id) {
    if (!_reported.add(id)) return;
    ref
        .read(telemetryProvider)
        .track(TelemetryEvent.exerciseGuideOpened(exercise: id, media: shownGuideMedia(ref, id)));
  }

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final saved = ref.watch(savedPlanProvider);
    final plan = ref.watch(savedWeeklyPlanProvider);
    // Fără plan, routerul duce la Bun venit.
    if (saved == null || plan == null) return const SizedBox.shrink();

    final session = _sessionFor(plan);
    final items =
        session?.exercises ?? [PlanGenerator.planExercise(ExerciseCatalog.byId(widget.exercise), saved.input)];
    final pages = _pages ??= () {
      _inSession = session != null;
      _index = session == null ? 0 : items.indexWhere((e) => e.exercise.id == widget.exercise);
      final first = items[_index].exercise.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reportShown(first);
      });
      return PageController(initialPage: _index);
    }();

    String two(int n) => n.toString().padLeft(2, '0');
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: p.background,
        child: SafeArea(
          minimum: const EdgeInsets.only(bottom: AppSpacing.s16),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.pageTabs, AppSpacing.s8, AppSpacing.pageTabs, 0),
                child: Row(
                  children: [
                    const AppBackButton(),
                    Expanded(
                      child: items.length < 2
                          ? const SizedBox.shrink()
                          : Text(
                              l10n.exerciseIndex(two(_index + 1), two(items.length)),
                              textAlign: TextAlign.center,
                              style: AppTypography.archivo(size: 15, weight: 700, width: 75).withColor(p.text2),
                            ),
                    ),
                    // Locul butonului „Salvează la favorite”, ascuns până există favoritele.
                    const SizedBox(width: AppSizes.control),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: pages,
                  itemCount: items.length,
                  onPageChanged: (i) {
                    setState(() => _index = i);
                    _reportShown(items[i].exercise.id);
                  },
                  itemBuilder: (context, i) => _ExercisePage(
                    key: ValueKey(items[i].exercise.id),
                    planned: items[i],
                    equipment: saved.input.equipment,
                    index: i,
                    onStart: widget.day == null || session == null
                        ? null
                        : () => context.push(AppRoutes.startWorkout(widget.day!, start: i)),
                    onReplace: session == null ? null : () => _replace(session, items[i]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Sesiunea din [ExerciseScreen.day], dacă exercițiul cerut face parte din ea.
  PlannedSession? _sessionFor(WeeklyPlan plan) {
    for (final s in plan.sessions) {
      if (s.day != widget.day) continue;
      if (_pages != null) return _inSession ? s : null;
      if (s.exercises.any((e) => e.exercise.id == widget.exercise)) return s;
    }
    return null;
  }

  /// „Înlocuiește”: în plan, pentru următorul antrenament cu sesiunea asta („Doar azi” dacă e
  /// azi și n-a fost făcută încă, altfel „Doar data viitoare”) sau permanent.
  Future<void> _replace(PlannedSession session, PlannedExercise planned) async {
    final saved = ref.read(savedPlanProvider);
    if (saved == null) return;
    final l10n = AppLocalizations.of(context);
    final now = ref.read(clockProvider)();
    final doneToday = ref
        .read(workoutHistoryProvider)
        .workouts
        .any((w) => w.counts && w.session == session.key && dateOnly(w.startedAt) == dateOnly(now));
    final today = session.day == Weekday.of(now) && !doneToday;
    final choice = await showReplacementSheet(
      context,
      current: planned.exercise.id,
      inSession: {for (final e in session.exercises) e.exercise.id},
      input: saved.input,
      onceLabel: today ? l10n.replaceScopeToday : l10n.replaceScopeNextTime,
      initialReason: planned.exercise.gear == null ? ReplacementReason.dislike : ReplacementReason.busy,
    );
    if (choice == null || !mounted) return;
    ref
        .read(telemetryProvider)
        .track(
          TelemetryEvent.exerciseReplaced(from: planned.exercise.id, to: choice.exercise, optionRank: choice.rank),
        );
    final latest = ref.read(savedPlanProvider) ?? saved;
    await ref
        .read(savedPlanProvider.notifier)
        .setReplacements(
          latest.replacements.choose(
            session: session.key,
            shown: planned.exercise.id,
            replacement: choice.exercise,
            scope: choice.scope,
          ),
        );
  }
}

class _ExercisePage extends ConsumerWidget {
  const _ExercisePage({
    super.key,
    required this.planned,
    required this.equipment,
    required this.index,
    required this.onStart,
    required this.onReplace,
  });

  final PlannedExercise planned;

  /// Echipamentul planului, pentru numele aparatului.
  final Set<EquipmentType> equipment;
  final int index;

  /// „Începe seria”; `null` când exercițiul nu e dintr-o sesiune (fără acțiuni).
  final VoidCallback? onStart;
  final VoidCallback? onReplace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final exercise = planned.exercise;
    final media = ExerciseMediaCatalog.of(exercise.id);
    final guide = exercise.id.correctedGuide(l10n, ref.watch(catalogCorrectionsProvider));
    final primary = exercise.primaryMuscles.map((m) => m.label(l10n)).toList();
    final secondary = exercise.secondaryMuscles.difference(exercise.primaryMuscles).map((m) => m.label(l10n)).toList();
    final eyebrow = l10n.exerciseEyebrow(
      MuscleGroup.of(exercise.primaryMuscles.first).label(l10n),
      exercise.gearLabel(l10n, equipment),
      media.position.label(l10n),
    );
    const h = AppSpacing.pageTabs;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(h, AppSpacing.s14, h, 0),
          sliver: SliverList.list(
            children: [
              Text(eyebrow.toUpperCase(), style: AppTypography.eyebrowSmall.withColor(p.text2)),
              const SizedBox(height: AppSpacing.s4),
              Semantics(
                header: true,
                child: Text(exercise.name(l10n).toUpperCase(), style: AppTypography.displayExercise.withColor(p.text)),
              ),
              const SizedBox(height: AppSpacing.s12),
              ExercisePlayerView(exercise: exercise, prescription: planned.prescription, index: index + 1),
              const SizedBox(height: AppSpacing.s10),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _MuscleCard(label: l10n.exercisePrimary, muscles: primary, primary: true),
                    ),
                    if (secondary.isNotEmpty) ...[
                      const SizedBox(width: AppSpacing.s8),
                      Expanded(
                        child: _MuscleCard(label: l10n.exerciseSecondary, muscles: secondary, primary: false),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(l10n.workoutHowTo.toUpperCase(), style: AppTypography.eyebrowSmall.withColor(p.text2)),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: loadLabel(l10n, planned.load),
                            style: AppTypography.captionStrong.withWeight(700).withColor(p.text),
                          ),
                          TextSpan(text: ' · ${l10n.exerciseRest(GuidedWorkout.restDuration.inSeconds)}'),
                        ],
                      ),
                      textAlign: TextAlign.end,
                      style: AppTypography.inter(size: 13).withColor(p.text2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s6),
              Semantics(
                container: true,
                label: l10n.exerciseStepsLabel,
                child: Column(
                  children: [
                    for (final (i, step) in guide.steps.indexed)
                      _StepRow(number: i + 1, text: step, divider: i < guide.steps.length - 1),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s6),
              _MistakeNote(label: l10n.exerciseMistakeLabel, text: guide.mistake),
            ],
          ),
        ),
        if (onStart != null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              // `margin-top: auto`: butoanele stau jos, la cel puțin 8 de greșeala frecventă.
              padding: const EdgeInsets.fromLTRB(h, AppSpacing.s8, h, 0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(label: l10n.replaceAction, icon: AppIcons.swap, onPressed: onReplace),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Expanded(
                        child: PrimaryButton.centered(
                          label: l10n.exerciseStartSet,
                          size: PrimaryButtonSize.paired,
                          onPressed: onStart,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        else
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s16)),
      ],
    );
  }
}

/// „Principal / Umeri (deltoid)” cu pătrățelul holografic (sau mov, la secundar).
class _MuscleCard extends StatelessWidget {
  const _MuscleCard({required this.label, required this.muscles, required this.primary});

  final String label;
  final List<String> muscles;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final style = AppTypography.caption.withColor(p.text);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s10),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.circular(AppRadii.button),
        border: Border.all(color: p.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.only(top: AppSpacing.s3),
            decoration: BoxDecoration(
              borderRadius: AppRadii.circular(4),
              gradient: primary
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: AppColors.holoGradient,
                    )
                  : null,
              color: primary ? null : AppColors.holoSecondary.withValues(alpha: AppOpacity.secondaryMuscle),
            ),
          ),
          const SizedBox(width: AppSpacing.s10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: label, style: style.withWeight(600)),
                  TextSpan(text: '\n${capitalize(muscles.join(', '))}'),
                ],
              ),
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

/// Un pas din „Cum se face”: număr Archivo 14/700 `ink3`, text 14/19, separator `line`.
class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.text, required this.divider});

  final int number;
  final String text;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 16, child: Text('$number', style: AppTypography.index.withColor(p.text3))),
          const SizedBox(width: AppSpacing.s12),
          Expanded(child: Text(text, style: AppTypography.smallTight.withColor(p.text))),
        ],
      ),
    );
  }
}

/// „Greșeală frecventă: …” pe fond `ink`, cu iconiță `volt`.
class _MistakeNote extends StatelessWidget {
  const _MistakeNote({required this.label, required this.text});

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.smallTight.withColor(AppColors.onDark);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s10),
      decoration: BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.circular(AppRadii.control)),
      child: Row(
        children: [
          const AppIcon(AppIcons.alert, size: 18, color: AppColors.volt, strokeWidth: 2),
          const SizedBox(width: AppSpacing.s10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: label, style: style.withWeight(600)),
                  TextSpan(text: ' $text'),
                ],
              ),
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}
