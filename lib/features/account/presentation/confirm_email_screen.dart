import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/device/email_app.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../data/account_repository.dart';
import '../domain/account_models.dart';
import 'account_providers.dart';
import 'account_widgets.dart';
import 'pending_confirmation.dart';

/// ConfirmaEmail (3/3). Contul e deja creat: când linkul din email deschide aplicația și contul
/// e confirmat, ecranul trece singur la Azi.
///
/// După [PendingConfirmation.lifetime] fără confirmare, contul nu mai există pe server: ecranul spune
/// că linkul a expirat și oferă „Creează contul din nou” (planul și istoricul rămân pe telefon).
class ConfirmEmailScreen extends ConsumerStatefulWidget {
  const ConfirmEmailScreen({super.key, this.linkFailed = false});

  /// Am ajuns aici dintr-un link de confirmare expirat sau deja folosit.
  final bool linkFailed;

  /// Cât trebuie așteptat între două emailuri (ca `max_frequency` din config.jsonc).
  static const Duration resendDelay = Duration(seconds: 60);

  @override
  ConsumerState<ConfirmEmailScreen> createState() => _ConfirmEmailScreenState();
}

class _ConfirmEmailScreenState extends ConsumerState<ConfirmEmailScreen> {
  Timer? _timer;
  int _secondsLeft = ConfirmEmailScreen.resendDelay.inSeconds;
  bool _sending = false;
  String? _message;
  bool _messageIsError = false;

  /// Nota despre linkul eșuat rămâne până la primul „Retrimite emailul”.
  late bool _showLinkFailed = widget.linkFailed;

