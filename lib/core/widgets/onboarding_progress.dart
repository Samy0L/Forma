import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../theme/theme.dart';
import 'icon_button.dart';

/// Bara de progres din onboarding: Înapoi + 6 segmente de 4 px + „n/6”.
class OnboardingProgress extends StatelessWidget {
  const OnboardingProgress({super.key, required this.step, this.total = 5, this.onBack});

  final int step;
  final int total;

  /// Implicit: `Navigator.maybePop`.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        AppBackButton(onPressed: onBack),
        const SizedBox(width: AppSpacing.s14),
        Expanded(
          child: Semantics(
            label: l10n.onboardingStepLabel(step, total),
            child: ProgressSegments(count: total, filled: step),
          ),
        ),
        const SizedBox(width: AppSpacing.s14),
        ExcludeSemantics(
          child: Text(
            l10n.onboardingStepCount(step, total),
            style: AppTypography.index.withColor(context.palette.text3),
          ),
        ),
      ],
    );
  }
}

/// Segmente de progres (4 px, rază 2, spațiu 4).
///
/// Pe fundal deschis: parcurs `ink`, rest #D8D4CB. Pe închis (Ghidat): `volt` și #33353B.
class ProgressSegments extends StatelessWidget {
  const ProgressSegments({super.key, required this.count, required this.filled});

  final int count;
  final int filled;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final done = p.isDark ? AppColors.volt : AppColors.ink;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.s4),
            Expanded(
              child: Container(
                height: AppSizes.progressSegment,
                decoration: BoxDecoration(
                  color: i < filled ? done : p.progressTodo,
                  borderRadius: AppRadii.circular(2),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
