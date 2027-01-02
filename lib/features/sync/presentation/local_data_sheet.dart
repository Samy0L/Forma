import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import 'account_binding.dart';

/// De unde vine întrebarea despre datele de pe telefon.
enum LocalDataSheetMode {
  /// „Deconectează-te”: implicit „Păstrează”.
  signOut,

  /// „Folosește contul nou”: avertismentul dinaintea ștergerii.
  switchAccount,
}

enum LocalDataChoice { keep, delete }

/// Arată ce se șterge de pe telefon (câte antrenamente și câte poze), că pozele nu sunt în cont și
/// ce rămâne în cont. Închisă fără alegere întoarce `null` (nu se întâmplă nimic).
class LocalDataSheet extends StatelessWidget {
  const LocalDataSheet({super.key, required this.mode, required this.data, this.accountCopy = false});

  final LocalDataSheetMode mode;
  final LocalDataSummary data;

  /// La deconectare: datele de sănătate se sincronizează (acordul e dat).
  final bool accountCopy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final signOut = mode == LocalDataSheetMode.signOut;
    final photos = data.photos;
    return AppBottomSheet(
      title: signOut ? l10n.localDataSignOutTitle : l10n.localDataSwitchTitle,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (signOut) ...[
            PrimaryButton.centered(
              label: l10n.localDataKeep,
              onPressed: () => Navigator.of(context).pop(LocalDataChoice.keep),
            ),
            const SizedBox(height: AppSpacing.s8),
            SecondaryButton(
              label: l10n.localDataDelete,
              destructive: true,
              variant: SecondaryButtonVariant.subtle,
              onPressed: () => Navigator.of(context).pop(LocalDataChoice.delete),
            ),
          ] else ...[
            SecondaryButton(
              label: l10n.localDataSwitchConfirm,
              destructive: true,
              onPressed: () => Navigator.of(context).pop(LocalDataChoice.delete),
            ),
            const SizedBox(height: AppSpacing.s4),
            GhostLink(label: l10n.localDataBack, onPressed: () => Navigator.of(context).pop(LocalDataChoice.keep)),
          ],
        ],
      ),
      child: Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: AppSpacing.s6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Derulează odată cu restul: pe un ecran mic, cu text mărit, n-ar mai încăpea sus.
              Text(
                signOut ? l10n.localDataSignOutBody : l10n.localDataSwitchBody,
                style: AppTypography.small.withColor(context.palette.text2),
              ),
              const SizedBox(height: AppSpacing.s16),
              LocalDataCard(data: data),
              const SizedBox(height: AppSpacing.s12),
              if (photos != 0) ...[
                InlineNote(icon: AppIcons.alert, text: l10n.localDataPhotosNote),
                const SizedBox(height: AppSpacing.s8),
              ],
              InlineNote(
                icon: AppIcons.lock,
                text: switch ((signOut, accountCopy)) {
                  (true, true) => l10n.localDataAccountCopyNote,
                  (true, false) => l10n.localDataNoCopyNote,
                  (false, _) => l10n.localDataOldAccountNote,
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Câte antrenamente și câte poze sunt pe telefon.
class LocalDataCard extends StatelessWidget {
  const LocalDataCard({super.key, required this.data});

  final LocalDataSummary data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Fiecare rând se citește dintr-o bucată („Antrenamente, 2”).
    return ListCard(
      children: [
        MergeSemantics(
          child: ListRow(
            title: l10n.localDataWorkouts,
            trailing: ListRowValue(value: '${data.workouts}'),
          ),
        ),
        MergeSemantics(
          child: ListRow(
            title: l10n.localDataPhotos,
            trailing: ListRowValue(value: data.photos == null ? l10n.localDataUnknownCount : '${data.photos}'),
          ),
        ),
      ],
    );
  }
}
