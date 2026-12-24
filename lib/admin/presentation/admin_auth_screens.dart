import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../data/admin_auth.dart';
import '../domain/qr_matrix.dart';
import 'admin_qr_code.dart';
import 'admin_providers.dart';
import 'admin_widgets.dart';

/// Pătratul `volt` cu contur, „FORMA” și „Administrare” (bara de sus din Admin.dc.html).
class AdminLogo extends StatelessWidget {
  const AdminLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: AppColors.volt,
              border: Border.all(color: AppColors.ink, width: 2),
            ),
          ),
          const SizedBox(width: AppSpacing.s10),
          Text('FORMA', style: AdminText.logo.withColor(AppColors.ink)),
          const SizedBox(width: AppSpacing.s10),
          Text(l10n.adminTitle, style: AdminText.body.withColor(AppColors.ink2)),
        ],
      ),
    );
  }
}

/// Cadrul ecranelor de intrare: sigla, apoi un card alb cu titlul, explicația și formularul.
class _AuthFrame extends StatelessWidget {
  const _AuthFrame({required this.title, required this.lead, required this.children});

  final String title;
  final String lead;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.bg,
    child: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(alignment: AlignmentDirectional.centerStart, child: AdminLogo()),
                const SizedBox(height: AppSpacing.s24),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.line),
                    borderRadius: AppRadii.circular(AppRadii.card),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(title.toUpperCase(), style: AdminText.h2.withColor(AppColors.ink)),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Text(lead, style: AdminText.body.withColor(AppColors.ink2)),
                      const SizedBox(height: AppSpacing.s20),
                      ...children,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Emailul și parola contului de admin.
class AdminSignInScreen extends ConsumerStatefulWidget {
  const AdminSignInScreen({super.key});

  @override
  ConsumerState<AdminSignInScreen> createState() => _AdminSignInScreenState();
}

class _AdminSignInScreenState extends ConsumerState<AdminSignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = l10n.adminSignInMissing);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(adminSessionProvider.notifier).signIn(_email.text, _password.text);
    } on AdminAuthException catch (e) {
      if (mounted) setState(() => _error = adminAuthFailureText(l10n, e.failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = _error;
    final idle = switch (ref.watch(adminSessionProvider)) {
      AdminSignedOut(:final idle) => idle,
      _ => false,
    };
    return _AuthFrame(
      title: l10n.adminSignInTitle,
      lead: l10n.adminSignInLead,
      children: [
        if (idle) ...[AdminShieldNote(l10n.adminIdleSignedOut), const SizedBox(height: AppSpacing.s20)],
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: l10n.adminEmail,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: AppSpacing.s16),
              AppTextField(
                label: l10n.adminPassword,
                controller: _password,
                obscure: true,
                showPasswordLabel: l10n.accountShowPassword,
                hidePasswordLabel: l10n.accountHidePassword,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => unawaited(_submit()),
              ),
            ],
          ),
        ),
        if (error != null) ...[const SizedBox(height: AppSpacing.s16), AdminError(error)],
        const SizedBox(height: AppSpacing.s20),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AdminButton(
            label: l10n.adminSignIn,
            variant: AdminButtonVariant.primary,
            onPressed: _busy ? null : () => unawaited(_submit()),
          ),
        ),
        const SizedBox(height: AppSpacing.s20),
        InlineNote(icon: AppIcons.lock, text: l10n.adminSignInNote),
      ],
    );
  }
}

/// Codul de 6 cifre: câmpul și „Confirmă”, cu eroarea dedesubt.
class _CodeForm extends ConsumerStatefulWidget {
  const _CodeForm({required this.factorId});

  final String factorId;

  @override
  ConsumerState<_CodeForm> createState() => _CodeFormState();
}

class _CodeFormState extends ConsumerState<_CodeForm> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (!RegExp(r'^\d{6}$').hasMatch(_code.text.trim())) {
      setState(() => _error = l10n.adminCodeInvalid);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(adminSessionProvider.notifier).verify(widget.factorId, _code.text);
    } on AdminAuthException catch (e) {
      if (mounted) {
        setState(() => _error = adminAuthFailureText(l10n, e.failure));
        _code.clear();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = _error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: l10n.adminCodeLabel,
          controller: _code,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => unawaited(_submit()),
        ),
        if (error != null) ...[const SizedBox(height: AppSpacing.s16), AdminError(error)],
        const SizedBox(height: AppSpacing.s20),
        AdminActions(
          children: [
            AdminButton(
              label: l10n.adminSignOut,
              onPressed: () => unawaited(ref.read(adminSessionProvider.notifier).signOut()),
            ),
            AdminButton(
              label: l10n.adminConfirm,
              variant: AdminButtonVariant.primary,
              onPressed: _busy ? null : () => unawaited(_submit()),
            ),
          ],
        ),
      ],
    );
  }
}

