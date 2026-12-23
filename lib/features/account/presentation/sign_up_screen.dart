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
import '../data/account_repository.dart';
import '../domain/account_models.dart';
import '../domain/account_rules.dart';
import 'account_providers.dart';
import 'account_widgets.dart';
import 'locality_search_sheet.dart';

/// ContNou (1/3): datele contului. „Continuă” duce la „Acordurile tale”.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  late final SignUpDraft _initial = ref.read(signUpDraftProvider);
  late final _firstName = TextEditingController(text: _initial.firstName);
  late final _lastName = TextEditingController(text: _initial.lastName);
  late final _email = TextEditingController(text: _initial.email);
  late final _password = TextEditingController(text: _initial.password);
  late final _phone = TextEditingController(text: _initial.phone);
  late Locality? _locality = _initial.locality;

  /// Erorile apar după primul „Continuă”, apoi se actualizează pe loc.
  bool _showProblems = false;

  @override
  void dispose() {
    for (final c in [_firstName, _lastName, _email, _password, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  SignUpDraft get _draft => SignUpDraft(
    firstName: _firstName.text,
    lastName: _lastName.text,
    email: _email.text,
    password: _password.text,
    phone: _phone.text,
    locality: _locality,
  );

  void _changed(String _) {
    ref.read(signUpDraftProvider.notifier).update(_draft);
    if (_showProblems) setState(() {});
  }

  Future<void> _chooseLocality(AccountRepository repository) async {
    final locality = await showLocalitySearch(context, repository);
    if (locality == null || !mounted) return;
    setState(() => _locality = locality);
    ref.read(signUpDraftProvider.notifier).update(_draft);
  }

  void _continue() {
    final draft = _draft;
    ref.read(signUpDraftProvider.notifier).update(draft);
    if (!draft.isValid) {
      setState(() => _showProblems = true);
      return;
    }
    FocusScope.of(context).unfocus();
    unawaited(context.push(AppRoutes.accountConsents));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final repository = ref.watch(accountRepositoryProvider);
    final problems = _showProblems ? _draft.problems : const <SignUpField, FieldProblem>{};
    String? error(SignUpField field) => fieldProblemText(l10n, field, problems[field]);
    final shownName = _firstName.text.trim().isEmpty
        ? AccountRules.communityName(l10n.signUpFirstNamePlaceholder, l10n.signUpLastNamePlaceholder)
        : AccountRules.communityName(_firstName.text, _lastName.text);
    final firstNameError = error(SignUpField.firstName);
    final lastNameError = error(SignUpField.lastName);

    return AutofillGroup(
      child: ScreenLayout(
        footerGap: AppSpacing.s20,
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PrimaryButton(label: l10n.signUpContinue, onPressed: _continue),
            const SizedBox(height: AppSpacing.s4),
            AccountSwitchLink(
              question: l10n.signUpHaveAccount,
              action: l10n.signUpHaveAccountAction,
              onPressed: () => context.pushReplacement(AppRoutes.accountSignIn),
            ),
          ],
        ),
        children: [
          OnboardingProgress(step: 1, total: 3, onBack: () => _leave(context)),
          const SizedBox(height: 22),
          ScreenTitle(title: l10n.signUpTitle, lead: l10n.signUpLead),
          const SizedBox(height: AppSpacing.s18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  label: l10n.signUpFirstName,
                  controller: _firstName,
                  placeholder: l10n.signUpFirstNamePlaceholder,
                  autofillHints: const [AutofillHints.givenName],
                  textCapitalization: TextCapitalization.words,
                  maxLength: AccountRules.nameMaxLength,
                  error: firstNameError,
                  onChanged: (value) => setState(() => _changed(value)),
                ),
              ),
              const SizedBox(width: AppSpacing.s10),
              Expanded(
                child: AppTextField(
                  label: l10n.signUpLastName,
                  labelNote: l10n.accountOptional,
                  controller: _lastName,
                  placeholder: l10n.signUpLastNamePlaceholder,
                  autofillHints: const [AutofillHints.familyName],
                  textCapitalization: TextCapitalization.words,
                  maxLength: AccountRules.nameMaxLength,
                  error: lastNameError,
                  onChanged: (value) => setState(() => _changed(value)),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(l10n.signUpCommunityName(shownName), style: AppTypography.inter(size: 12).withColor(p.text3)),
          const SizedBox(height: AppSpacing.s12),
          AppTextField(
            label: l10n.accountEmail,
            controller: _email,
            placeholder: l10n.accountEmailPlaceholder,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            maxLength: 254,
            error: error(SignUpField.email),
            onChanged: _changed,
          ),
          const SizedBox(height: AppSpacing.s12),
          AppTextField(
            label: l10n.accountPassword,
            controller: _password,
            placeholder: l10n.signUpPasswordPlaceholder,
            obscure: true,
            showPasswordLabel: l10n.accountShowPassword,
            hidePasswordLabel: l10n.accountHidePassword,
            autofillHints: const [AutofillHints.newPassword],
            maxLength: 72,
            error: error(SignUpField.password),
            onChanged: _changed,
          ),
          const SizedBox(height: AppSpacing.s12),
          AppTextField(
            label: l10n.signUpPhone,
            labelNote: l10n.signUpPhoneNote,
            controller: _phone,
            prefixText: l10n.signUpPhonePrefix,
            placeholder: l10n.signUpPhonePlaceholder,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumberNational],
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]'))],
            maxLength: 14,
            textInputAction: TextInputAction.done,
            error: error(SignUpField.phone),
            onChanged: _changed,
          ),
          const SizedBox(height: AppSpacing.s12),
          AppFieldButton(
            label: l10n.signUpLocality,
            value: _locality == null ? null : '${_locality!.name} · ${_locality!.countyName}',
            placeholder: l10n.signUpLocalityPlaceholder,
            leadingIcon: AppIcons.search,
            hint: l10n.signUpLocalityHint,
            error: error(SignUpField.locality),
            onPressed: repository == null ? null : () => unawaited(_chooseLocality(repository)),
          ),
        ],
      ),
    );
  }

  /// Înapoi (în design, la Profil): formularul se uită, ca datele să nu rămână în memorie.
  void _leave(BuildContext context) {
    ref.read(signUpDraftProvider.notifier).clear();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(ref.read(savedPlanProvider) == null ? AppRoutes.welcome : AppRoutes.profile);
    }
  }
}
