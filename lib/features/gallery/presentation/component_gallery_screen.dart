import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/locale_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../today/presentation/today_l10n.dart' show decapitalize;

/// Ecran TEMPORAR: toate componentele din `core/widgets`, în toate stările
/// (normal / selectat / dezactivat), pe fundal deschis sau închis.
/// Se șterge (împreună cu cheile `gallery*` din ARB) când apar ecranele reale.
class ComponentGalleryScreen extends ConsumerStatefulWidget {
  const ComponentGalleryScreen({super.key});

  @override
  ConsumerState<ComponentGalleryScreen> createState() => _ComponentGalleryScreenState();
}

enum _Level { none, some, regular }

enum _Profile { gym, home }

enum _Scope { today, permanent }

class _ComponentGalleryScreenState extends ConsumerState<ComponentGalleryScreen> {
  bool _dark = false;

  _Level _level = _Level.some;
  _Profile _profile = _Profile.gym;
  _Scope _scope = _Scope.today;
  int _goal = 1;
  int _option = 0;
  int _reason = 0;
  int _group = 0;
  int _minutes = 45;
  bool _unknown = true;
  final List<bool> _days = [true, false, true, false, true, false, false];
  double _weight = 17.5;
  int _reps = 15;
  double _cardWeight = 20;
  int _cardReps = 10;
  bool _localOnly = false;
  bool _reminder = true;
  AppTab _tab = AppTab.today;

  static const double _weightStep = 2.5;

