import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/backend/backend.dart';
import '../data/catalog_repository.dart';
import '../domain/catalog_corrections.dart';

/// Corecturile aplicate la pornire (aceleași pe toată durata folosirii). Le înlocuiește
/// `AppStorage.load`, după ce le-a aplicat și în `ExerciseCatalog`.
final catalogCorrectionsProvider = Provider<CatalogCorrections>((ref) => CatalogCorrections.none);

/// Unde se salvează catalogul primit; fără el (teste), nu se descarcă nimic.
final catalogStoreProvider = Provider<CatalogStore?>((ref) => null);

/// Cu server, catalogul de pe server; fără server, doar catalogul din cod.
final catalogRemoteProvider = Provider<CatalogRemote?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? null : SupabaseCatalogRemote(client);
});

/// O singură dată, la pornire: cere catalogul nou și îl salvează pentru pornirea următoare.
/// Fără internet sau cu un răspuns greșit rămâne ce era salvat.
final catalogRefreshProvider = FutureProvider<bool>((ref) async {
  final remote = ref.watch(catalogRemoteProvider);
  final store = ref.watch(catalogStoreProvider);
  if (remote == null || store == null) return false;
  try {
    return await CatalogUpdater(remote: remote, store: store).refresh().timeout(const Duration(seconds: 15));
  } on Object catch (error) {
    debugPrint('Forma: catalogul nu s-a putut descărca ($error)');
    return false;
  }
});
