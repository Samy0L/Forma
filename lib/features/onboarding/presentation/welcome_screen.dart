import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/locale_provider.dart';
import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';

/// Bun venit (Main.dc.html).
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return ScreenLayout(
      topPadding: AppSpacing.s12,
      footerGap: AppSpacing.s24,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(label: l10n.welcomeStart, onPressed: () => context.push(AppRoutes.goal)),
          const SizedBox(height: AppSpacing.s4),
          GhostLink(label: l10n.welcomeHaveAccount, onPressed: () => context.push(AppRoutes.today)),
        ],
      ),
      children: [
        Row(
          children: [
            BrandLogo(name: l10n.appTitle),
            const Spacer(),
            Pressable(
              onTap: () => ref.read(localeProvider.notifier).toggle(),
              semanticLabel: l10n.languageToggleLabel,
              excludeChildSemantics: true,
              child: AppPill(label: l10n.languageToggle),
            ),
          ],
        ),
        // 32 în design, din care 6 sunt deja în zona de atingere a pastilei (44 față de 32).
        const SizedBox(height: AppSpacing.s32 - 6),
        Semantics(
          header: true,
          child: Text(l10n.welcomeTitle.toUpperCase(), style: AppTypography.displayWelcome.withColor(p.text)),
        ),
        const SizedBox(height: AppSpacing.s12),
        Text(l10n.welcomeLead, style: AppTypography.lead.withColor(p.text2)),
        const SizedBox(height: AppSpacing.s20),
        RecognitionHero(
          label: l10n.welcomeHeroLabel,
          result: l10n.equipmentAdjustableDumbbells,
          resultDetail: l10n.welcomeHeroDetail,
        ),
        const SizedBox(height: AppSpacing.s14),
        StepList(steps: [l10n.welcomeStep1, l10n.welcomeStep2, l10n.welcomeStep3]),
      ],
    );
  }
}