  @override
  Widget build(BuildContext context) {
    final palette = _dark ? AppPalette.dark : AppPalette.light;
    return AppPaletteScope(
      palette: palette,
      child: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          final bottomInset = MediaQuery.paddingOf(context).bottom;
          return ColoredBox(
            color: palette.background,
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(context, l10n),
                  Expanded(
                    child: MediaQuery.removePadding(
                      context: context,
                      removeBottom: true,
                      child: ListView(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.pageTabs,
                          0,
                          AppSpacing.pageTabs,
                          AppSpacing.s32 + bottomInset,
                        ),
                        children: [
                          _typography(context, l10n),
                          _primaryButtons(context, l10n),
                          _secondaryButtons(context, l10n),
                          _iconButtons(context, l10n),
                          _onboardingProgress(context, l10n),
                          _segmented(context, l10n),
                          _choiceCards(context, l10n),
                          _chips(context, l10n),
                          _dayToggles(context, l10n),
                          _steppers(context, l10n),
                          _switches(context, l10n),
                          _lists(context, l10n),
                          _stats(context, l10n),
                          _bodyMap(context, l10n),
                          _player(context, l10n),
                          _tabBar(context, l10n),
                          _bottomSheet(context, l10n),
                          _chat(context, l10n),
                          _beforeAfter(context, l10n),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Antet ──────────────────────────────────────────────────────────────────
  Widget _header(BuildContext context, AppLocalizations l10n) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageTabs,
        AppSpacing.s12,
        AppSpacing.pageTabs,
        AppSpacing.s4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.galleryTitle.toUpperCase(),
                    style: AppTypography.displayHero.withColor(p.text),
                  ),
                ),
              ),
              Pressable(
                onTap: () => ref.read(localeProvider.notifier).toggle(),
                semanticLabel: l10n.languageToggleLabel,
                excludeChildSemantics: true,
                child: AppPill(label: l10n.languageToggle),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          SegmentedControl<bool>(
            semanticLabel: l10n.galleryBackgroundLabel,
            value: _dark,
            onChanged: (v) => setState(() => _dark = v),
            options: [
              SegmentedOption(value: false, label: l10n.galleryLightBackground),
              SegmentedOption(value: true, label: l10n.galleryDarkBackground),
            ],
          ),
          if (_dark) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(l10n.galleryDerivedNote, style: AppTypography.caption.withColor(p.text2)),
          ],
        ],
      ),
    );
  }

  // ── Tipografie ─────────────────────────────────────────────────────────────
  Widget _typography(BuildContext context, AppLocalizations l10n) {
    final p = context.palette;
    return _Section(
      title: l10n.gallerySectionTypography,
      children: [
        Row(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.volt,
                border: Border.all(color: p.text, width: 2),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Text(l10n.appTitle.toUpperCase(), style: AppTypography.logo.withColor(p.text)),
          ],
        ),
        Text(l10n.welcomeTitle.toUpperCase(), style: AppTypography.displayWelcome.withColor(p.text)),
        Text(l10n.welcomeLead, style: AppTypography.lead.withColor(p.text2)),
        Text(l10n.goalTitle.toUpperCase(), style: AppTypography.displayScreen.withColor(p.text)),
        Text(l10n.galleryTodayWorkout.toUpperCase(), style: AppTypography.displayToday.withColor(p.text)),
        Wrap(
          spacing: AppSpacing.s16,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            Text(l10n.planSetsReps(3, 10), style: AppTypography.numberXL.withColor(p.text)),
            Text(l10n.weightKg(17.5), style: AppTypography.numberL.withColor(p.text)),
            Text(l10n.onboardingStepCount(2, 6), style: AppTypography.index.withColor(p.text3)),
          ],
        ),
        Text(l10n.levelQuestion.toUpperCase(), style: AppTypography.eyebrow.withColor(p.text3)),
      ],
    );
  }

  // ── PrimaryButton ──────────────────────────────────────────────────────────
  Widget _primaryButtons(BuildContext context, AppLocalizations l10n) {
    void noop() {}
    return _Section(
      title: l10n.gallerySectionPrimaryButton,
      children: [
        _Labeled(
          label: l10n.galleryStateNormal,
          child: PrimaryButton(label: l10n.welcomeStart, onPressed: noop),
        ),
        PrimaryButton(
          label: l10n.photosTake,
          icon: AppIcons.camera,
          iconStrokeWidth: 2,
          onPressed: noop,
        ),
        PrimaryButton.centered(
          label: l10n.photosTakeNow,
          icon: AppIcons.camera,
          iconStrokeWidth: 2,
          onPressed: noop,
        ),
        PrimaryButton.centered(
          label: l10n.workoutStart,
          icon: AppIcons.play,
          size: PrimaryButtonSize.compact,
          onPressed: noop,
        ),
        _Labeled(
          label: l10n.galleryHapticNote,
          child: PrimaryButton.centered(
            label: l10n.workoutSetDone,
            icon: AppIcons.check,
            iconStrokeWidth: 2.6,
            size: PrimaryButtonSize.large,
            haptic: true,
            onPressed: noop,
          ),
        ),
        _Labeled(
          label: l10n.galleryStatePressed,
          child: PressablePreview(
            child: PrimaryButton(label: l10n.welcomeStart, onPressed: noop),
          ),
        ),
        _Labeled(
          label: l10n.galleryStateDisabled,
          child: PrimaryButton(label: l10n.actionContinue, onPressed: null),
        ),
      ],
    );
  }

  // ── SecondaryButton / GhostLink ────────────────────────────────────────────
  Widget _secondaryButtons(BuildContext context, AppLocalizations l10n) {
    void noop() {}
    return _Section(
      title: l10n.gallerySectionSecondaryButton,
      children: [
        _Labeled(
          label: l10n.galleryStateNormal,
          child: SecondaryButton(label: l10n.replaceAction, icon: AppIcons.swap, onPressed: noop),
        ),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: l10n.equipmentAddPhoto,
                icon: AppIcons.camera,
                variant: SecondaryButtonVariant.subtle,
                onPressed: noop,
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: SecondaryButton(
                label: l10n.equipmentAddManual,
                icon: AppIcons.plus,
                variant: SecondaryButtonVariant.subtle,
                onPressed: noop,
              ),
            ),
          ],
        ),
        Row(
          children: [
            SecondaryButton(
              label: l10n.workoutSkipRest,
              variant: SecondaryButtonVariant.subtle,
              height: AppSizes.control,
              onPressed: noop,
            ),
            const SizedBox(width: AppSpacing.s8),
            CompactButton(label: l10n.actionConfirm, onPressed: noop),
          ],
        ),
        GhostLink(label: l10n.welcomeHaveAccount, onPressed: noop),
        GhostLink(label: l10n.workoutSeeExercises, compact: true, onPressed: noop),
        _Labeled(
          label: l10n.galleryStatePressed,
          child: PressablePreview(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SecondaryButton(label: l10n.replaceAction, icon: AppIcons.swap, onPressed: noop),
                const SizedBox(height: AppSpacing.s8),
                Row(
                  children: [
                    SecondaryButton(
                      label: l10n.workoutSkipRest,
                      variant: SecondaryButtonVariant.subtle,
                      height: AppSizes.control,
                      onPressed: noop,
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    CompactButton(label: l10n.actionConfirm, onPressed: noop),
                  ],
                ),
                GhostLink(label: l10n.photosSkip, onPressed: noop),
              ],
            ),
          ),
        ),
        _Labeled(
          label: l10n.galleryStateDisabled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SecondaryButton(label: l10n.replaceAction, icon: AppIcons.swap, onPressed: null),
              const SizedBox(height: AppSpacing.s8),
              Row(
                children: [
                  CompactButton(label: l10n.actionConfirm, onPressed: null),
                  Expanded(child: GhostLink(label: l10n.photosSkip, onPressed: null)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Butoane icon ───────────────────────────────────────────────────────────
  Widget _iconButtons(BuildContext context, AppLocalizations l10n) {
    void noop() {}
    return _Section(
      title: l10n.gallerySectionIconButton,
      children: [
        _Labeled(
          label: l10n.galleryStateNormal,
          child: Wrap(
            spacing: AppSpacing.s10,
            runSpacing: AppSpacing.s10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppBackButton(onPressed: noop),
              AppIconButton(icon: AppIcons.refresh, semanticLabel: l10n.actionRegeneratePlan, onPressed: noop),
              AppIconButton(icon: AppIcons.bookmark, semanticLabel: l10n.actionFavorite, onPressed: noop),
              AppIconButton(
                icon: AppIcons.volume,
                semanticLabel: l10n.actionVoiceCues,
                onPressed: noop,
              ),
              AppIconButton(
                icon: AppIcons.send,
                semanticLabel: l10n.actionSend,
                variant: AppIconButtonVariant.filled,
                onPressed: noop,
              ),
              AppIconButton(
                icon: AppIcons.close,
                semanticLabel: l10n.actionClose,
                variant: AppIconButtonVariant.soft,
                shape: AppIconButtonShape.circle,
                iconSize: 16,
                iconStrokeWidth: 2.2,
                onPressed: noop,
              ),
              AppIconButton(
                icon: AppIcons.chevronLeft,
                semanticLabel: l10n.actionPreviousMonth,
                variant: AppIconButtonVariant.ghostOutlined,
                size: 36,
                iconSize: 16,
                onPressed: noop,
              ),
              AppIconButton(
                icon: AppIcons.chevronRight,
                semanticLabel: l10n.actionNextMonth,
                variant: AppIconButtonVariant.ghostOutlined,
                size: 36,
                iconSize: 16,
                onPressed: noop,
              ),
              AppIconButton(
                icon: AppIcons.more,
                semanticLabel: l10n.actionReminderSettings,
                variant: AppIconButtonVariant.ghost,
                size: 40,
                onPressed: noop,
              ),
              AppIconButton(
                icon: AppIcons.flash,
                semanticLabel: l10n.actionFlash,
                variant: AppIconButtonVariant.glass,
                shape: AppIconButtonShape.circle,
                onPressed: noop,
              ),
            ],
          ),
        ),
        _Labeled(
          label: l10n.galleryStatePressed,
          child: PressablePreview(
            child: Wrap(
              spacing: AppSpacing.s10,
              runSpacing: AppSpacing.s10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppBackButton(onPressed: noop),
                AppIconButton(
                  icon: AppIcons.send,
                  semanticLabel: l10n.actionSend,
                  variant: AppIconButtonVariant.filled,
                  onPressed: noop,
                ),
                AppIconButton(
                  icon: AppIcons.close,
                  semanticLabel: l10n.actionClose,
                  variant: AppIconButtonVariant.soft,
                  shape: AppIconButtonShape.circle,
                  iconSize: 16,
                  iconStrokeWidth: 2.2,
                  onPressed: noop,
                ),
                AppIconButton(
                  icon: AppIcons.chevronLeft,
                  semanticLabel: l10n.actionPreviousMonth,
                  variant: AppIconButtonVariant.ghostOutlined,
                  size: 36,
                  iconSize: 16,
                  onPressed: noop,
                ),
                AppIconButton(
                  icon: AppIcons.more,
                  semanticLabel: l10n.actionReminderSettings,
                  variant: AppIconButtonVariant.ghost,
                  size: 40,
                  onPressed: noop,
                ),
              ],
            ),
          ),
        ),
        _Labeled(
          label: l10n.galleryStateDisabled,
          child: Row(
            children: [
              AppIconButton(icon: AppIcons.bookmark, semanticLabel: l10n.actionFavorite, onPressed: null),
              const SizedBox(width: AppSpacing.s10),
              AppIconButton(
                icon: AppIcons.send,
                semanticLabel: l10n.actionSend,
                variant: AppIconButtonVariant.filled,
                onPressed: null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── OnboardingProgress ─────────────────────────────────────────────────────
  Widget _onboardingProgress(BuildContext context, AppLocalizations l10n) {
    void noop() {}
    return _Section(
      title: l10n.gallerySectionOnboardingProgress,
      children: [
        OnboardingProgress(step: 2, onBack: noop),
        OnboardingProgress(step: 6, onBack: noop),
        const ProgressSegments(count: 5, filled: 1),
      ],
    );
  }

  // ── SegmentedControl ───────────────────────────────────────────────────────
  Widget _segmented(BuildContext context, AppLocalizations l10n) {
    final levels = [
      SegmentedOption(value: _Level.none, label: l10n.levelNone),
      SegmentedOption(value: _Level.some, label: l10n.levelSome),
      SegmentedOption(value: _Level.regular, label: l10n.levelRegular),
    ];
    return _Section(
      title: l10n.gallerySectionSegmentedControl,
      children: [
        _Labeled(
          label: l10n.galleryStateSelected,
          child: SegmentedControl<_Level>(
            semanticLabel: l10n.levelQuestion,
            options: levels,
            value: _level,
            onChanged: (v) => setState(() => _level = v),
          ),
        ),
        SegmentedControl<_Profile>(
          semanticLabel: l10n.equipmentProfileLabel,
          options: [
            SegmentedOption(value: _Profile.gym, label: l10n.equipmentProfileGym),
            SegmentedOption(value: _Profile.home, label: l10n.equipmentProfileHome),
            SegmentedOption.action(label: l10n.equipmentProfileNew, onAction: () {}),
          ],
          value: _profile,
          onChanged: (v) => setState(() => _profile = v),
        ),
        SegmentedControl<_Scope>(
          semanticLabel: l10n.replaceScopeLabel,
          options: [
            SegmentedOption(value: _Scope.today, label: l10n.replaceScopeToday),
            SegmentedOption(value: _Scope.permanent, label: l10n.replaceScopePermanent),
          ],
          value: _scope,
          onChanged: (v) => setState(() => _scope = v),
        ),
        _Labeled(
          label: l10n.galleryStatePressed,
          child: PressablePreview(
            child: SegmentedControl<_Level>(
              options: levels,
              value: _Level.some,
              onChanged: (_) {},
            ),
          ),
        ),
        _Labeled(
          label: l10n.galleryStateDisabled,
          child: SegmentedControl<_Level>(options: levels, value: _Level.none, onChanged: null),
        ),
      ],
    );
  }

  // ── ChoiceCard ─────────────────────────────────────────────────────────────
  List<(String, String)> _goals(AppLocalizations l10n) => [
    (l10n.goalLoseTitle, l10n.goalLoseSubtitle),
    (l10n.goalStrengthTitle, l10n.goalStrengthSubtitle),
    (l10n.goalToneTitle, l10n.goalToneSubtitle),
    (l10n.goalHealthTitle, l10n.goalHealthSubtitle),
  ];

  List<Widget> _replacementOptions(
    AppLocalizations l10n,
    int selected,
    ValueChanged<int>? onChanged,
  ) {
    final options = [
      (
        l10n.exerciseDumbbellBenchPress,
        '${l10n.equipmentDumbbells} ${l10n.weightKgPerHand(8)} · ${l10n.equipmentBench}',
        l10n.musclesChestFrontDeltTriceps,
        true,
      ),
      (
        l10n.exerciseCableFly,
        '${l10n.equipmentCable} · ${l10n.weightKgPerHand(7.5)}',
        l10n.musclesChestFrontDelt,
        false,
      ),
    ];
    return [
      for (var i = 0; i < options.length; i++)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.s8),
          child: ChoiceCard.radio(
            title: options[i].$1,
            subtitle: options[i].$2,
            detail: MuscleLine(label: options[i].$3),
            badge: options[i].$4 ? l10n.replaceClosest.toUpperCase() : null,
            selected: selected == i,
            onTap: onChanged == null ? null : () => onChanged(i),
          ),
        ),
    ];
  }

  Widget _choiceCards(BuildContext context, AppLocalizations l10n) {
    final goals = _goals(l10n);
    return _Section(
      title: l10n.gallerySectionChoiceCard,
      children: [
        Semantics(
          label: l10n.goalGroupLabel,
          container: true,
          child: Column(
            children: [
              for (var i = 0; i < goals.length; i++)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.s8),
                  child: ChoiceCard.numbered(
                    index: (i + 1).toString().padLeft(2, '0'),
                    title: goals[i].$1,
                    subtitle: goals[i].$2,
                    selected: _goal == i,
                    onTap: () => setState(() => _goal = i),
                  ),
                ),
            ],
          ),
        ),
        ..._replacementOptions(l10n, _option, (i) => setState(() => _option = i)),
        _Labeled(
          label: l10n.galleryStatePressed,
          child: PressablePreview(
            child: Column(
              children: [
                ChoiceCard.numbered(
                  index: '01',
                  title: goals[0].$1,
                  subtitle: goals[0].$2,
                  selected: false,
                  onTap: () {},
                ),
                const SizedBox(height: AppSpacing.s8),
                ChoiceCard.numbered(
                  index: '02',
                  title: goals[1].$1,
                  subtitle: goals[1].$2,
                  selected: true,
                  onTap: () {},
                ),
                const SizedBox(height: AppSpacing.s8),
                ..._replacementOptions(l10n, 1, (_) {}),
              ],
            ),
          ),
        ),
        _Labeled(
          label: l10n.galleryStateDisabled,
          child: Column(
            children: [
              ChoiceCard.numbered(
                index: '04',
                title: goals[3].$1,
                subtitle: goals[3].$2,
                selected: false,
                onTap: null,
              ),
              const SizedBox(height: AppSpacing.s8),
              ..._replacementOptions(l10n, 0, null),
            ],
          ),
        ),
      ],
    );
  }

  // ── Chip / Pill / Tag ──────────────────────────────────────────────────────
  Widget _chips(BuildContext context, AppLocalizations l10n) {
    final reasons = [l10n.replaceReasonBusy, l10n.replaceReasonDislike, l10n.replaceReasonDiscomfort];
    final groups = [l10n.galleryGroupLocal, l10n.galleryGroupBeginners, l10n.galleryGroupHome];
    return _Section(
      title: l10n.gallerySectionChip,
      children: [
        _Labeled(
          label: l10n.galleryStateSelected,
          // Pastilele de 36 stau în zone de 44: fără runSpacing, între pastile rămân 8 ca în design.
          child: Wrap(
            spacing: AppSpacing.s8,
            children: [
              for (var i = 0; i < reasons.length; i++)
                AppChip(
                  label: reasons[i],
                  selected: _reason == i,
                  onTap: () => setState(() => _reason = i),
                ),
            ],
          ),
        ),
        Semantics(
          container: true,
          label: l10n.communityGroupsLabel,
          child: Wrap(
            spacing: AppSpacing.s8,
            children: [
              for (var i = 0; i < groups.length; i++)
                AppChip(
                  label: groups[i],
                  role: AppChipRole.tab,
                  selected: _group == i,
                  onTap: () => setState(() => _group = i),
                ),
            ],
          ),
        ),
        Row(
          children: [
            for (final m in const [30, 45, 60]) ...[
              if (m != 30) const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: AppChip(
                  label: l10n.minutesShort(m),
                  size: AppChipSize.tile,
                  selected: _minutes == m,
                  onTap: () => setState(() => _minutes = m),
                ),
              ),
            ],
          ],
        ),
        Row(
          children: [
            AppChip(
              label: l10n.unknownYet,
              size: AppChipSize.small,
              role: AppChipRole.toggle,
              selected: _unknown,
              onTap: () => setState(() => _unknown = !_unknown),
            ),
            const SizedBox(width: AppSpacing.s8),
            AppChip(
              label: l10n.unknownYet,
              size: AppChipSize.small,
              role: AppChipRole.toggle,
              selected: !_unknown,
              onTap: () => setState(() => _unknown = !_unknown),
            ),
          ],
        ),
        _Labeled(
          label: l10n.galleryStatePressed,
          child: PressablePreview(
            child: Wrap(
              spacing: AppSpacing.s8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppChip(label: reasons[0], selected: true, onTap: () {}),
                AppChip(label: reasons[1], selected: false, onTap: () {}),
                AppChip(
                  label: l10n.unknownYet,
                  size: AppChipSize.small,
                  role: AppChipRole.toggle,
                  selected: false,
                  onTap: () {},
                ),
                SizedBox(
                  width: 100,
                  child: AppChip(
                    label: l10n.minutesShort(60),
                    size: AppChipSize.tile,
                    selected: false,
                    onTap: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
        _Labeled(
          label: l10n.galleryStateDisabled,
          child: Wrap(
            spacing: AppSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppChip(label: reasons[0], selected: true, onTap: null),
              AppChip(label: reasons[1], selected: false, onTap: null),
              SizedBox(
                width: 100,
                child: AppChip(
                  label: l10n.minutesShort(60),
                  size: AppChipSize.tile,
                  selected: false,
                  onTap: null,
                ),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppPill(
              label: l10n.streakWeeks(4),
              icon: AppIcons.flame,
              variant: AppPillVariant.filled,
              size: AppPillSize.lg,
            ),
            AppPill(
              label: l10n.photosPrivate,
              icon: AppIcons.lock,
              variant: AppPillVariant.filled,
              size: AppPillSize.sm,
            ),
            AppPill(label: l10n.photosOptional, variant: AppPillVariant.outlined, size: AppPillSize.xs),
            AppPill(label: l10n.languageToggle),
            AppPill(label: l10n.workoutHowTo, icon: AppIcons.play),
            AppPill(label: l10n.workoutMachineBusy, icon: AppIcons.swap),
          ],
        ),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppTag(
              label: l10n.equipmentAdjustableDumbbells,
              detail: l10n.galleryDetectedDetail,
              size: AppTagSize.xl,
            ),
            AppTag(label: l10n.recordDelta(5)),
            AppTag(label: l10n.planGoalStrength.toUpperCase(), size: AppTagSize.md),
            AppTag(label: l10n.replaceClosest.toUpperCase(), size: AppTagSize.sm),
            AppTag(
              label: l10n.communityMentor.toUpperCase(),
              variant: AppTagVariant.outlined,
              size: AppTagSize.xs,
            ),
            AppTag(label: l10n.exerciseShoulderPressShort.toUpperCase(), variant: AppTagVariant.stage),
          ],
        ),
      ],
    );
  }

  // ── DayToggle ──────────────────────────────────────────────────────────────
  Widget _dayToggles(BuildContext context, AppLocalizations l10n) {
    return _Section(
      title: l10n.gallerySectionDayToggle,
      children: [
        _Labeled(
          label: l10n.galleryStateSelected,
          child: DayToggleRow(
            selected: _days,
            onChanged: (i, v) => setState(() => _days[i] = v),
          ),
        ),
        _Labeled(
          label: l10n.galleryStatePressed,
          child: PressablePreview(
            child: DayToggleRow(
              selected: const [true, false, true, false, true, false, false],
              onChanged: (_, _) {},
            ),
          ),
        ),
        _Labeled(
          label: l10n.galleryStateDisabled,
          child: const DayToggleRow(
            selected: [false, true, false, true, false, false, false],
            onChanged: null,
          ),
        ),
      ],
    );
  }

  // ── Stepper ────────────────────────────────────────────────────────────────
  Widget _steppers(BuildContext context, AppLocalizations l10n) {
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final exercise = l10n.equipmentChestPress;
    return _Section(
      title: l10n.gallerySectionStepper,
      children: [
        _Labeled(
          label: l10n.galleryStateNormal,
          child: Row(
            children: [
              Expanded(
                child: AppStepper.inline(
                  valueText: l10n.weightKg(_weight),
                  decrementLabel: l10n.weightDecreaseFor(exercise),
                  incrementLabel: l10n.weightIncreaseFor(exercise),
                  onDecrement: _weight <= 0
                      ? null
                      : () => setState(() => _weight = math.max(0, _weight - _weightStep)),
                  onIncrement: () => setState(() => _weight += _weightStep),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: AppStepper.inline(
                  valueText: l10n.repsShort(_reps),
                  decrementLabel: l10n.repsDecreaseFor(exercise),
                  incrementLabel: l10n.repsIncreaseFor(exercise),
                  onDecrement: _reps <= 1 ? null : () => setState(() => _reps--),
                  onIncrement: _reps >= 30 ? null : () => setState(() => _reps++),
                ),
              ),
            ],
          ),
        ),
        _Labeled(
          label: l10n.galleryStatePressed,
          child: PressablePreview(
            child: Row(
              children: [
                Expanded(
                  child: AppStepper.inline(
                    valueText: l10n.repsShort(10),
                    decrementLabel: l10n.repsDecrease,
                    incrementLabel: l10n.repsIncrease,
                    onDecrement: () {},
                    onIncrement: () {},
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: AppStepper.card(
                    label: l10n.repsLabel,
                    valueText: '10',
                    decrementLabel: l10n.repsDecrease,
                    incrementLabel: l10n.repsIncrease,
                    onDecrement: () {},
                    onIncrement: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
        _Labeled(
          label: l10n.galleryStateDisabled,
          child: AppStepper.inline(
            valueText: l10n.repsShort(1),
            decrementLabel: l10n.repsDecrease,
            incrementLabel: l10n.repsIncrease,
            onDecrement: null,
            onIncrement: null,
          ),
        ),
        Row(
          children: [
            Expanded(
              child: AppStepper.card(
                label: l10n.weightLabel,
                valueText: number.format(_cardWeight),
                unit: l10n.unitKg,
                decrementLabel: l10n.weightDecrease,
                incrementLabel: l10n.weightIncrease,
                onDecrement: _cardWeight <= 0
                    ? null
                    : () => setState(() => _cardWeight = math.max(0, _cardWeight - _weightStep)),
                onIncrement: () => setState(() => _cardWeight += _weightStep),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: AppStepper.card(
                label: l10n.repsLabel,
                valueText: '$_cardReps',
                decrementLabel: l10n.repsDecrease,
                incrementLabel: l10n.repsIncrease,
                onDecrement: _cardReps <= 1 ? null : () => setState(() => _cardReps--),
                onIncrement: () => setState(() => _cardReps++),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── ToggleSwitch ───────────────────────────────────────────────────────────
  Widget _switches(BuildContext context, AppLocalizations l10n) {
    return _Section(
      title: l10n.gallerySectionToggleSwitch,
      children: [
        _SwitchRow(
          title: l10n.photosLocalOnlyTitle,
          subtitle: l10n.photosLocalOnlySubtitle,
          value: _localOnly,
          onChanged: (v) => setState(() => _localOnly = v),
          divider: true,
        ),
        _SwitchRow(
          title: l10n.photosReminderTitle,
          subtitle: l10n.photosReminderSubtitle,
          value: _reminder,
          onChanged: (v) => setState(() => _reminder = v),
          divider: true,
        ),
        _Labeled(
          label: l10n.galleryStateDisabled,
          child: Row(
            children: [
              ToggleSwitch(value: true, onChanged: null, semanticLabel: l10n.photosReminderTitle),
              const SizedBox(width: AppSpacing.s12),
              ToggleSwitch(value: false, onChanged: null, semanticLabel: l10n.photosLocalOnlyTitle),
            ],
          ),
        ),
      ],
    );
  }

  // ── ListCard / ListRow ─────────────────────────────────────────────────────
  Widget _lists(BuildContext context, AppLocalizations l10n) {
    final p = context.palette;
    Widget confirmed() => Semantics(
      label: l10n.statusConfirmed,
      child: AppIcon(AppIcons.check, size: 20, color: p.text),
    );
    return _Section(
      title: l10n.gallerySectionListCard,
      children: [
        ListCard(
          children: [
            ListRow(
              leading: const ListRowIcon(AppIcons.chestPress),
              title: l10n.equipmentChestPress,
              subtitle: l10n.equipmentChestPressDetail,
              height: 60,
              trailing: confirmed(),
            ),
            ListRow(
              leading: const ListRowIcon(AppIcons.dumbbell),
              title: l10n.equipmentDumbbells,
              subtitle: l10n.equipmentDumbbellsDetail,
              height: 60,
              trailing: confirmed(),
            ),
            ListRow(
              leading: const ListRowIcon(AppIcons.barbell, highlighted: true),
              title: l10n.equipmentBarbell,
              subtitle: l10n.equipmentBarbellUnsure,
              height: 68,
              tone: ListRowTone.highlight,
              trailing: CompactButton(label: l10n.actionConfirm, onPressed: () {}),
            ),
          ],
        ),
        ListCard(
          children: [
            ListSummaryRow(
              icon: AppIcons.flame,
              title: l10n.planWarmup(6),
              detail: l10n.planWarmupDetail,
              trailingLabel: l10n.planAuto,
            ),
            ListRow(
              onTap: () {},
              leading: const ListRowIndex('01'),
              title: l10n.exerciseChestPress,
              subtitle: l10n.equipmentChestPress,
              subtitleSize: 12,
              trailing: ListRowValue(value: l10n.planSetsReps(3, 10), caption: l10n.weightKg(20)),
            ),
            ListRow(
              onTap: () {},
              leading: const ListRowIndex('02'),
              title: l10n.exerciseShoulderPress,
              subtitle: l10n.equipmentDumbbells,
              subtitleSize: 12,
              trailing: ListRowValue(value: l10n.planSetsReps(3, 10), caption: l10n.weightKgPerHand(6)),
            ),
            ListSummaryRow(
              icon: AppIcons.cooldown,
              title: l10n.planCooldown(4),
              detail: l10n.planCooldownDetail,
              trailingLabel: l10n.planAuto,
            ),
          ],
        ),
        _Labeled(
          label: l10n.galleryStatePressed,
          child: PressablePreview(
            child: ListCard(
              children: [
                ListRow(
                  onTap: () {},
                  leading: const ListRowIndex('01'),
                  title: l10n.exerciseChestPress,
                  subtitle: l10n.equipmentChestPress,
                  subtitleSize: 12,
                  trailing: ListRowValue(value: l10n.planSetsReps(3, 10), caption: l10n.weightKg(20)),
                ),
                ListRow(
                  onTap: () {},
                  leading: const ListRowIcon(AppIcons.barbell, highlighted: true),
                  title: l10n.equipmentBarbell,
                  subtitle: l10n.equipmentBarbellUnsure,
                  height: 68,
                  tone: ListRowTone.highlight,
                ),
              ],
            ),
          ),
        ),
        ListCard(
          children: [
            ListRow(
              title: l10n.exerciseLegPress,
              subtitle: l10n.galleryRecordDate,
              subtitleSize: 12,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.weightKg(70), style: AppTypography.numberM.withColor(p.text)),
                  const SizedBox(width: AppSpacing.s12),
                  AppTag(label: l10n.recordDelta(15)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── StatBlock ──────────────────────────────────────────────────────────────
  Widget _stats(BuildContext context, AppLocalizations l10n) {
    final p = context.palette;
    return _Section(
      title: l10n.gallerySectionStatBlock,
      children: [
        AppHeroCard(
          radius: AppRadii.hero,
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.planWeekOf(1, 8).toUpperCase(),
                      style: AppTypography.eyebrowSmall.withColor(AppColors.onDark3),
                    ),
                  ),
                  AppTag(label: l10n.planGoalStrength.toUpperCase(), size: AppTagSize.md),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                l10n.galleryPlanHeroTitle.toUpperCase(),
                style: AppTypography.displayHero.withColor(AppColors.onDark),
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
                        value: l10n.minutesShort(45),
                        caption: l10n.planPerWorkout,
                        size: StatBlockSize.small,
                      ),
                    ),
                    Expanded(
                      child: StatBlock(
                        value: '6',
                        caption: l10n.planMachinesFromGym,
                        size: StatBlockSize.small,
                      ),
                    ),
                    Expanded(
                      child: StatBlock(
                        value: l10n.levelBeginner,
                        caption: l10n.planLevel,
                        size: StatBlockSize.small,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: p.text, width: 1.5),
              bottom: BorderSide(color: p.line),
            ),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
                    child: StatBlock(value: '6', caption: l10n.progressWorkouts),
                  ),
                ),
                Expanded(
                  child: _LeftRule(
                    child: StatBlock(
                      value: '4',
                      suffix: l10n.progressWeeksSuffix,
                      caption: l10n.progressStreak,
                    ),
                  ),
                ),
                Expanded(
                  child: _LeftRule(child: StatBlock(value: '3', caption: l10n.progressNewRecords)),
                ),
              ],
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppCard(
                child: StatBlock(
                  label: l10n.galleryRecordsInDecember,
                  value: '3',
                  caption: l10n.galleryLastRecord,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: AppCard(
                child: StatBlock(
                  label: l10n.statWorkouts,
                  value: '9',
                  suffix: l10n.statOutOf(12),
                  suffixMuted: true,
                  caption: l10n.statLastFourWeeks,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── BodyMap ────────────────────────────────────────────────────────────────
  Widget _bodyMap(BuildContext context, AppLocalizations l10n) {
    final p = context.palette;
    final label = l10n.todayMusclesLabel(l10n.galleryMusclesToday);
    return _Section(
      title: l10n.gallerySectionBodyMap,
      children: [
        AppHeroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.galleryTodayWorkout.toUpperCase(),
                          style: AppTypography.displayToday.withColor(AppColors.onDark),
                        ),
                        const SizedBox(height: AppSpacing.s12),
                        MuscleLine(label: l10n.galleryMusclesToday),
                      ],
                    ),
                  ),
                  BodyMap(
                    semanticLabel: label,
                    primary: const {Muscle.quads},
                    secondary: const {Muscle.shoulders, Muscle.abs},
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s18),
              PrimaryButton.centered(
                label: l10n.workoutStart,
                icon: AppIcons.play,
                size: PrimaryButtonSize.compact,
                onPressed: () {},
              ),
              const SizedBox(height: AppSpacing.s4),
              GhostLink(label: l10n.workoutSeeExercises, compact: true, onPressed: () {}),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final (view, caption) in [(BodyView.front, l10n.bodyFront), (BodyView.back, l10n.bodyBack)])
              Column(
                children: [
                  BodyMap(
                    semanticLabel: '$caption · $label',
                    view: view,
                    primary: const {Muscle.chest, Muscle.upperBack},
                    secondary: const {Muscle.shoulders, Muscle.triceps},
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  Text(caption, style: AppTypography.micro.withColor(p.text3)),
                ],
              ),
          ],
        ),
      ],
    );
  }

  // ── ExercisePlayer ─────────────────────────────────────────────────────────
  Widget _player(BuildContext context, AppLocalizations l10n) {
    // Date demonstrative pentru „Împins umeri”: în etapa 3 vin din ExerciseMedia.
    const elbowsWindow = PlayerWindow(Duration(milliseconds: 2700), Duration(milliseconds: 240));
    return _Section(
      title: l10n.gallerySectionExercisePlayer,
      children: [
        ExercisePlayer(
          animation: const ShoulderPressMannequin(),
          index: '05',
          title: l10n.exerciseShoulderPressShort,
          dose: l10n.planSetsReps(3, 10),
          semanticLabel: l10n.playerShoulderPressDescription,
          cues: [
            PlayerCue(
              text: l10n.cueElbowsUnderWrists,
              window: elbowsWindow,
              textOrigin: const Offset(16, 186),
              leaderStart: const Offset(70, 172),
              anchor: const Offset(105, 149),
            ),
            PlayerCue(
              text: l10n.cueArmsNearlyVertical,
              window: const PlayerWindow(Duration(milliseconds: 750), Duration(milliseconds: 1500)),
              textOrigin: const Offset(16, 62),
              leaderStart: const Offset(104, 68),
              anchor: const Offset(132, 74),
            ),
          ],
          angleMarkers: [
            PlayerAngleMarker(
              label: l10n.playerAngle(90),
              window: elbowsWindow,
              center: const Offset(113, 140),
              radius: 14,
              startAngle: 0,
              sweepAngle: -math.pi / 2,
              labelOrigin: const Offset(126, 124),
            ),
          ],
        ),
      ],
    );
  }

  // ── AppTabBar ──────────────────────────────────────────────────────────────
  Widget _tabBar(BuildContext context, AppLocalizations l10n) {
    return _Section(
      title: l10n.gallerySectionTabBar,
      children: [
        MediaQuery.removePadding(
          context: context,
          removeBottom: true,
          child: AppTabBar(current: _tab, onSelected: (t) => setState(() => _tab = t)),
        ),
        _Labeled(
          label: l10n.galleryStatePressed,
          child: PressablePreview(
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: AppTabBar(current: AppTab.today, onSelected: (_) {}),
            ),
          ),
        ),
      ],
    );
  }

  // ── BottomSheet ────────────────────────────────────────────────────────────
  Widget _sheetBody(
    AppLocalizations l10n, {
    required int reason,
    required int option,
    required _Scope scope,
    required ValueChanged<int> onReason,
    required ValueChanged<int> onOption,
    required ValueChanged<_Scope> onScope,
  }) {
    final reasons = [l10n.replaceReasonBusy, l10n.replaceReasonDislike, l10n.replaceReasonDiscomfort];
    return Builder(
      builder: (context) {
        final p = context.palette;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.s14),
            Text(l10n.replaceReasonLabel.toUpperCase(), style: AppTypography.eyebrowSmall.withColor(p.text2)),
            const SizedBox(height: AppSpacing.s8),
            Wrap(
              spacing: AppSpacing.s8,
              children: [
                for (var i = 0; i < reasons.length; i++)
                  AppChip(label: reasons[i], selected: reason == i, onTap: () => onReason(i)),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            ..._replacementOptions(l10n, option, onOption),
            const SizedBox(height: AppSpacing.s14),
            SegmentedControl<_Scope>(
              semanticLabel: l10n.replaceScopeLabel,
              options: [
                SegmentedOption(value: _Scope.today, label: l10n.replaceScopeToday),
                SegmentedOption(value: _Scope.permanent, label: l10n.replaceScopePermanent),
              ],
              value: scope,
              onChanged: onScope,
            ),
          ],
        );
      },
    );
  }

  Future<void> _openSheet(BuildContext context) {
    var reason = _reason, option = _option, scope = _scope;
    return showAppBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext);
        return StatefulBuilder(
          builder: (context, setSheetState) => AppBottomSheet(
            title: l10n.replaceTitle,
            subtitle: l10n.replaceSubtitle(l10n.equipmentProfileGym),
            footer: PrimaryButton.centered(
              label: l10n.replaceWith(decapitalize(l10n.exerciseDumbbellBenchPressShort)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            child: _sheetBody(
              l10n,
              reason: reason,
              option: option,
              scope: scope,
              onReason: (v) => setSheetState(() => reason = v),
              onOption: (v) => setSheetState(() => option = v),
              onScope: (v) => setSheetState(() => scope = v),
            ),
          ),
        );
      },
    );
  }

  Widget _bottomSheet(BuildContext context, AppLocalizations l10n) {
    return _Section(
      title: l10n.gallerySectionBottomSheet,
      children: [
        SecondaryButton(label: l10n.galleryOpenSheet, onPressed: () => _openSheet(context)),
        // Previzualizare inline, peste fundalul închis al ecranului Ghidat.
        ClipRRect(
          borderRadius: AppRadii.circular(AppRadii.hero),
          child: ColoredBox(
            color: AppColors.darkBg,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s24),
              child: MediaQuery.removePadding(
                context: context,
                removeBottom: true,
                child: AppBottomSheet(
                  title: l10n.replaceTitle,
                  subtitle: l10n.replaceSubtitle(l10n.equipmentProfileGym),
                  onClose: () {},
                  footer: PrimaryButton.centered(
                    label: l10n.replaceWith(decapitalize(l10n.exerciseDumbbellBenchPressShort)),
                    onPressed: () {},
                  ),
                  child: _sheetBody(
                    l10n,
                    reason: _reason,
                    option: _option,
                    scope: _scope,
                    onReason: (v) => setState(() => _reason = v),
                    onOption: (v) => setState(() => _option = v),
                    onScope: (v) => setState(() => _scope = v),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Chat ───────────────────────────────────────────────────────────────────
  Widget _chat(BuildContext context, AppLocalizations l10n) {
    final time = DateFormat.Hm(l10n.localeName);
    String at(int h, int m) => time.format(DateTime(2026, 12, 18, h, m));
    String initials(String name) =>
        name.split(' ').where((w) => w.isNotEmpty).map((w) => w.characters.first).join();
    final activityName = l10n.galleryActivityName;
    return _Section(
      title: l10n.gallerySectionChat,
      children: [
        ChatBubble.incoming(
          author: l10n.galleryChatMentorName,
          initials: initials(l10n.galleryChatMentorName),
          time: at(8, 12),
          text: l10n.galleryChatMentorText,
          mentorLabel: l10n.communityMentor.toUpperCase(),
          onLongPress: () {},
        ),
        ChatBubble.incoming(
          author: l10n.galleryChatMemberName,
          initials: initials(l10n.galleryChatMemberName),
          time: at(8, 20),
          text: l10n.galleryChatMemberText,
          onLongPress: () {},
        ),
        ChatBubble.outgoing(
          text: l10n.galleryChatOwnText,
          time: l10n.communitySentSeen(at(8, 24)),
          onLongPress: () {},
        ),
        ActivityCard(
          initials: initials(activityName),
          title: l10n.communityFinished(activityName.split(' ').first, l10n.galleryWorkoutA),
          subtitle: l10n.communityActivityDetail(6, 2),
          actionLabel: l10n.communityCheer(12),
          onAction: () {},
        ),
        _Labeled(
          label: l10n.galleryStatePressed,
          child: PressablePreview(
            child: ActivityCard(
              initials: initials(activityName),
              title: l10n.communityFinished(activityName.split(' ').first, l10n.galleryWorkoutA),
              subtitle: l10n.communityActivityDetail(6, 2),
              actionLabel: l10n.communityCheer(12),
              onAction: () {},
            ),
          ),
        ),
      ],
    );
  }

  // ── BeforeAfterSlider ──────────────────────────────────────────────────────
  Widget _beforeAfter(BuildContext context, AppLocalizations l10n) {
    return _Section(
      title: l10n.gallerySectionBeforeAfter,
      children: [
        BeforeAfterSlider(
          semanticLabel: l10n.photosCompareLabel,
          beforeLabel: l10n.galleryBeforeDate,
          afterLabel: l10n.galleryAfterDate,
          before: const ColoredBox(
            color: AppColors.photoBeforeBg,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: BodySilhouette(color: AppColors.photoBeforeFigure, width: 200),
            ),
          ),
          after: const ColoredBox(
            color: AppColors.photoAfterBg,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: BodySilhouette(color: AppColors.photoAfterFigure, width: 200, variant: 1),
            ),
          ),
        ),
        const Row(
          children: [
            Expanded(
              child: _PhotoSlot(),
            ),
            SizedBox(width: AppSpacing.s8),
            Expanded(child: _PhotoSlot()),
            SizedBox(width: AppSpacing.s8),
            Expanded(child: _PhotoSlot()),
          ],
        ),
      ],
    );
  }
}

/// Titlul unei secțiuni + componentele ei, cu spațiu 10 între ele.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title.toUpperCase(), style: AppTypography.eyebrow.withColor(p.text3)),
          ),
          Container(
            height: 1,
            margin: const EdgeInsets.only(top: AppSpacing.s6, bottom: AppSpacing.s14),
            color: p.line,
          ),
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.s10),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Eticheta stării deasupra unei componente („Normal”, „Selectat”, „Dezactivat”).
class _Labeled extends StatelessWidget {
  const _Labeled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: AppTypography.micro.withColor(context.palette.text3)),
        const SizedBox(height: AppSpacing.s6),
        child,
      ],
    );
  }
}

/// Rând cu titlu + subtitlu + comutator (PozeCorp): 56 înălțime, separator `line`.
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.divider = false,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // 56 ca în PozeCorp; crește dacă textul se rupe pe două rânduri (text mărit, en).
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.bodyStrong.withColor(p.text)),
                  Text(subtitle, style: AppTypography.inter(size: 13).withColor(p.text2)),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          ToggleSwitch(value: value, onChanged: onChanged, semanticLabel: title),
        ],
      ),
    );
  }
}

/// Coloană cu separator stânga (statisticile din Progres).
class _LeftRule extends StatelessWidget {
  const _LeftRule({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.s14, AppSpacing.s12, 0, AppSpacing.s12),
      decoration: BoxDecoration(border: Border(left: BorderSide(color: context.palette.line))),
      child: child,
    );
  }
}

/// Slot de poză gol (PozeCorp): 150 înălțime, contur punctat simulat cu siluetă.
class _PhotoSlot extends StatelessWidget {
  const _PhotoSlot();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.circular(AppRadii.button),
        border: Border.all(color: AppColors.radioRing, width: 1.5),
      ),
      child: const BodySilhouette(color: AppColors.silhouetteStroke, filled: false),
    );
  }
}
