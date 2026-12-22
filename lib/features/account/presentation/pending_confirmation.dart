import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/pending_confirmation_repository.dart';
import 'account_providers.dart';

/// Contul creat pe acest telefon așteaptă confirmarea emailului: aplicația merge normal (planul se
/// face fără să aștepte), iar sincronizarea începe după confirmare.
class PendingConfirmationController extends Notifier<String?> {
  @override
  String? build() => ref.read(initialPendingConfirmationProvider);

  Future<void> set(String email) async {
    state = email;
    await _guard(() => ref.read(pendingConfirmationRepositoryProvider).save(email));
  }

  Future<void> clear() async {
    if (state == null) return;
    state = null;
    await _guard(() => ref.read(pendingConfirmationRepositoryProvider).clear());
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

final pendingConfirmationProvider = NotifierProvider<PendingConfirmationController, String?>(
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
