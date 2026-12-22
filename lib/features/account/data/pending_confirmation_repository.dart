import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/json_document_store.dart';

/// Emailul unui cont creat pe acest telefon și încă neconfirmat (pentru bannerul de pe Azi și
/// pentru ConfirmaEmail după o repornire).
abstract interface class PendingConfirmationRepository {
  Future<String?> load();
  Future<void> save(String email);
  Future<void> clear();
}

class InMemoryPendingConfirmationRepository implements PendingConfirmationRepository {
  InMemoryPendingConfirmationRepository([this._email]);

  String? _email;

  @override
  Future<String?> load() async => _email;

  @override
  Future<void> save(String email) async => _email = email;

  @override
  Future<void> clear() async => _email = null;
}

/// În `account.json`: `{"pendingEmail": "…"}`.
class JsonPendingConfirmationRepository implements PendingConfirmationRepository {
  JsonPendingConfirmationRepository(this.store);

  static const int schemaVersion = 1;

  final JsonDocumentStore store;

  @override
  Future<String?> load() async => (await store.read<JsonMap>((data) => data))?['pendingEmail'] as String?;

  @override
  Future<void> save(String email) => store.write({'pendingEmail': email});

  @override
  Future<void> clear() => store.delete();
}

final pendingConfirmationRepositoryProvider = Provider<PendingConfirmationRepository>(
  (ref) => InMemoryPendingConfirmationRepository(),
);

/// Ce era salvat la pornire (`AppStorage.load`).
final initialPendingConfirmationProvider = Provider<String?>((ref) => null);
