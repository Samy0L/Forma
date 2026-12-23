import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/locality_atlas.dart';

/// Localitățile cu coordonate, pentru „Folosește locația aproximativă”. Totul rămâne pe telefon.
abstract interface class LocalityAtlas {
  Future<List<LocalityPoint>> points();
}

/// Din fișierul inclus în aplicație; se citește o singură dată, la prima folosire, în alt fir
/// (vreo 13 750 de rânduri).
class AssetLocalityAtlas implements LocalityAtlas {
  AssetLocalityAtlas(this._bundle);

  static const String asset = 'assets/data/localities.tsv';

  final AssetBundle _bundle;
  Future<List<LocalityPoint>>? _points;

  @override
  Future<List<LocalityPoint>> points() => _points ??= _load();

  Future<List<LocalityPoint>> _load() async {
    try {
      final text = await _bundle.loadString(asset, cache: false);
      return await compute(LocalityAtlasFormat.parse, text);
    } on Object {
      // O încercare nereușită nu rămâne ținută minte: data viitoare se încearcă din nou.
      _points = null;
      rethrow;
    }
  }
}

final localityAtlasProvider = Provider<LocalityAtlas>((ref) => AssetLocalityAtlas(rootBundle));
