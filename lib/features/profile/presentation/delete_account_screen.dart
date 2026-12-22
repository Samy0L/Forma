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
import '../../account/presentation/account_widgets.dart';
import '../../calendar/presentation/calendar_controller.dart';
import '../../plan/presentation/saved_plan_controller.dart';
import '../../sync/data/health_sync_owner_repository.dart';
import '../../sync/presentation/account_binding.dart';
import '../../sync/presentation/local_data_sheet.dart';

/// „Șterge contul” (Profil): ce se șterge, ce rămâne, datele de pe telefon (bifa, nebifată
/// implicit) și confirmarea cu „ȘTERGE” sau cu parola. Designul nu are ecranul: e făcut din
/// componentele existente.
///
/// La „Șterge contul definitiv”: întâi contul de pe server. Dacă serverul refuză, pe telefon nu
/// se schimbă nimic. Abia după ce contul nu mai există: evenimentele Forma din calendar (dacă
/// sincronizarea e pornită) și, doar cu bifa, datele de pe telefon. Ce nu se poate șterge de pe
/// telefon nu oprește ștergerea contului; se spune la final.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _word = TextEditingController();
  final _password = TextEditingController();
  LocalDataSummary? _data;
  bool _wipe = false;
  bool _usePassword = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _word.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final data = await ref.read(accountBindingProvider.notifier).localData();
    if (mounted) setState(() => _data = data);
  }

  void _close() => context.canPop() ? context.pop() : context.go(AppRoutes.profile);

  bool _confirmed(AppLocalizations l10n) =>
      _usePassword ? _password.text.isNotEmpty : AccountRules.isDeleteConfirmation(_word.text, l10n.deleteAccountWord);

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = message;
    });
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final repository = ref.read(accountRepositoryProvider);
    if (repository == null || _busy || !_confirmed(l10n)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    if (_usePassword) {
      try {
        await repository.verifyPassword(_password.text);
      } on Object catch (error) {
        _fail(
          error is AccountException && error.failure == AccountFailure.invalidCredentials
              ? l10n.deleteAccountWrongPassword
              : '${accountErrorText(l10n, error)} ${l10n.deleteAccountNotDeleted}',
        );
        return;
      }
    }
    try {
      await repository.deleteAccount();
    } on Object catch (error) {
      _fail('${accountErrorText(l10n, error)} ${l10n.deleteAccountNotDeleted}');
      return;
    }

    // Contul nu mai există: de aici nimic nu se mai oprește la jumătate.
    final problems = await _cleanUpPhone(wipe: _wipe);
    if (!mounted) return;
    if (problems.isNotEmpty) {
      await showAppBottomSheet<void>(
        context: context,
        builder: (context) => AppBottomSheet(
          title: l10n.deleteAccountDoneTitle,
          subtitle: problems.map((p) => p.text(l10n)).join('\n\n'),
          footer: PrimaryButton.centered(label: l10n.deleteAccountDoneOk, onPressed: () => Navigator.of(context).pop()),
          child: const SizedBox(height: AppSpacing.s8),
        ),
      );
      if (!mounted) return;
    }
    context.go(ref.read(savedPlanProvider) == null ? AppRoutes.welcome : AppRoutes.profile);
  }

  /// După ștergerea contului: legătura cu contul (datele de pe telefon pot merge într-un cont
  /// nou), evenimentele din calendar și, cu bifa, tot ce e pe telefon.
  Future<List<_PhoneProblem>> _cleanUpPhone({required bool wipe}) async {
    final problems = <_PhoneProblem>[];
    final calendar = ref.read(calendarProvider.notifier);
    if (wipe) {
      try {
        // Include oprirea sincronizării cu calendarul și ștergerea evenimentelor Forma.
        await ref.read(accountBindingProvider.notifier).wipeLocalData();
      } on Object catch (error) {
        debugPrint('Forma: datele de pe telefon nu s-au șters toate ($error)');
        problems.add(_PhoneProblem.localData);
      }
    } else {
      try {
        await ref.read(healthSyncOwnerRepositoryProvider).clear();
      } on Object catch (error) {
        debugPrint('Forma: legătura cu contul nu s-a șters ($error)');
      }
      final state = ref.read(calendarProvider);
      if (state.settings.enabled || state.store.events.isNotEmpty) {
        try {
          await calendar.stop();
        } on Object catch (error) {
          debugPrint('Forma: evenimentele din calendar nu s-au șters ($error)');
        }
      }
    }
    // Evenimentele pe care calendarul nu le-a lăsat șterse rămân ținute minte.
    if (ref.read(calendarProvider).store.events.isNotEmpty) problems.insert(0, _PhoneProblem.calendar);
    return problems;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final data = _data;
    final calendar = ref.watch(calendarProvider);
    final calendarOn = calendar.settings.enabled || calendar.store.events.isNotEmpty;
    final confirmed = _confirmed(l10n);

    Widget list(AppIconData icon, List<String> lines) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, line) in lines.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.s10),
          InlineNote(icon: icon, text: line, style: InlineNoteStyle.body),
        ],
      ],
    );

    return ScreenLayout(
      footerGap: AppSpacing.s20,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final error?) AccountErrorLine(error),
          SecondaryButton(
            label: _busy ? l10n.deleteAccountBusy : l10n.deleteAccountButton,
            destructive: true,
            onPressed: confirmed && !_busy ? () => unawaited(_delete()) : null,
          ),
          const SizedBox(height: AppSpacing.s4),
          GhostLink(label: l10n.deleteAccountCancel, onPressed: _busy ? null : _close),
        ],
      ),
      children: [
        ScreenHeader(title: l10n.deleteAccountScreenTitle, onBack: _busy ? () {} : _close),
        const SizedBox(height: AppSpacing.s20),
        Text(l10n.deleteAccountLead, style: AppTypography.body.withColor(p.text2)),
        const SizedBox(height: AppSpacing.s4),
        GhostLink(
          compact: true,
          label: l10n.deleteAccountExportFirst,
          onPressed: _busy ? null : () => context.push(AppRoutes.profileExport),
        ),
        const SizedBox(height: AppSpacing.s24),
        SectionLabel(l10n.deleteAccountDeletedLabel),
        const SizedBox(height: AppSpacing.s12),
        list(AppIcons.close, [
          l10n.deleteAccountDeletedAccount,
          l10n.deleteAccountDeletedProfile,
          l10n.deleteAccountDeletedHealth,
          l10n.deleteAccountDeletedMessages,
        ]),
        const SizedBox(height: AppSpacing.s24),
        SectionLabel(l10n.deleteAccountKeptLabel),
        const SizedBox(height: AppSpacing.s12),
        list(AppIcons.shield, [l10n.deleteAccountKeptReported, l10n.deleteAccountKeptLog]),
        const SizedBox(height: AppSpacing.s24),
        SectionLabel(l10n.deleteAccountPhoneLabel),
        const SizedBox(height: AppSpacing.s12),
        _WipeCard(value: _wipe, onChanged: _busy ? null : (value) => setState(() => _wipe = value)),
        if (data != null) ...[const SizedBox(height: AppSpacing.s12), LocalDataCard(data: data)],
        const SizedBox(height: AppSpacing.s12),
        if (!_wipe)
          InlineNote(icon: AppIcons.info, text: l10n.deleteAccountKeepNote)
        else if (data?.photos != 0)
          InlineNote(icon: AppIcons.alert, text: l10n.localDataPhotosNote),
        const SizedBox(height: AppSpacing.s12),
        if (calendarOn) ...[
          InlineNote(icon: AppIcons.calendar, text: l10n.deleteAccountCalendarOn),
          const SizedBox(height: AppSpacing.s12),
        ],
        InlineNote(icon: AppIcons.calendar, text: l10n.deleteAccountCalendarNote),
        const SizedBox(height: AppSpacing.s24),
        SectionLabel(l10n.deleteAccountConfirmLabel),
        const SizedBox(height: AppSpacing.s12),
        if (_usePassword)
          AppTextField(
            key: const ValueKey('delete-password'),
            label: l10n.deleteAccountPasswordField,
            controller: _password,
            obscure: true,
            showPasswordLabel: l10n.accountShowPassword,
            hidePasswordLabel: l10n.accountHidePassword,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.done,
            maxLength: 72,
            onChanged: (_) => setState(() => _error = null),
          )
        else
          AppTextField(
            key: const ValueKey('delete-word'),
            label: l10n.deleteAccountWordField,
            controller: _word,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            maxLength: 20,
            onChanged: (_) => setState(() => _error = null),
          ),
        const SizedBox(height: AppSpacing.s4),
        GhostLink(
          compact: true,
          label: _usePassword ? l10n.deleteAccountUseWord : l10n.deleteAccountUsePassword,
          onPressed: _busy
              ? null
              : () => setState(() {
                  _usePassword = !_usePassword;
                  _error = null;
                }),
        ),
      ],
    );
  }
}

/// Ce n-a mers pe telefon după ștergerea contului.
enum _PhoneProblem {
  calendar,
  localData;

  String text(AppLocalizations l10n) => switch (this) {
    calendar => l10n.deleteAccountCalendarFailed,
    localData => l10n.deleteAccountLocalFailed,
  };
}

/// „Șterge și datele de pe acest telefon”: bifa (zonă de 44) și textul, pe un card ca cele din
/// „Acordurile tale”.
class _WipeCard extends StatelessWidget {
  const _WipeCard({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border.all(color: p.line),
        borderRadius: AppRadii.circular(AppRadii.card),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14 + 24 + 12, 14, 14, 14),
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.deleteAccountWipe,
                    style: AppTypography.inter(size: 14, weight: 600, lineHeight: 20).withColor(p.text),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    l10n.deleteAccountWipeBody,
                    style: AppTypography.inter(size: 13, lineHeight: 18).withColor(p.text2),
                  ),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            start: 4,
            top: 4,
            child: AccountCheckbox(
              value: value,
              onChanged: onChanged,
              semanticLabel: '${l10n.deleteAccountWipe}. ${l10n.deleteAccountWipeBody}',
            ),
          ),
        ],
      ),
    );
  }
}
