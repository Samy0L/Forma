import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/onboarding_answers.dart';
import 'onboarding_controller.dart';
import 'onboarding_l10n.dart';

/// Chestionar · obiectiv (Chestionar.dc.html), pasul 2 din 6.
class GoalScreen extends ConsumerWidget {
  const GoalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);
    return ScreenLayout(
      footer: PrimaryButton(label: l10n.actionContinue, onPressed: () => context.push(AppRoutes.photos)),
      children: [
        // Primul pas al chestionarului; deschis și cu `go` (după cont), „Înapoi” duce la Bun venit.
        OnboardingProgress(step: 1, onBack: () => context.canPop() ? context.pop() : context.go(AppRoutes.welcome)),
        const SizedBox(height: AppSpacing.s24),
        ScreenTitle(title: l10n.goalTitle, lead: l10n.goalLead),
        const SizedBox(height: AppSpacing.s18),
        Semantics(
          label: l10n.goalGroupLabel,
          container: true,
          explicitChildNodes: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final goal in Goal.values) ...[
                if (goal.index > 0) const SizedBox(height: AppSpacing.s8),
                ChoiceCard.numbered(
                  index: (goal.index + 1).toString().padLeft(2, '0'),
                  title: goal.title(l10n),
                  subtitle: goal.subtitle(l10n),
                  selected: state.goal == goal,
                  onTap: () => notifier.setGoal(goal),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s18),
        SectionLabel(l10n.levelQuestion, semantics: false),
        const SizedBox(height: AppSpacing.s8),
        SegmentedControl<ExperienceLevel>(
          semanticLabel: l10n.levelQuestion,
          value: state.level,
          onChanged: notifier.setLevel,
          options: [
            for (final level in ExperienceLevel.values) SegmentedOption(value: level, label: level.label(l10n)),
          ],
        ),
        const SizedBox(height: AppSpacing.s14),
        SectionLabel(l10n.sexQuestion, semantics: false),
        const SizedBox(height: AppSpacing.s8),
        _ChoicePills<Sex>(
          semanticLabel: l10n.sexQuestion,
          value: state.sex,
          onChanged: notifier.setSex,
          options: {
            for (final sex in const [Sex.female, Sex.male, Sex.unspecified]) sex: sex.label(l10n),
          },
        ),
        const SizedBox(height: AppSpacing.s2),
        Text(l10n.sexNote, style: AppTypography.caption.withColor(context.palette.text2)),
        const SizedBox(height: AppSpacing.s14),
        SectionLabel(l10n.focusQuestion, semantics: false),
        const SizedBox(height: AppSpacing.s8),
        _ChoicePills<TrainingFocus>(
          semanticLabel: l10n.focusQuestion,
          value: state.focus,
          onChanged: notifier.setFocus,
          options: {for (final focus in TrainingFocus.values) focus: focus.label(l10n)},
        ),
        const SizedBox(height: AppSpacing.s14),
        SectionLabel(l10n.sessionLengthLabel, semantics: false),
        const SizedBox(height: AppSpacing.s8),
        Semantics(
          label: l10n.sessionLengthLabel,
          container: true,
          explicitChildNodes: true,
          child: Row(
            children: [
              for (final length in SessionLength.values) ...[
                if (length.index > 0) const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: AppChip(
                    label: l10n.minutesShort(length.minutes),
                    size: AppChipSize.tile,
                    selected: state.sessionLength == length,
                    onTap: () => notifier.setSessionLength(length),
                  ),
                ),
              ],
            ],
          ),
        ),
        // 12 în design, plus 3 (hotărârea din 24.12.2026): zona de 48 a rândului de 22 trece cu 13
        // deasupra lui, iar cea a duratei cu 2 sub ea; zona de 44 din layout adaugă deja 11.
        const SizedBox(height: AppSpacing.s12 + 3 - 11),
        InlineAction(
          label: state.injuries.isEmpty
              ? l10n.injuriesAdd
              : l10n.injuriesSummary(bodyAreaList(l10n, state.injuries)),
          icon: state.injuries.isEmpty ? AppIcons.plus : AppIcons.alert,
          onPressed: () => showAppBottomSheet<void>(
            context: context,
            builder: (context) => const InjuriesSheet(),
          ),
        ),
      ],
    );
  }
}

/// O alegere din câteva opțiuni cu etichete lungi („Prefer să nu spun”): pastile care trec
/// pe rândul următor, în loc de un control segmentat care le-ar tăia.
class _ChoicePills<T> extends StatelessWidget {
  const _ChoicePills({
    required this.semanticLabel,
    required this.value,
    required this.onChanged,
    required this.options,
  });

  final String semanticLabel;
  final T value;
  final ValueChanged<T> onChanged;
  final Map<T, String> options;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    container: true,
    explicitChildNodes: true,
    // Între rânduri, 4 px în plus față de design (hotărârea din 24.12.2026): zonele de 48 ale
    // pastilelor de 36 se ating, fără să se suprapună.
    child: Wrap(
      spacing: AppSpacing.s8,
      runSpacing: AppSpacing.s4,
      children: [
        for (final MapEntry(key: option, value: label) in options.entries)
          AppChip(label: label, selected: option == value, onTap: () => onChanged(option)),
      ],
    ),
  );
}

/// Foaia „Accidentări sau dureri”: zonele bifate ajung în generator, care ocolește
/// exercițiile care le solicită.
class InjuriesSheet extends ConsumerStatefulWidget {
  const InjuriesSheet({super.key});

  @override
  ConsumerState<InjuriesSheet> createState() => _InjuriesSheetState();
}

class _InjuriesSheetState extends ConsumerState<InjuriesSheet> {
  late final Set<BodyArea> _selected = {...ref.read(onboardingProvider).injuries};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppBottomSheet(
      title: l10n.injuriesSheetTitle,
      subtitle: l10n.injuriesSheetSubtitle,
      footer: PrimaryButton.centered(
        label: l10n.actionDone,
        onPressed: () {
          ref.read(onboardingProvider.notifier).setInjuries(_selected);
          Navigator.of(context).pop();
        },
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s10),
        child: Semantics(
          label: l10n.injuriesGroupLabel,
          container: true,
          explicitChildNodes: true,
          child: Wrap(
            spacing: AppSpacing.s8,
            children: [
              for (final area in BodyArea.values)
                AppChip(
                  // Rândurile se ating (fără spațiu între locurile de 44): zona rămâne de 44 în înălțime;
                  // 48 ar cere 4 px între rânduri (TODO, ținte de 48).
                  touchZone: const Size(AppSizes.touchZone, 0),
                  label: area.label(l10n),
                  role: AppChipRole.toggle,
                  selected: _selected.contains(area),
                  onTap: () => setState(() => _selected.contains(area) ? _selected.remove(area) : _selected.add(area)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