/// Al doilea pas, cu un factor TOTP deja confirmat.
class AdminVerifyScreen extends StatelessWidget {
  const AdminVerifyScreen({super.key, required this.factorId});

  final String factorId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _AuthFrame(
      title: l10n.adminVerifyTitle,
      lead: l10n.adminVerifyLead,
      children: [_CodeForm(factorId: factorId)],
    );
  }
}

/// Primul factor TOTP: codul QR (sau cheia, de mână, ori linkul `otpauth://`) pentru aplicația de
/// autentificare, apoi primul cod.
class AdminEnrollScreen extends ConsumerStatefulWidget {
  const AdminEnrollScreen({super.key});

  @override
  ConsumerState<AdminEnrollScreen> createState() => _AdminEnrollScreenState();
}

class _AdminEnrollScreenState extends ConsumerState<AdminEnrollScreen> {
  late Future<TotpSetup> _setup = ref.read(adminSessionProvider.notifier).startEnrollment();

  /// Ce s-a copiat ultima dată: cheia sau linkul.
  String? _copied;

  /// „JBSW Y3DP …”: grupuri de câte 4, mai ușor de copiat de mână.
  static String grouped(String secret) =>
      [for (var i = 0; i < secret.length; i += 4) secret.substring(i, i + 4 > secret.length ? secret.length : i + 4)]
          .join(' ');

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) setState(() => _copied = text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _AuthFrame(
      title: l10n.adminEnrollTitle,
      lead: l10n.adminEnrollLead,
      children: [
        FutureBuilder<TotpSetup>(
          future: _setup,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              final error = snapshot.error;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminError(
                    error is AdminAuthException ? adminAuthFailureText(l10n, error.failure) : l10n.adminFailureNetwork,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  AdminActions(
                    children: [
                      AdminButton(
                        label: l10n.adminSignOut,
                        onPressed: () => unawaited(ref.read(adminSessionProvider.notifier).signOut()),
                      ),
                      AdminButton(
                        label: l10n.accountRetry,
                        variant: AdminButtonVariant.primary,
                        onPressed: () =>
                            setState(() => _setup = ref.read(adminSessionProvider.notifier).startEnrollment()),
                      ),
                    ],
                  ),
                ],
              );
            }
            final setup = snapshot.data;
            if (setup == null) return Text(l10n.adminLoading, style: AdminText.body.withColor(AppColors.ink2));
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.adminEnrollStepScan, style: AdminText.bodyStrong.withColor(AppColors.ink)),
                const SizedBox(height: AppSpacing.s8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.lineStrong),
                      borderRadius: AppRadii.circular(AppRadii.innerLarge),
                    ),
                    child: ClipRRect(
                      borderRadius: AppRadii.circular(AppRadii.innerLarge),
                      child: AdminQrCode(matrix: QrMatrix.encode(setup.uri), semanticLabel: l10n.adminEnrollQrLabel),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                Text(l10n.adminEnrollStepKey, style: AdminText.body.withColor(AppColors.ink2)),
                const SizedBox(height: AppSpacing.s8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    border: Border.all(color: AppColors.lineStrong),
                    borderRadius: AppRadii.circular(AppRadii.innerLarge),
                  ),
                  child: Text(
                    grouped(setup.secret),
                    semanticsLabel: l10n.adminEnrollKeyLabel(setup.secret.split('').join(' ')),
                    style: AdminText.count.withColor(AppColors.ink),
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    AdminButton(
                      label: _copied == setup.secret ? l10n.adminEnrollCopied : l10n.adminEnrollCopy,
                      onPressed: () => unawaited(_copy(setup.secret)),
                    ),
                    Text(l10n.adminEnrollType, style: AdminText.small.withColor(AppColors.ink2)),
                  ],
                ),
                const SizedBox(height: AppSpacing.s12),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(l10n.adminEnrollLink, style: AdminText.small.withColor(AppColors.ink2)),
                    AdminButton(
                      label: _copied == setup.uri ? l10n.adminEnrollCopied : l10n.adminEnrollCopyLink,
                      onPressed: () => unawaited(_copy(setup.uri)),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s20),
                Text(l10n.adminEnrollStepCode, style: AdminText.bodyStrong.withColor(AppColors.ink)),
                const SizedBox(height: AppSpacing.s8),
                _CodeForm(factorId: setup.factorId),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Contul nu are rolul `admin`: panoul nu arată nimic altceva.
class AdminNoAccessScreen extends ConsumerWidget {
  const AdminNoAccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return _AuthFrame(
      title: l10n.adminNoAccessTitle,
      lead: l10n.adminNoAccessLead,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AdminButton(
            label: l10n.adminSignOut,
            variant: AdminButtonVariant.primary,
            onPressed: () => unawaited(ref.read(adminSessionProvider.notifier).signOut()),
          ),
        ),
      ],
    );
  }
}
