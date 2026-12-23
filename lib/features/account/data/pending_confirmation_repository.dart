import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/json_document_store.dart';
import '../domain/pending_confirmation.dart';

/// Contul creat pe acest telefon și încă neconfirmat (pentru bannerul de pe Azi, pentru
/// ConfirmaEmail după o repornire și pentru linkul expirat).
abstract interface class PendingConfirmationRepository {
  /// [now]: data dată unui fișier vechi, fără `pendingSince` (și scrisă înapoi).
  Future<PendingConfirmation?> load({required DateTime now});
  Future<void> save(PendingConfirmation pending);
  Future<void> clear();
}

class InMemoryPendingConfirmationRepository implements PendingConfirmationRepository {
  InMemoryPendingConfirmationRepository([this._pending]);

  PendingConfirmation? _pending;

  @override
  Future<PendingConfirmation?> load({required DateTime now}) async => _pending;

  @override
  Future<void> save(PendingConfirmation pending) async => _pending = pending;

  @override
  Future<void> clear() async => _pending = null;
}

/// În `account.json`: `{"pendingEmail": "…", "pendingSince": "2026-12-23T10:00:00.000Z"}`.
class JsonPendingConfirmationRepository implements PendingConfirmationRepository {
  JsonPendingConfirmationRepository(this.store);

  static const int schemaVersion = 1;

  final JsonDocumentStore store;

  @override
  Future<PendingConfirmation?> load({required DateTime now}) async {
    final data = await store.read<JsonMap>((data) => data);
    final email = data?['pendingEmail'];
    if (email is! String || email.isEmpty) return null;
    final since = data?['pendingSince'] is String ? DateTime.tryParse(data!['pendingSince'] as String) : null;
    if (since != null) return PendingConfirmation(email: email, since: since.toLocal());
    // Fișier de dinainte de pasul 16: cele 8 zile se numără de la această pornire.
    final pending = PendingConfirmation(email: email, since: now);
    try {
      await save(pending);
    } on Object catch (error) {
      // Doar numărătoarea depinde de fișier: la pornirea următoare se încearcă din nou.
      debugPrint('Forma: account.json nu a putut fi rescris ($error)');
    }
    return pending;
  }

  @override
  Future<void> save(PendingConfirmation pending) =>
      store.write({'pendingEmail': pending.email, 'pendingSince': pending.since.toUtc().toIso8601String()});

  @override
  Future<void> clear() => store.delete();
}

final pendingConfirmationRepositoryProvider = Provider<PendingConfirmationRepository>(
  (ref) => InMemoryPendingConfirmationRepository(),
);

/// Ce era salvat la pornire (`AppStorage.load`).
final initialPendingConfirmationProvider = Provider<PendingConfirmation?>((ref) => null);
