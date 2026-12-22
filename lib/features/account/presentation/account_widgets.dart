import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/account_models.dart';
import '../domain/account_rules.dart';

/// Textul unei erori de la server.
String accountFailureText(AppLocalizations l10n, AccountFailure failure) => switch (failure) {
  AccountFailure.invalidCredentials => l10n.accountFailureInvalidCredentials,
  AccountFailure.emailNotConfirmed => l10n.accountFailureEmailNotConfirmed,
  AccountFailure.weakPassword => l10n.accountFailureWeakPassword,
  AccountFailure.rateLimited => l10n.accountFailureRateLimited,
  AccountFailure.network => l10n.accountFailureNetwork,
  AccountFailure.rejected => l10n.accountFailureRejected,
  AccountFailure.linkExpired => l10n.accountFailureLinkExpired,
  AccountFailure.ageLocked => l10n.accountFailureAgeLocked,
  AccountFailure.localityTooSoon => l10n.accountFailureLocalityTooSoon,
  AccountFailure.unknown => l10n.accountFailureUnknown,
};

/// Eroarea unei operații: [AccountException] are textul ei, restul „Ceva n-a mers”.
String accountErrorText(AppLocalizations l10n, Object error) =>
    accountFailureText(l10n, error is AccountException ? error.failure : AccountFailure.unknown);

/// Textul problemei unui câmp din ContNou.
String? fieldProblemText(AppLocalizations l10n, SignUpField field, FieldProblem? problem) => switch ((field, problem)) {
  (_, null) => null,
  (SignUpField.firstName, FieldProblem.missing) => l10n.accountErrorFirstNameMissing,
  (SignUpField.firstName || SignUpField.lastName, FieldProblem.tooLong) => l10n.accountErrorNameTooLong,
  (SignUpField.firstName || SignUpField.lastName, _) => l10n.accountErrorNameInvalid,
  (SignUpField.email, FieldProblem.missing) => l10n.accountErrorEmailMissing,
  (SignUpField.email, _) => l10n.accountErrorEmailInvalid,
  (SignUpField.password, FieldProblem.missing) => l10n.accountErrorPasswordMissing,
  (SignUpField.password, _) => l10n.accountErrorPasswordShort,
  (SignUpField.phone, _) => l10n.accountErrorPhoneInvalid,
  (SignUpField.locality, _) => l10n.accountErrorLocalityMissing,
};

/// [template] cu `{nume}` înlocuite de [parts] (text îngroșat, linkuri); restul cu stilul părintelui.
List<InlineSpan> templateSpans(String template, Map<String, InlineSpan> parts) {
  final spans = <InlineSpan>[];
  final pattern = RegExp(r'\{(\w+)\}');
  var start = 0;
  for (final match in pattern.allMatches(template)) {
    final part = parts[match.group(1)];
    if (part == null) continue;
    if (match.start > start) spans.add(TextSpan(text: template.substring(start, match.start)));
    spans.add(part);
    start = match.end;
  }
  if (start < template.length) spans.add(TextSpan(text: template.substring(start)));
  return spans;
}

/// Un link subliniat într-un text (Termenii, Politica).
TextSpan linkSpan(String text, Color color, GestureRecognizer recognizer) => TextSpan(
  text: text,
  recognizer: recognizer,
  style: TextStyle(color: color, decoration: TextDecoration.underline, decorationColor: color),
);

/// Bifa din „Acordurile tale”: 24 px, rază 7, într-o zonă de atingere de 44.
///
/// - Pe card deschis: nebifată, contur 1.5 #9A968D; bifată, `ink` cu bifă `volt`.
/// - Pe card închis: nebifată, contur 1.5 #6B6E75; bifată, `volt` cu bifă `ink`.
class AccountCheckbox extends StatelessWidget {
  const AccountCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.onDark = false,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final fill = onDark ? AppColors.volt : AppColors.ink;
    final mark = onDark ? AppColors.ink : AppColors.volt;
    final border = onDark ? AppColors.placeholder : AppColors.checkboxLine;
    final onChanged = this.onChanged;
    return Pressable(
      onTap: onChanged == null ? null : () => onChanged(!value),
      feedback: PressFeedback.none,
      isButton: false,
      checked: value,
      semanticLabel: semanticLabel,
      excludeChildSemantics: true,
      child: SizedBox.square(
        dimension: AppSizes.minTouchTarget,
        child: Center(
          child: Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: value ? fill : null,
              border: value ? null : Border.all(color: border, width: 1.5),
              borderRadius: AppRadii.circular(AppRadii.checkbox),
            ),
            child: value ? AppIcon(AppIcons.check, size: 13, color: mark, strokeWidth: 3.6) : null,
          ),
        ),
      ),
    );
  }
}

/// Mesajul de eroare de deasupra butonului principal (12 [AppColors.danger], centrat).
class AccountErrorLine extends StatelessWidget {
  const AccountErrorLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s10),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTypography.inter(size: 13, lineHeight: 18).withColor(AppColors.danger),
      ),
    ),
  );
}

/// „Ai deja cont? Intră” (ContNou) și „Nu ai cont? Creează unul” (Autentificare):
/// 14 `ink2` cu acțiunea 600 `ink`, 44 înălțime (în ContNou designul are 40).
class AccountSwitchLink extends StatelessWidget {
  const AccountSwitchLink({super.key, required this.question, required this.action, required this.onPressed});

  final String question;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: onPressed,
      semanticLabel: '$question $action',
      excludeChildSemantics: true,
      child: SizedBox(
        height: AppSizes.minTouchTarget,
        child: Center(
          child: Text.rich(
            TextSpan(
              text: '$question\u00A0',
              children: [TextSpan(text: action, style: AppTypography.inter(size: 14, weight: 600).withColor(p.text))],
            ),
            style: AppTypography.inter(size: 14).withColor(p.text2),
          ),
        ),
      ),
    );
  }
}
