import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../sync/presentation/account_binding.dart';
import '../../sync/presentation/health_sync_controller.dart';
import '../data/account_repository.dart';
import '../domain/account_rules.dart';
import 'account_widgets.dart';

/// Autentificare: email + parolă; „Ai uitat parola?” deschide cardul „Resetează parola”.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, this.linkExpired = false});

  /// Deschis după un link din email expirat sau deja folosit.
  final bool linkExpired;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _showReset = false;
  bool _busy = false;
  bool _showProblems = false;
  String? _error;

  /// Emailul la care a plecat linkul de resetare.
  String? _resetSentTo;

  @override
  void initState() {
    super.initState();
    if (widget.linkExpired) _showReset = true;
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn(AccountRepository repository) async {
    final l10n = AppLocalizations.of(context);
    if (AccountRules.email(_email.text) != null || _password.text.isEmpty) {
      setState(() => _showProblems = true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await repository.signIn(email: AccountRules.cleanEmail(_email.text), password: _password.text);
      TextInput.finishAutofillContext();
      // Pe telefon sunt datele altui cont: întâi alegerea (datele nu se amestecă).
      final binding = await ref.read(accountBindingProvider.notifier).check();
      if (binding == AccountBinding.conflict) {
        if (mounted) context.go(AppRoutes.accountSwitch);
        return;
      }
      // Telefon nou: planul și istoricul vin din cont (doar cu acordul pentru sănătate).
      if (ref.read(savedPlanProvider) == null) {
        await ref
            .read(healthSyncProvider.notifier)
            .syncNow()
            .timeout(const Duration(seconds: 15), onTimeout: () => HealthSyncState.failed);
      }
      // Planul a venit din cont: Azi. Altfel chestionarul (fără plan, Azi ar duce la Bun venit).
      if (mounted) context.go(ref.read(savedPlanProvider) == null ? AppRoutes.goal : AppRoutes.today);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = accountErrorText(l10n, error);
      });
    }
  }

  Future<void> _sendReset(AccountRepository repository) async {
    final l10n = AppLocalizations.of(context);
    if (AccountRules.email(_email.text) != null) {
      setState(() => _showProblems = true);
      return;
    }
    final email = AccountRules.cleanEmail(_email.text);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await repository.sendPasswordReset(email);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _resetSentTo = email;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = accountErrorText(l10n, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final repository = ref.watch(accountRepositoryProvider);
    final emailProblem = _showProblems ? AccountRules.email(_email.text) : null;
    final passwordMissing = _showProblems && !_showReset && _password.text.isEmpty;
    final error = _error ?? (widget.linkExpired && _resetSentTo == null ? l10n.accountFailureLinkExpired : null);

    return AutofillGroup(
      child: ScreenLayout(
        footerGap: AppSpacing.s20,
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (error != null) AccountErrorLine(error),
            PrimaryButton(
              label: l10n.signInSubmit,
              onPressed: repository == null || _busy ? null : () => unawaited(_signIn(repository)),
            ),
            const SizedBox(height: AppSpacing.s4),
            AccountSwitchLink(
              question: l10n.signInNoAccount,
              action: l10n.signInNoAccountAction,
              onPressed: () => context.pushReplacement(AppRoutes.accountSignUp),
            ),
          ],
        ),
        children: [
          Row(
            children: [
              AppBackButton(onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.welcome)),
              Expanded(
                child: Center(child: BrandLogo(name: l10n.appTitle, small: true)),
              ),
              const SizedBox(width: AppSizes.minTouchTarget),
            ],
          ),
          const SizedBox(height: 40),
          Semantics(
            header: true,
            child: Text(l10n.signInTitle.toUpperCase(), style: AppTypography.displaySignIn.withColor(p.text)),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(l10n.signInLead, style: AppTypography.body.withColor(p.text2)),
          const SizedBox(height: AppSpacing.s24),
          AppTextField(
            label: l10n.accountEmail,
            controller: _email,
            placeholder: l10n.accountEmailPlaceholder,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            maxLength: 254,
            error: fieldProblemText(l10n, SignUpField.email, emailProblem),
            onChanged: (_) => setState(() {}),
          ),
          // Rândul etichetei are 48 („Ai uitat parola?” și 4 px dedesubt): fără spațiul de 12.
          AppTextField(
            label: l10n.accountPassword,
            labelAction: _ForgotToggle(
              label: l10n.signInForgot,
              expanded: _showReset,
              onPressed: () => setState(() => _showReset = !_showReset),
            ),
            controller: _password,
            placeholder: l10n.signInPasswordPlaceholder,
            obscure: true,
            showPasswordLabel: l10n.accountShowPassword,
            hidePasswordLabel: l10n.accountHidePassword,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.done,
            maxLength: 72,
            error: passwordMissing ? l10n.accountErrorPasswordMissing : null,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) {
              if (repository != null && !_busy) unawaited(_signIn(repository));
            },
          ),
          if (_showReset) ...[
            const SizedBox(height: AppSpacing.s14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s14),
              decoration: BoxDecoration(
                color: p.surface,
                border: Border.all(color: p.line),
                borderRadius: AppRadii.circular(AppRadii.card),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.signInResetTitle, style: AppTypography.bodyStrong.withColor(p.text)),
                  const SizedBox(height: AppSpacing.s4),
                  Semantics(
                    liveRegion: _resetSentTo != null,
                    child: Text(
                      _resetSentTo == null ? l10n.signInResetBody : l10n.signInResetSent(_resetSentTo!),
                      style: AppTypography.small.withColor(p.text2),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s10),
                  _OutlinedSmallButton(
                    label: l10n.signInResetSend,
                    onPressed: repository == null || _busy ? null : () => unawaited(_sendReset(repository)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// „Ai uitat parola?”: 13/600 subliniat. În design are 32 de înălțime cu margin -8; aici are
/// locul întreg (44) plus 4 px dedesubt, iar rândul etichetei crește în locul spațiilor din jur.
class _ForgotToggle extends StatelessWidget {
  const _ForgotToggle({required this.label, required this.expanded, required this.onPressed});

  final String label;
  final bool expanded;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      expanded: expanded,
      // Sub rând, 4 px în plus față de design (hotărârea din 25.12.2026). Zona de 48 crește doar în
      // jos, în spațiul acesta: deasupra e direct câmpul emailului, dedesubt câmpul parolei.
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.s4),
        child: Pressable(
          onTap: onPressed,
          touchZoneAlignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(left: AppSpacing.s8),
            child: SizedBox(
              height: AppSizes.minTouchTarget,
              child: Center(
                child: Text(
                  label,
                  style: AppTypography.inter(
                    size: 13,
                    weight: 600,
                  ).withColor(p.text).copyWith(decoration: TextDecoration.underline, decorationColor: p.text),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// „Trimite linkul”: 44, padding 16, rază 12, contur 1.5 `ink`, 14/600.
class _OutlinedSmallButton extends StatelessWidget {
  const _OutlinedSmallButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable.builder(
      onTap: onPressed,
      builder: (context, pressed) => Container(
        height: AppSizes.minTouchTarget,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
        decoration: BoxDecoration(
          color: pressed ? p.pressedFill : null,
          border: Border.all(color: p.text, width: 1.5),
          borderRadius: AppRadii.circular(AppRadii.control),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [Text(label, style: AppTypography.inter(size: 14, weight: 600).withColor(p.text))],
        ),
      ),
    );
  }
}
