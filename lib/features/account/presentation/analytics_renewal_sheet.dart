import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/device/email_app.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/account_repository.dart';
import '../domain/account_models.dart';
import 'account_providers.dart';
import 'account_widgets.dart';

/// „Statistici anonime” cu textul schimbat: statisticile sunt oprite până la un răspuns nou.
/// „Accept” și „Nu accept” scriu răspunsul pentru versiunea în vigoare; închisă, nu scrie nimic
/// (bannerul de pe Azi rămâne). Întoarce `true` dacă răspunsul a fost scris.
Future<bool> showAnalyticsRenewalSheet(BuildContext context) async =>
    await showAppBottomSheet<bool>(context: context, builder: (context) => const AnalyticsRenewalSheet()) ?? false;

class AnalyticsRenewalSheet extends ConsumerStatefulWidget {
  const AnalyticsRenewalSheet({super.key});

  @override
  ConsumerState<AnalyticsRenewalSheet> createState() => _AnalyticsRenewalSheetState();
}

class _AnalyticsRenewalSheetState extends ConsumerState<AnalyticsRenewalSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _answer(bool accepted) async {
    final repository = ref.read(accountRepositoryProvider);
    if (repository == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await repository.recordConsents({ConsentKind.analytics: accepted}, await repository.currentDocuments());
      ref.invalidate(accountConsentsProvider);
      if (mounted) Navigator.of(context).pop(true);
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
    final documents = ref.watch(legalDocumentsProvider).value ?? const <LegalDocument>[];
    final details = documents.where((d) => d.kind == ConsentKind.analytics).firstOrNull;
    return AppBottomSheet(
      title: l10n.consentsAnalyticsTitle,
      subtitle: l10n.analyticsRenewalLead,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final error?) AccountErrorLine(error),
          PrimaryButton.centered(label: l10n.analyticsRenewalAccept, onPressed: _busy ? null : () => _answer(true)),
          const SizedBox(height: AppSpacing.s4),
          GhostLink(label: l10n.analyticsRenewalDecline, onPressed: _busy ? null : () => _answer(false)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.consentsAnalyticsBody, style: AppTypography.inter(size: 14, lineHeight: 20).withColor(p.text2)),
            if (details != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s4),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: GhostLink(
                    label: l10n.analyticsRenewalDetails,
                    onPressed: () => ref.read(linkOpenerProvider).open(details.url),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
