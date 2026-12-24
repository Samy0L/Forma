import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../exercise/presentation/exercise_l10n.dart';
import '../../plan/domain/exercise.dart';
import '../../plan/domain/plan_generator.dart';
import '../../plan/domain/plan_replacements.dart';
import '../../plan/domain/weekly_plan.dart';
import '../../plan/presentation/plan_l10n.dart';
import '../../today/presentation/today_l10n.dart';
import '../domain/replacement_finder.dart';

/// Ce s-a ales în Înlocuire.
class ReplacementChoice {
  const ReplacementChoice(this.exercise, this.scope, {this.rank = 1});

  final ExerciseId exercise;
  final ReplacementScope scope;

  /// A câta variantă din listă (1 = prima propusă), pentru statistici.
  final int rank;
}

/// Înlocuire (Inlocuire.dc.html): motivul, cel mult 3 variante cu echipamentul profilului activ
/// și aceiași mușchi, apoi „Doar azi” (sau [onceLabel]) / „Permanent în plan”.
///
/// Întoarce alegerea sau `null` dacă foaia s-a închis fără ea.
Future<ReplacementChoice?> showReplacementSheet(
  BuildContext context, {
  required ExerciseId current,
  required Set<ExerciseId> inSession,
  required PlanInput input,
  required String onceLabel,
  ReplacementReason initialReason = ReplacementReason.busy,
  bool allowPermanent = true,
}) {
  return showAppBottomSheet<ReplacementChoice>(
    context: context,
    builder: (context) => _ReplacementSheet(
      current: current,
      inSession: inSession,
      input: input,
      onceLabel: onceLabel,
      initialReason: initialReason,
      allowPermanent: allowPermanent,
    ),
  );
}

class _ReplacementSheet extends StatefulWidget {
  const _ReplacementSheet({
    required this.current,
    required this.inSession,
    required this.input,
    required this.onceLabel,
    required this.initialReason,
    required this.allowPermanent,
  });

  final ExerciseId current;
  final Set<ExerciseId> inSession;
  final PlanInput input;
  final String onceLabel;
  final ReplacementReason initialReason;

  /// `false` la antrenamentul în plus: nu e în plan, deci „Permanent în plan” n-are sens.
  final bool allowPermanent;

  @override
  State<_ReplacementSheet> createState() => _ReplacementSheetState();
}

class _ReplacementSheetState extends State<_ReplacementSheet> {
  late ReplacementReason _reason = widget.initialReason;
  late List<ReplacementOption> _options = _find();
  int _selected = 0;
  ReplacementScope _scope = ReplacementScope.once;

  List<ReplacementOption> _find() => ReplacementFinder.find(
    current: widget.current,
    inSession: widget.inSession,
    equipment: widget.input.equipment,
    injuries: widget.input.injuries,
    reason: _reason,
  );

  void _pickReason(ReplacementReason reason) => setState(() {
    _reason = reason;
    _options = _find();
    _selected = 0;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chosen = _options.isEmpty ? null : _options[_selected].exercise;
    return AppBottomSheet(
      title: l10n.replaceTitle,
      subtitle: l10n.replaceSubtitle(profileLabel(l10n, widget.input.profile)),
      footer: PrimaryButton.centered(
        label: chosen == null ? l10n.replaceAction : l10n.replaceWith(decapitalize(chosen.id.shortName(l10n))),
        // Numele lungi nu încap: butonul spune doar „Înlocuiește” (varianta aleasă e bifată mai sus).
        compactLabel: l10n.replaceAction,
        onPressed: chosen == null
            ? null
            : () => Navigator.of(context).pop(ReplacementChoice(chosen.id, _scope, rank: _selected + 1)),
      ),
      // Pe ecranele mici, variantele se derulează între titlu și buton.
      child: Flexible(
        child: SingleChildScrollView(
          child: Builder(
            builder: (context) {
              final p = context.palette;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.s14),
                  Text(l10n.replaceReasonLabel.toUpperCase(), style: AppTypography.eyebrowSmall.withColor(p.text2)),
                  const SizedBox(height: AppSpacing.s8),
                  Semantics(
                    container: true,
                    label: l10n.replaceReasonLabel,
                    child: Wrap(
                      spacing: AppSpacing.s8,
                      children: [
                        for (final reason in ReplacementReason.values)
                          AppChip(
                            // Rândurile de motive se ating (fără spațiu între locurile de 44): zona rămâne de 44
                            // în înălțime; 48 ar cere 4 px între rânduri (TODO, ținte de 48).
                            touchZone: const Size(AppSizes.touchZone, 0),
                            label: switch (reason) {
                              ReplacementReason.busy => l10n.replaceReasonBusy,
                              ReplacementReason.dislike => l10n.replaceReasonDislike,
                              ReplacementReason.discomfort => l10n.replaceReasonDiscomfort,
                            },
                            selected: reason == _reason,
                            onTap: () => _pickReason(reason),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  if (_options.isEmpty)
                    InlineNote(icon: AppIcons.info, style: InlineNoteStyle.body, text: l10n.replaceNone)
                  else
                    Semantics(
                      container: true,
                      label: l10n.replaceOptionsLabel,
                      child: Column(
                        children: [
                          for (final (i, option) in _options.indexed)
                            Padding(
                              padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.s8),
                              child: ChoiceCard.radio(
                                title: option.exercise.name(l10n),
                                subtitle: _detail(l10n, option.exercise),
                                detail: MuscleLine(label: _muscles(l10n, option.exercise)),
                                badge: option.closest ? l10n.replaceClosest.toUpperCase() : null,
                                selected: i == _selected,
                                onTap: () => setState(() => _selected = i),
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (widget.allowPermanent) ...[
                  const SizedBox(height: AppSpacing.s14),
                  SegmentedControl<ReplacementScope>(
                    semanticLabel: l10n.replaceScopeLabel,
                    options: [
                      SegmentedOption(value: ReplacementScope.once, label: widget.onceLabel),
                      SegmentedOption(value: ReplacementScope.permanent, label: l10n.replaceScopePermanent),
                    ],
                    value: _scope,
                    onChanged: (scope) => setState(() => _scope = scope),
                  ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// „Gantere · 2 × 8 kg”, „Fără aparat · 3 × 8”: aparatul și cu ce ai începe.
  String _detail(AppLocalizations l10n, Exercise exercise) {
    final planned = PlanGenerator.planExercise(exercise, widget.input);
    final load = planned.load is WeightLoad ? loadLabel(l10n, planned.load) : doseLabel(l10n, planned.prescription);
    return l10n.replaceOptionDetail(exercise.gearLabel(l10n), load);
  }

  /// „Piept · umeri (deltoid), triceps”: mușchii principali, apoi cei secundari.
  static String _muscles(AppLocalizations l10n, Exercise exercise) {
    final primary = capitalize(exercise.primaryMuscles.map((m) => m.label(l10n)).join(', '));
    final secondary = exercise.secondaryMuscles.difference(exercise.primaryMuscles);
    if (secondary.isEmpty) return primary;
    return l10n.replaceMuscles(primary, secondary.map((m) => m.label(l10n)).join(', '));
  }
}
