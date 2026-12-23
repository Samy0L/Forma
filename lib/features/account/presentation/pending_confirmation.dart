import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../data/pending_confirmation_repository.dart';
import '../domain/account_rules.dart';
import '../domain/pending_confirmation.dart';
import 'account_providers.dart';

/// Contul creat pe acest telefon așteaptă confirmarea emailului: aplicația merge normal (planul se
/// face fără să aștepte), iar sincronizarea începe după confirmare.
class PendingConfirmationController extends Notifier<PendingConfirmation?> {
  @override
  PendingConfirmation? build() => ref.read(initialPendingConfirmationProvider);

  /// Contul tocmai a fost creat: primul email de confirmare a plecat acum.
  Future<void> set(String email) => _save(PendingConfirmation(email: email, since: ref.read(clockProvider)()));

  /// „Retrimite emailul” a reușit: serverul numără din nou cele 7 zile.
  Future<void> resent() async {
    final pending = state;
    if (pending != null) await _save(pending.resentAt(ref.read(clockProvider)()));
  }

  Future<void> clear() async {
    if (state == null) return;
    state = null;
    await _guard(() => ref.read(pendingConfirmationRepositoryProvider).clear());
  }

  Future<void> _save(PendingConfirmation pending) async {
    state = pending;
    await _guard(() => ref.read(pendingConfirmationRepositoryProvider).save(pending));
  }

  Future<void> _guard(Future<void> Function() write) async {
    try {
      await write();
    } on Object catch (error) {
      // Doar bannerul depinde de fișier: în memorie starea e deja corectă.
      debugPrint('Forma: account.json nu a putut fi scris ($error)');
    }
  }
}

final pendingConfirmationProvider = NotifierProvider<PendingConfirmationController, PendingConfirmation?>(
  PendingConfirmationController.new,
);

/// Un cont confirmat (cel creat aici sau oricare altul) încheie așteptarea.
final pendingConfirmationWatchProvider = Provider<void>((ref) {
  final confirmed = ref.watch(accountUserProvider.select((user) => user.value?.emailConfirmed ?? false));
  if (confirmed) unawaited(Future(() => ref.read(pendingConfirmationProvider.notifier).clear()));
});

/// „Confirmă-ți emailul” (banner pe Azi, Comunitatea): un cont creat aici, încă neconfirmat.
final awaitingConfirmationProvider = Provider<bool>((ref) {
  if (ref.watch(pendingConfirmationProvider) == null) return false;
  return !(ref.watch(accountUserProvider.select((user) => user.value?.emailConfirmed)) ?? false);
});

/// Contul neconfirmat a fost șters de pe server (au trecut [PendingConfirmation.lifetime] de la
/// ultimul email): linkul de confirmare a expirat și contul trebuie creat din nou. Ora se citește
/// la fiecare construire a ecranului, deci și o aplicație lăsată deschisă vede schimbarea.
bool pendingConfirmationExpired(WidgetRef ref) {
  if (!ref.watch(awaitingConfirmationProvider)) return false;
  return ref.watch(pendingConfirmationProvider)?.isExpiredAt(ref.read(clockProvider)()) ?? false;
}

/// „Creează contul din nou”: contul vechi nu mai există pe server, deci telefonul îl uită și
/// deschide ContNou cu emailul vechi completat. Planul, istoricul, pozele și calendarul rămân.
Future<void> forgetExpiredAccount(WidgetRef ref) async {
  final email = ref.read(pendingConfirmationProvider)?.email ?? '';
  ref.read(signUpDraftProvider.notifier).update(SignUpDraft(email: email));
  await ref.read(pendingConfirmationProvider.notifier).clear();
}
