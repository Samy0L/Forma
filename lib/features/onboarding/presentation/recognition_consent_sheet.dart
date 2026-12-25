import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/device/email_app.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/domain/account_models.dart';
import '../../account/presentation/account_providers.dart';

/// Acordul separat „Recunoaștere aparate în cloud”, cerut la prima scanare: ce pleacă, unde și că
/// poza nu se păstrează la noi. `true` = „Accept”; `false` = „Aleg manual” sau foaia închisă.
/// Cu [renewal]: „da”-ul de până acum e pentru un text vechi, iar foaia spune că s-a schimbat.
Future<bool> showRecognitionConsentSheet(BuildContext context, {bool renewal = false}) async =>
    await showAppBottomSheet<bool>(
      context: context,
      builder: (context) => RecognitionConsentSheet(renewal: renewal),
    ) ??
    false;

class RecognitionConsentSheet extends ConsumerWidget {
  const RecognitionConsentSheet({super.key, this.renewal = false});

  final bool renewal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final documents = ref.watch(legalDocumentsProvider).value ?? const <LegalDocument>[];
    final policy = documents.where((d) => d.kind == ConsentKind.equipmentRecognition).firstOrNull;
    return AppBottomSheet(
      title: l10n.recognitionConsentTitle,
      subtitle: renewal ? l10n.recognitionConsentRenewLead : l10n.recognitionConsentLead,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton.centered(
            label: l10n.recognitionConsentAccept,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: AppSpacing.s4),
          GhostLink(label: l10n.recognitionConsentManual, onPressed: () => Navigator.of(context).pop(false)),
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
                StepList(
                  steps: [
                    l10n.recognitionConsentWhat,
                    l10n.recognitionConsentWhere,
                    l10n.recognitionConsentKept,
                    l10n.recognitionConsentWithdraw,
                  ],
                ),
                if (policy != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s4),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: GhostLink(
                        label: l10n.recognitionConsentDetails,
                        onPressed: () => ref.read(linkOpenerProvider).open(policy.url),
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
