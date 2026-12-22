import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/account_repository.dart';
import '../domain/account_rules.dart';
import 'account_widgets.dart';

/// „Parolă nouă”, după linkul de resetare din email. Nu e în design: urmează Autentificare
/// (antet cu sigla, titlu 44, un câmp, butonul principal jos).
class NewPasswordScreen extends ConsumerStatefulWidget {
  const NewPasswordScreen({super.key});

  @override
  ConsumerState<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends ConsumerState<NewPasswordScreen> {
  final _password = TextEditingController();
  bool _showProblems = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _save(AccountRepository repository) async {
    final l10n = AppLocalizations.of(context);
    if (AccountRules.password(_password.text) != null) {
      setState(() => _showProblems = true);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await repository.updatePassword(_password.text);
      TextInput.finishAutofillContext();
      if (mounted) context.go(AppRoutes.today);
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
    final problem = _showProblems ? AccountRules.password(_password.text) : null;
    return AutofillGroup(
      child: ScreenLayout(
        footerGap: AppSpacing.s20,
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error case final error?) AccountErrorLine(error),
            PrimaryButton(
              label: l10n.newPasswordSave,
              onPressed: repository == null || _busy ? null : () => unawaited(_save(repository)),
            ),
          ],
        ),
        children: [
          Row(
            children: [
              AppBackButton(onPressed: () => context.go(AppRoutes.today)),
              Expanded(
                child: Center(child: BrandLogo(name: l10n.appTitle, small: true)),
              ),
              const SizedBox(width: AppSizes.minTouchTarget),
            ],
          ),
          const SizedBox(height: 40),
          Semantics(
            header: true,
            child: Text(l10n.newPasswordTitle.toUpperCase(), style: AppTypography.displaySignIn.withColor(p.text)),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(l10n.newPasswordLead, style: AppTypography.body.withColor(p.text2)),
          const SizedBox(height: AppSpacing.s24),
          AppTextField(
            label: l10n.newPasswordLabel,
            controller: _password,
            placeholder: l10n.signUpPasswordPlaceholder,
            obscure: true,
            showPasswordLabel: l10n.accountShowPassword,
            hidePasswordLabel: l10n.accountHidePassword,
            autofillHints: const [AutofillHints.newPassword],
            textInputAction: TextInputAction.done,
            maxLength: 72,
            error: fieldProblemText(l10n, SignUpField.password, problem),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) {
              if (repository != null && !_busy) unawaited(_save(repository));
            },
          ),
        ],
      ),
    );
  }
}
