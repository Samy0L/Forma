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

/// Titlul bannerului de pe Azi pentru un acord cu textul schimbat ([ConsentState.renewedFromToday]).
String consentRenewalBannerTitle(AppLocalizations l10n, ConsentKind kind) => switch (kind) {
  ConsentKind.healthData => l10n.healthRenewalBanner,
  ConsentKind.marketing => l10n.marketingRenewalBanner,
  _ => l10n.analyticsRenewalBanner,
};

/// Un acord cu textul schimbat (datele de sănătate, statisticile, noutățile): prelucrarea e oprită
/// până la un răspuns nou. „Accept” și „Nu accept” scriu răspunsul pentru versiunea în vigoare;
/// închisă, nu scrie nimic (bannerul de pe Azi rămâne). Întoarce `true` dacă răspunsul a fost scris.
Future<bool> showConsentRenewalSheet(BuildContext context, ConsentKind kind) async =>
    await showAppBottomSheet<bool>(
      context: context,
      builder: (context) => ConsentRenewalSheet(kind: kind),
    ) ??
    false;

class ConsentRenewalSheet extends ConsumerStatefulWidget {
  const ConsentRenewalSheet({super.key, required this.kind});

  final ConsentKind kind;

  @override
  ConsumerState<ConsentRenewalSheet> createState() => _ConsentRenewalSheetState();
}

class _ConsentRenewalSheetState extends ConsumerState<ConsentRenewalSheet> {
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
      await repository.recordConsents({widget.kind: accepted}, await repository.currentDocuments());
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
    final kind = widget.kind;
    final documents = ref.watch(legalDocumentsProvider).value ?? const <LegalDocument>[];
    final details = documents.where((d) => d.kind == kind).firstOrNull;
    final (title, lead, body) = switch (kind) {
      ConsentKind.healthData => (l10n.consentsHealthTitle, l10n.healthRenewalLead, l10n.consentsHealthBody),
      ConsentKind.marketing => (l10n.consentsMarketingTitle, l10n.marketingRenewalLead, l10n.consentsMarketingBody),
      _ => (l10n.consentsAnalyticsTitle, l10n.analyticsRenewalLead, l10n.consentsAnalyticsBody),
    };
    return AppBottomSheet(
      title: title,
      subtitle: lead,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final error?) AccountErrorLine(error),
          PrimaryButton.centered(label: l10n.consentRenewalAccept, onPressed: _busy ? null : () => _answer(true)),
          const SizedBox(height: AppSpacing.s4),
          GhostLink(label: l10n.consentRenewalDecline, onPressed: _busy ? null : () => _answer(false)),
        ],
      ),
      child: Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: AppSpacing.s12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(body, style: AppTypography.inter(size: 14, lineHeight: 20).withColor(p.text2)),
              // „Nu accept” la datele de sănătate șterge copia din cont (ca retragerea din Profil).
              if (kind == ConsentKind.healthData) ...[
                const SizedBox(height: AppSpacing.s12),
                InlineNote(icon: AppIcons.alert, text: l10n.healthRenewalDeclineNote),
              ],
              if (details != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s4),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: GhostLink(
                      label: l10n.consentRenewalDetails,
                      onPressed: () => ref.read(linkOpenerProvider).open(details.url),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
