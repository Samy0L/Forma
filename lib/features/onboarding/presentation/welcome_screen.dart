import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/data_loss_notice.dart';
import '../../../app/locale_provider.dart';
import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/presentation/account_providers.dart';
import '../../account/presentation/pending_confirmation.dart';

/// Bun venit (Main.dc.html).
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  /// Datele salvate erau stricate și aplicația a pornit de la zero: mesajul apare o singură dată.
  late final bool _showDataLoss = ref.read(dataLossNoticeProvider).take();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final startButton = PrimaryButton(label: l10n.welcomeStart, onPressed: () => context.push(AppRoutes.goal));
    // Contul vine înaintea chestionarului, dar nu e obligatoriu (planul merge și fără el). Fără
    // server, cu un cont deja deschis sau cu unul care așteaptă confirmarea: direct chestionarul.
    final signedIn = ref.watch(accountUserProvider.select((user) => user.value?.emailConfirmed ?? false));
    final pending = ref.watch(pendingConfirmationProvider) != null;
    final offerAccount = ref.watch(accountsAvailableProvider) && !signedIn && !pending;
    final start = offerAccount
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PrimaryButton(label: l10n.welcomeCreateAccount, onPressed: () => context.push(AppRoutes.accountSignUp)),
              const SizedBox(height: AppSpacing.s8),
              SecondaryButton(
                label: l10n.welcomeHaveAccount,
                variant: SecondaryButtonVariant.subtle,
                onPressed: () => context.push(AppRoutes.accountSignIn),
              ),
              const SizedBox(height: AppSpacing.s4),
              GhostLink(
                label: l10n.welcomeWithoutAccount,
                compact: true,
                onPressed: () => context.push(AppRoutes.goal),
              ),
            ],
          )
        : startButton;
    return ScreenLayout(
      topPadding: AppSpacing.s12,
      footerGap: AppSpacing.s24,
      footer: _showDataLoss
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  liveRegion: true,
                  child: InlineNote(icon: AppIcons.alert, text: l10n.dataLossNotice),
                ),
                const SizedBox(height: AppSpacing.s14),
                start,
              ],
            )
          : start,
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
