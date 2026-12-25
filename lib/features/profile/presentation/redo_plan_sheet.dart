import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/icons/app_icon.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/presentation/onboarding_controller.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../workout/presentation/workout_history_controller.dart';

/// Data planului în Profil și în foaie: „18 dec.” / „18 Dec”.
String planStartLabel(AppLocalizations l10n, DateTime startedOn) =>
    DateFormat('d MMM', l10n.localeName).format(startedOn);

/// „Refaci planul?” (RefaPlanul.dc.html): ce rămâne și ce se schimbă. „Refă planul” pornește pașii
/// de la Scanare cu valorile de acum; planul vechi rămâne până la salvarea celui nou. X și „Renunță”
/// închid foaia fără nicio schimbare.
class RedoPlanSheet extends ConsumerWidget {
  const RedoPlanSheet({super.key});

  static Future<void> show(BuildContext context) =>
      showAppBottomSheet<void>(context: context, builder: (_) => const RedoPlanSheet());

  void _start(BuildContext context, WidgetRef ref) {
    final plan = ref.read(savedPlanProvider);
    if (plan == null) return;
    ref.read(onboardingProvider.notifier).startRedo(plan, ref.read(workoutHistoryProvider));
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push(AppRoutes.scan);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final plan = ref.watch(savedPlanProvider);
    final itemStyle = AppTypography.small.withColor(p.text);
    final eyebrowStyle = AppTypography.eyebrowSmall.withColor(p.text2);
    return AppBottomSheet(
      title: l10n.redoPlanTitle,
      eyebrow: plan == null ? null : l10n.redoPlanEyebrow(planStartLabel(l10n, plan.startedOn)),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            key: const Key('redo-plan-confirm'),
            label: l10n.redoPlanConfirm,
            onPressed: plan == null ? null : () => _start(context, ref),
          ),
          const SizedBox(height: AppSpacing.s4),
          SizedBox(
            height: AppSizes.touchZone,
            child: GhostLink(label: l10n.redoPlanCancel, onPressed: () => Navigator.of(context).maybePop()),
          ),
        ],
      ),
      child: Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: AppSpacing.s10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.redoPlanBody, style: AppTypography.body.withColor(p.text2)),
              const SizedBox(height: AppSpacing.s16),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s14),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: AppRadii.circular(AppRadii.card),
                  border: Border.all(color: p.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.redoPlanKeeps.toUpperCase(), style: eyebrowStyle),
                    for (final text in [
                      l10n.redoPlanKeepHistory,
                      l10n.redoPlanKeepWeights,
                      l10n.redoPlanKeepSettings,
                    ]) ...[
                      const SizedBox(height: AppSpacing.s8),
                      _Item(mark: _Mark.kept, text: text, style: itemStyle),
                    ],
                    const SizedBox(height: AppSpacing.s14),
                    Container(height: 1, color: p.lineSoft),
                    const SizedBox(height: AppSpacing.s12),
                    Text(l10n.redoPlanChanges.toUpperCase(), style: eyebrowStyle),
                    const SizedBox(height: AppSpacing.s8),
                    _Item(mark: _Mark.changes, text: l10n.redoPlanChangeDetail, style: itemStyle),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Mark { kept, changes }

class _Item extends StatelessWidget {
  const _Item({required this.mark, required this.text, required this.style});

  final _Mark mark;
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final circle = switch (mark) {
      _Mark.kept => Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(color: p.text, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: const AppIcon(AppIcons.check, size: 11, color: AppColors.volt, strokeWidth: 4),
      ),
      _Mark.changes => Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: p.text, width: 1.5),
        ),
        alignment: Alignment.center,
        child: AppIcon(AppIcons.arrowRight, size: 10, color: p.text, strokeWidth: 3.4),
      ),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: circle),
        const SizedBox(width: AppSpacing.s10),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}
