import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/presentation/onboarding_l10n.dart';
import '../../plan/domain/warmup.dart';
import '../../plan/domain/weekly_plan.dart';
import '../../today/presentation/today_l10n.dart';
import 'workout_l10n.dart';

/// „Altă variantă” la cardio-ul din încălzire, din componentele de la Înlocuire: variantele din
/// echipamentul profilului și cele fără aparat ([WarmupPlanner]), cu ghidul celei alese.
///
/// Întoarce varianta sau `null` dacă foaia s-a închis fără alegere.
Future<WarmupCardio?> showWarmupSheet(BuildContext context, {required WarmupCardio current, required PlanInput input}) =>
    showAppBottomSheet<WarmupCardio>(
      context: context,
      builder: (context) => _WarmupSheet(current: current, input: input),
    );

class _WarmupSheet extends StatefulWidget {
  const _WarmupSheet({required this.current, required this.input});

  final WarmupCardio current;
  final PlanInput input;

  @override
  State<_WarmupSheet> createState() => _WarmupSheetState();
}

class _WarmupSheetState extends State<_WarmupSheet> {
  late WarmupCardio _selected = widget.current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = WarmupPlanner.options(equipment: widget.input.equipment, injuries: widget.input.injuries);
    final guide = warmupGuide(l10n, _selected);
    return AppBottomSheet(
      title: l10n.extraOtherVariant,
      subtitle: l10n.warmupSheetSubtitle(profileLabel(l10n, widget.input.profile)),
      footer: PrimaryButton.centered(
        label: l10n.warmupChoose,
        onPressed: () => Navigator.of(context).pop(_selected),
      ),
      // Pe ecranele mici, variantele și ghidul se derulează între titlu și buton.
      child: Flexible(
        child: SingleChildScrollView(
          child: Builder(
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.s14),
                Semantics(
                  container: true,
                  label: l10n.replaceOptionsLabel,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, option) in options.indexed)
                        Padding(
                          padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.s8),
                          child: ChoiceCard.radio(
                            title: warmupName(l10n, option),
                            subtitle: l10n.replaceOptionDetail(
                              option.gear?.name(l10n) ?? l10n.equipmentNone,
                              l10n.minutesShort(WarmupPlanner.cardioMinutes),
                            ),
                            selected: option == _selected,
                            onTap: () => setState(() => _selected = option),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                Text(
                  l10n.workoutHowTo.toUpperCase(),
                  style: AppTypography.eyebrowSmall.withColor(context.palette.text2),
                ),
                const SizedBox(height: AppSpacing.s4),
                StepList(steps: guide.steps),
                const SizedBox(height: AppSpacing.s8),
                InlineNote(icon: AppIcons.alert, text: '${l10n.exerciseMistakeLabel} ${guide.mistake}'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