  @override
  void initState() {
    super.initState();
    // După un link eșuat, „Retrimite emailul” e disponibil imediat.
    if (widget.linkFailed) {
      _secondsLeft = 0;
    } else {
      _startCountdown();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _secondsLeft = ConfirmEmailScreen.resendDelay.inSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  Future<void> _resend(AccountRepository repository, String email) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _sending = true;
      _message = null;
      _showLinkFailed = false;
    });
    try {
      await repository.resendConfirmation(email);
      if (!mounted) return;
      await ref.read(pendingConfirmationProvider.notifier).resent();
      if (!mounted) return;
      setState(() {
        _message = l10n.confirmResent;
        _messageIsError = false;
        _startCountdown();
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _message = accountErrorText(l10n, error);
        _messageIsError = true;
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _openEmail() async {
    final l10n = AppLocalizations.of(context);
    final opened = await ref.read(emailAppProvider).open();
    if (!opened && mounted) {
      setState(() {
        _message = l10n.confirmOpenEmailFailed;
        _messageIsError = true;
      });
    }
  }

  void _back(bool hasPlan) {
    if (!hasPlan) {
      context.go(AppRoutes.welcome);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profile);
    }
  }

  /// Contul vechi e uitat, ContNou se deschide cu emailul lui; „Înapoi” de acolo nu mai trece pe aici.
  void _recreate() {
    final forgetting = forgetExpiredAccount(ref);
    context.pushReplacement(AppRoutes.accountSignUp);
    unawaited(forgetting);
  }

  /// „Linkul a expirat”: contul neconfirmat a fost șters de pe server.
  Widget _expired(BuildContext context, String email, bool hasPlan) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return ScreenLayout(
      footerGap: AppSpacing.s20,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton.centered(label: l10n.confirmExpiredRecreate, onPressed: _recreate),
          const SizedBox(height: AppSpacing.s8),
          SecondaryButton(
            label: l10n.confirmExpiredLater,
            variant: SecondaryButtonVariant.subtle,
            height: 48,
            onPressed: () => _back(hasPlan),
          ),
        ],
      ),
      children: [
        OnboardingProgress(step: 3, total: 3, onBack: () => _back(hasPlan)),
        const SizedBox(height: 56),
        const Align(alignment: AlignmentDirectional.centerStart, child: _MailTile(expired: true)),
        const SizedBox(height: 28),
        Semantics(
          header: true,
          child: Text(l10n.confirmExpiredTitle.toUpperCase(), style: AppTypography.displayConfirm.withColor(p.text)),
        ),
        const SizedBox(height: AppSpacing.s10),
        Text.rich(
          TextSpan(
            children: templateSpans(l10n.confirmExpiredBody('{email}'), {
              'email': TextSpan(text: email, style: AppTypography.inter(size: 16, weight: 600).withColor(p.text)),
            }),
          ),
          style: AppTypography.inter(size: 16, lineHeight: 23).withColor(p.text2),
        ),
        const SizedBox(height: AppSpacing.s14),
        Row(
          children: [
            AppIcon(AppIcons.info, size: 16, color: p.text2),
            const SizedBox(width: AppSpacing.s10),
            Expanded(
              child: Text(
                l10n.confirmExpiredNote,
                style: AppTypography.inter(size: 13, lineHeight: 18).withColor(p.text2),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final repository = ref.watch(accountRepositoryProvider);
    final draftEmail = ref.watch(signUpDraftProvider.select((d) => d.email.trim().toLowerCase()));
    // După o repornire (sau din bannerul de pe Azi) ciorna nu mai există: emailul salvat.
    final email = draftEmail.isNotEmpty ? draftEmail : (ref.watch(pendingConfirmationProvider)?.email ?? '');
    // Prima pornire: contul vine înaintea planului, care se face fără să aștepte confirmarea.
    final hasPlan = ref.watch(savedPlanProvider) != null;
    ref.listen<AsyncValue<AccountUser?>>(accountUserProvider, (_, next) {
      if (next.value?.emailConfirmed ?? false) {
        ref.read(signUpDraftProvider.notifier).clear();
        context.go(ref.read(savedPlanProvider) == null ? AppRoutes.goal : AppRoutes.today);
      }
    });
    if (pendingConfirmationExpired(ref)) {
      return _expired(context, ref.watch(pendingConfirmationProvider)!.email, hasPlan);
    }
    final waiting = _secondsLeft > 0;
    final time = '${_secondsLeft ~/ 60}:${(_secondsLeft % 60).toString().padLeft(2, '0')}';
    final message = _message ?? (_showLinkFailed ? l10n.confirmLinkFailed : null);
    final messageIsError = _message == null ? _showLinkFailed : _messageIsError;

    return ScreenLayout(
      footerGap: AppSpacing.s20,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (message != null)
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s10),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppTypography.inter(
                    size: 13,
                    lineHeight: 18,
                  ).withColor(messageIsError ? AppColors.danger : p.text2),
                ),
              ),
            ),
          if (hasPlan)
            PrimaryButton.centered(label: l10n.confirmOpenEmail, onPressed: () => unawaited(_openEmail()))
          else ...[
            PrimaryButton.centered(label: l10n.confirmContinuePlan, onPressed: () => context.go(AppRoutes.goal)),
            const SizedBox(height: AppSpacing.s8),
            SecondaryButton(label: l10n.confirmOpenEmail, height: 48, onPressed: () => unawaited(_openEmail())),
          ],
          const SizedBox(height: AppSpacing.s8),
          SecondaryButton(
            label: waiting ? l10n.confirmResendIn(time) : l10n.confirmResend,
            variant: SecondaryButtonVariant.subtle,
            height: 48,
            onPressed: waiting || _sending || repository == null || email.isEmpty
                ? null
                : () => unawaited(_resend(repository, email)),
          ),
          const SizedBox(height: AppSpacing.s8),
          GhostLink(
            label: l10n.confirmWrongAddress,
            compact: true,
            onPressed: () => context.go(AppRoutes.accountSignUp),
          ),
        ],
      ),
      children: [
        // Contul e creat: „Înapoi” nu mai duce la acorduri, ci acolo de unde a pornit (Bun venit
        // la prima pornire, altfel Profil sau Azi).
        OnboardingProgress(step: 3, total: 3, onBack: () => _back(hasPlan)),
        const SizedBox(height: 56),
        const Align(alignment: AlignmentDirectional.centerStart, child: _MailTile()),
        const SizedBox(height: 28),
        Semantics(
          header: true,
          child: Text(l10n.confirmTitle.toUpperCase(), style: AppTypography.displayConfirm.withColor(p.text)),
        ),
        const SizedBox(height: AppSpacing.s10),
        Text.rich(
          TextSpan(
            children: templateSpans(l10n.confirmBody('{email}'), {
              'email': TextSpan(text: email, style: AppTypography.inter(size: 16, weight: 600).withColor(p.text)),
            }),
          ),
          style: AppTypography.inter(size: 16, lineHeight: 23).withColor(p.text2),
        ),
        const SizedBox(height: AppSpacing.s20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s14),
          decoration: BoxDecoration(
            color: p.surface,
            border: Border.all(color: p.line),
            borderRadius: AppRadii.circular(AppRadii.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, step) in [l10n.confirmStep1, l10n.confirmStep2, l10n.confirmStep3].indexed) ...[
                if (i > 0) const SizedBox(height: AppSpacing.s10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 14, child: Text('${i + 1}', style: AppTypography.index.withColor(p.text3))),
                    const SizedBox(width: AppSpacing.s10),
                    Expanded(child: Text(step, style: AppTypography.smallTight.withColor(p.text))),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s14),
        Row(
          children: [
            AppIcon(AppIcons.info, size: 16, color: p.text2),
            const SizedBox(width: AppSpacing.s10),
            Expanded(
              child: Text(l10n.confirmOffline, style: AppTypography.inter(size: 13, lineHeight: 18).withColor(p.text2)),
            ),
          ],
        ),
      ],
    );
  }
}

/// Plicul din ConfirmaEmail: 112 px, rază 28, `ink`, cu bifa `volt` în colț (32 px, contur 3 `bg`).
class _MailTile extends StatelessWidget {
  const _MailTile({this.expired = false});

  /// Linkul a expirat: plicul fără bifă.
  final bool expired;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 112,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.circular(AppRadii.sheet)),
              alignment: Alignment.center,
              child: const AppIcon(AppIcons.mail, size: 60, color: AppColors.onDark),
            ),
            if (!expired)
              Positioned(
                right: -8,
                top: -8,
                child: Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.volt,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.background, width: 3),
                  ),
                  child: const AppIcon(AppIcons.check, size: 14, color: AppColors.ink, strokeWidth: 3.4),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
