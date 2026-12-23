import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/storage/json_document_store.dart';
import '../domain/catalog_corrections.dart';

/// Catalogul de pe server (`public.exercise_catalog(known_version)`); merge și fără cont.
abstract interface class CatalogRemote {
  /// Răspunsul serverului: `{version, exercises}` sau `{version, unchanged: true}` dacă telefonul
  /// are deja [knownVersion].
  Future<JsonMap> fetch(int knownVersion);
}

class SupabaseCatalogRemote implements CatalogRemote {
  SupabaseCatalogRemote(this._client);

  final SupabaseClient _client;

  @override
  Future<JsonMap> fetch(int knownVersion) async {
    final data = await _client.rpc<Object?>('exercise_catalog', params: {'known_version': knownVersion});
    if (data is! Map) throw const FormatException('catalog: răspuns neașteptat');
    return data.cast<String, Object?>();
  }
}

/// În memorie (teste): răspunsul dat; [fail] simulează lipsa internetului.
class InMemoryCatalogRemote implements CatalogRemote {
  InMemoryCatalogRemote(this.response, {this.fail = false});

  JsonMap response;
  bool fail;
  final List<int> requests = [];

  @override
  Future<JsonMap> fetch(int knownVersion) async {
    requests.add(knownVersion);
    if (fail) throw Exception('offline');
    final version = CatalogCorrections.versionOf(response);
    return version == knownVersion ? {'version': version, 'unchanged': true} : response;
  }
}

/// Ultimul catalog complet primit de la server, salvat pe telefon.
abstract interface class CatalogStore {
  Future<JsonMap?> load();
  Future<void> save(JsonMap response);
}

/// `catalog.json`. Un fișier stricat e pus deoparte (de [JsonDocumentStore]) și aplicația pornește
/// cu catalogul din cod; serverul îl trimite din nou la următoarea descărcare.
class JsonCatalogStore implements CatalogStore {
  JsonCatalogStore(this._store);

  static const int schemaVersion = 1;

  final JsonDocumentStore _store;

  @override
  Future<JsonMap?> load() => _store.read((data) {
    // Respinge forma greșită aici, ca fișierul să fie pus deoparte.
    CatalogCorrections.parse(data);
    return data;
  });

  @override
  Future<void> save(JsonMap response) => _store.write(response);
}

class InMemoryCatalogStore implements CatalogStore {
  InMemoryCatalogStore([this.saved]);

  JsonMap? saved;

  @override
  Future<JsonMap?> load() async => saved;

  @override
  Future<void> save(JsonMap response) async => saved = response;
}

/// Corecturile salvate, validate; [CatalogCorrections.none] dacă nu e nimic salvat sau nu se
/// poate citi.
Future<CatalogCorrections> loadCorrections(CatalogStore store) async {
  final saved = await store.load();
  if (saved == null) return CatalogCorrections.none;
  try {
    return CatalogCorrections.parse(saved);
  } on FormatException {
    return CatalogCorrections.none;
  }
}

/// Cere catalogul nou și îl salvează. Nu-l aplică: corecturile se aplică la pornirea următoare,
/// ca planul să nu se schimbe în timpul folosirii.
class CatalogUpdater {
  CatalogUpdater({required this.remote, required this.store});

  final CatalogRemote remote;
  final CatalogStore store;

  /// `true` dacă s-a salvat o versiune nouă. Un răspuns cu forma greșită nu se salvează.
  Future<bool> refresh() async {
    final saved = await store.load();
    final known = saved == null ? 0 : CatalogCorrections.versionOf(saved);
    final response = await remote.fetch(known);
    if (response['unchanged'] == true) return false;
    CatalogCorrections.parse(response);
    await store.save(response);
    return true;
  }
}
