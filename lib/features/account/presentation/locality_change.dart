import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/account_repository.dart';
import '../domain/account_models.dart';
import '../../community/domain/community_change_rule.dart';
import 'account_providers.dart';
import 'account_widgets.dart';
import 'locality_search_sheet.dart';

/// Profil › Localitate și Comunitate › „Schimbă localitatea”: întâi regula comunităților (30 de zile,
/// cu perioada liberă de 7 zile; data de la care se poate schimba din nou), apoi căutarea și salvarea în
/// profil. Serverul verifică oricum regula (și lasă liberă o localitate din aceeași zonă); dacă o
/// refuză, apare tot data. `true` dacă localitatea s-a schimbat.
Future<bool> changeProfileLocality(BuildContext context, WidgetRef ref) async {
  final repository = ref.read(accountRepositoryProvider);
  final profile = ref.read(accountProfileProvider).value;
  if (repository == null || profile == null) return false;
  final locked = CommunityChangeRule.nextChangeAt(
    startedAt: profile.communityStartedAt,
    changedAt: profile.communityChangedAt,
    now: ref.read(clockProvider)(),
  );
  if (locked != null) {
    await showLocalityLocked(context, locked);
    return false;
  }
  final locality = await showLocalitySearch(context, repository, change: true);
  if (locality == null || locality.siruta == profile.locality.siruta || !context.mounted) return false;
  try {
    await repository.updateProfile(localitySiruta: locality.siruta);
  } on Object catch (error) {
    if (context.mounted) {
      final until = error is AccountException && error.failure == AccountFailure.localityTooSoon ? error.until : null;
      unawaited(until != null ? showLocalityLocked(context, until) : showAccountError(context, error));
    }
    // Poate s-a schimbat între timp pe alt telefon.
    ref.invalidate(accountProfileProvider);
    return false;
  }
  ref.invalidate(accountProfileProvider);
  return true;
}

/// Eroarea unei schimbări de profil, într-o foaie.
Future<void> showAccountError(BuildContext context, Object error) => showAppBottomSheet<void>(
  context: context,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    return AppBottomSheet(
      title: l10n.accountFailureUnknown.split('.').first,
      subtitle: accountErrorText(l10n, error),
      child: const SizedBox(height: AppSpacing.s8),
    );
  },
);
