import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/data/account_repository.dart';
import '../../account/presentation/account_widgets.dart';
import 'account_binding.dart';
import 'health_sync_controller.dart';
import 'local_data_sheet.dart';

/// „Alt cont pe acest telefon”: s-a intrat cu alt cont decât cel de care sunt legate datele de pe
/// telefon. „Folosește contul nou” șterge datele vechi (după avertisment), apoi aduce datele
/// contului nou; „Renunță” iese din contul nou. Datele nu se îmbină niciodată.
class AccountSwitchScreen extends ConsumerStatefulWidget {
  const AccountSwitchScreen({super.key});

  @override
  ConsumerState<AccountSwitchScreen> createState() => _AccountSwitchScreenState();
}

class _AccountSwitchScreenState extends ConsumerState<AccountSwitchScreen> {
  LocalDataSummary? _data;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final data = await ref.read(accountBindingProvider.notifier).localData();
    if (mounted) setState(() => _data = data);
  }

  Future<void> _useNewAccount() async {
    final data = _data;
    if (data == null) return;
    final l10n = AppLocalizations.of(context);
    final choice = await showAppBottomSheet<LocalDataChoice>(
      context: context,
      builder: (context) => LocalDataSheet(mode: LocalDataSheetMode.switchAccount, data: data),
    );
    if (choice != LocalDataChoice.delete || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final binding = ref.read(accountBindingProvider.notifier);
    try {
      await binding.wipeLocalData();
      await binding.check();
    } on Object catch (error) {
      debugPrint('Forma: datele vechi nu s-au șters ($error)');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.accountSwitchFailed;
      });
      unawaited(_load());
      return;
    }
    // Datele contului nou (doar cu acordul lui pentru sănătate).
    await ref
        .read(healthSyncProvider.notifier)
        .syncNow()
        .timeout(const Duration(seconds: 15), onTimeout: () => HealthSyncState.failed);
    if (mounted) context.go(AppRoutes.today);
  }

  Future<void> _cancel() async {
    setState(() => _busy = true);
    try {
      await ref.read(accountRepositoryProvider)?.signOut();
    } on Object {
      // Fără internet, sesiunea se închide oricum pe telefon (supabase_flutter).
    }
    await ref.read(accountBindingProvider.notifier).check();
    if (mounted) context.go(AppRoutes.profile);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final email = ref.watch(accountRepositoryProvider)?.current?.email ?? '';
    final data = _data;
    final caption = AppTypography.inter(size: 12, lineHeight: 17).withColor(p.text2);
    return ScreenLayout(
      footerGap: AppSpacing.s20,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final error?) AccountErrorLine(error),
          PrimaryButton.centered(
            label: l10n.accountSwitchUseNew,
            onPressed: data == null || _busy ? null : () => unawaited(_useNewAccount()),
          ),
          const SizedBox(height: AppSpacing.s6),
          Text(l10n.accountSwitchUseNewNote, textAlign: TextAlign.center, style: caption),
          const SizedBox(height: AppSpacing.s12),
          SecondaryButton(
            label: l10n.accountSwitchCancel,
            variant: SecondaryButtonVariant.subtle,
            onPressed: _busy ? null : () => unawaited(_cancel()),
          ),
          const SizedBox(height: AppSpacing.s6),
          Text(l10n.accountSwitchCancelNote, textAlign: TextAlign.center, style: caption),
        ],
      ),
      children: [
        const SizedBox(height: AppSpacing.s20),
        SectionLabel(l10n.accountSwitchEyebrow),
        const SizedBox(height: AppSpacing.s8),
        ScreenTitle(title: l10n.accountSwitchTitle, lead: l10n.accountSwitchLead(email)),
        const SizedBox(height: AppSpacing.s20),
        if (data != null) ...[
          SectionLabel(l10n.accountSwitchOnPhone),
          const SizedBox(height: AppSpacing.s8),
          LocalDataCard(data: data),
          if (data.photos != 0) ...[
            const SizedBox(height: AppSpacing.s12),
            InlineNote(icon: AppIcons.alert, text: l10n.localDataPhotosNote),
          ],
        ],
      ],
    );
  }
}
