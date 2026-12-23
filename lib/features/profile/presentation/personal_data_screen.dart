import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/data/account_repository.dart';
import '../../account/domain/account_models.dart';
import '../../account/domain/account_rules.dart';
import '../../account/presentation/account_providers.dart';
import '../../account/presentation/account_widgets.dart';

/// „Date personale” din Profil › Cont. Nu e în design: aceleași câmpuri ca în ContNou
/// (prenume, nume, telefon), emailul doar afișat, „Salvează” jos.
class PersonalDataScreen extends ConsumerStatefulWidget {
  const PersonalDataScreen({super.key});

  @override
  ConsumerState<PersonalDataScreen> createState() => _PersonalDataScreenState();
}

class _PersonalDataScreenState extends ConsumerState<PersonalDataScreen> {
  TextEditingController? _firstName;
  TextEditingController? _lastName;
  TextEditingController? _phone;
  bool _showProblems = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _firstName?.dispose();
    _lastName?.dispose();
    _phone?.dispose();
    super.dispose();
  }

  /// „+40722123456” → „722 123 456” (cum se scrie în câmp, după „+40”).
  static String _localPhone(String? phone) {
    if (phone == null || !phone.startsWith('+40')) return phone ?? '';
    final digits = phone.substring(3);
    if (digits.length != 9) return digits;
    return '${digits.substring(0, 3)} ${digits.substring(3, 6)} ${digits.substring(6)}';
  }

  void _init(AccountProfile profile) {
    _firstName ??= TextEditingController(text: profile.firstName);
    _lastName ??= TextEditingController(text: profile.lastName ?? '');
    _phone ??= TextEditingController(text: _localPhone(profile.phone));
  }

  Map<SignUpField, FieldProblem> get _problems => {
    SignUpField.firstName: ?AccountRules.firstName(_firstName!.text),
    SignUpField.lastName: ?AccountRules.lastName(_lastName!.text),
    SignUpField.phone: ?AccountRules.phone(_phone!.text),
  };

  Future<void> _save(AccountRepository repository) async {
    final l10n = AppLocalizations.of(context);
    if (_problems.isNotEmpty) {
      setState(() => _showProblems = true);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await repository.updateProfile(
        firstName: AccountRules.cleanName(_firstName!.text),
        lastName: AccountRules.cleanName(_lastName!.text),
        phone: AccountRules.phoneE164(_phone!.text) ?? '',
      );
      ref.invalidate(accountProfileProvider);
      if (mounted) _close();
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = accountErrorText(l10n, error);
      });
    }
  }

  void _close() => context.canPop() ? context.pop() : context.go(AppRoutes.profile);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final repository = ref.watch(accountRepositoryProvider);
    final profile = ref.watch(accountProfileProvider).value;
    if (profile == null) {
      return ScreenLayout(
        children: [ScreenHeader(title: l10n.personalTitle, onBack: _close)],
      );
    }
    _init(profile);
    final problems = _showProblems ? _problems : const <SignUpField, FieldProblem>{};
    String? error(SignUpField field) => fieldProblemText(l10n, field, problems[field]);

    return ScreenLayout(
      footerGap: AppSpacing.s20,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final error?) AccountErrorLine(error),
          PrimaryButton.centered(
            label: l10n.personalSave,
            onPressed: repository == null || _busy ? null : () => unawaited(_save(repository)),
          ),
        ],
      ),
      children: [
        ScreenHeader(title: l10n.personalTitle, onBack: _close),
        const SizedBox(height: AppSpacing.s20),
        Text(l10n.personalLead, style: AppTypography.body.withColor(p.text2)),
        const SizedBox(height: AppSpacing.s18),
        AppTextField(
          label: l10n.signUpFirstName,
          controller: _firstName!,
          autofillHints: const [AutofillHints.givenName],
          textCapitalization: TextCapitalization.words,
          maxLength: AccountRules.nameMaxLength,
          error: error(SignUpField.firstName),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.s12),
        AppTextField(
          label: l10n.signUpLastName,
          labelNote: l10n.accountOptional,
          controller: _lastName!,
          autofillHints: const [AutofillHints.familyName],
          textCapitalization: TextCapitalization.words,
          maxLength: AccountRules.nameMaxLength,
          error: error(SignUpField.lastName),
          hint: l10n.signUpCommunityName(AccountRules.communityName(_firstName!.text, _lastName!.text)),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.s12),
        AppTextField(
          label: l10n.signUpPhone,
          labelNote: l10n.signUpPhoneNote,
          controller: _phone!,
          prefixText: l10n.signUpPhonePrefix,
          placeholder: l10n.signUpPhonePlaceholder,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]'))],
          maxLength: 14,
          textInputAction: TextInputAction.done,
          error: error(SignUpField.phone),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.s12),
        Text(l10n.accountEmail, style: AppTypography.inter(size: 13, weight: 600).withColor(p.text)),
        const SizedBox(height: AppSpacing.s6),
        Text(profile.email, style: AppTypography.body.withColor(p.text)),
        const SizedBox(height: AppSpacing.s4),
        Text(l10n.personalEmailNote, style: AppTypography.inter(size: 12, lineHeight: 16).withColor(p.text3)),
      ],
    );
  }
}
