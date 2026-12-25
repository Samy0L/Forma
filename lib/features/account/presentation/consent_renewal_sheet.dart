import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/device/email_app.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/account_models.dart';
import 'account_providers.dart';

/// Textul nou al unui acord („Citește textul nou” din Acordurile tale): ce s-a schimbat, la ce
/// folosește acordul și linkul spre Politica de confidențialitate. „Accept” și „Nu accept” aleg
/// răspunsul pe cardul din Acordurile tale; se scrie abia la „Salvează acordurile”, odată cu
/// celelalte. Întoarce răspunsul ales sau `null` dacă foaia e închisă.
Future<bool?> showConsentRenewalSheet(BuildContext context, ConsentKind kind) =>
    showAppBottomSheet<bool>(context: context, builder: (context) => ConsentRenewalSheet(kind: kind));

class ConsentRenewalSheet extends ConsumerWidget {
  const ConsentRenewalSheet({super.key, required this.kind});

  final ConsentKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    final documents = ref.watch(legalDocumentsProvider).value ?? const <LegalDocument>[];
    final details = documents.where((d) => d.kind == kind).firstOrNull;
    final (title, lead, body) = switch (kind) {
      ConsentKind.healthData => (l10n.consentsHealthTitle, l10n.healthRenewalLead, l10n.consentsHealthBody),
      ConsentKind.marketing => (l10n.consentsMarketingTitle, l10n.marketingRenewalLead, l10n.consentsMarketingBody),
      ConsentKind.equipmentRecognition => (
        l10n.consentsRecognitionTitle,
        l10n.recognitionConsentRenewLead,
        l10n.consentsRecognitionBody,
      ),
      _ => (l10n.consentsAnalyticsTitle, l10n.analyticsRenewalLead, l10n.consentsAnalyticsBody),
    };
    return AppBottomSheet(
      title: title,
      subtitle: lead,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton.centered(label: l10n.consentRenewalAccept, onPressed: () => Navigator.of(context).pop(true)),
          const SizedBox(height: AppSpacing.s4),
          GhostLink(label: l10n.consentRenewalDecline, onPressed: () => Navigator.of(context).pop(false)),
        ],
      ),
      // Când textul nu încape (320 px), umbra de jos arată că mai e text; butoanele rămân fixe.
      child: Flexible(
        child: BottomScrollFade(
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
      ),
    );
  }
}
