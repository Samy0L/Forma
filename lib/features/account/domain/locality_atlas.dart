import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'account_models.dart';

/// O localitate cu coordonatele ei, din fișierul inclus în aplicație (`assets/data/localities.tsv`,
/// făcut de `tool/siruta/add_coordinates.py`: SIRUTA, CC BY 4.0, și Wikidata, CC0).
@immutable
class LocalityPoint {
  const LocalityPoint(this.locality, this.latitude, this.longitude);

  final Locality locality;
  final double latitude;
  final double longitude;
}

/// Formatul fișierului: rânduri separate prin tab, `C` (județ), `U` (comună / oraș) și `L`
/// (localitate, cu latitudinea și longitudinea). Rândurile cu `#` sunt comentarii.
abstract final class LocalityAtlasFormat {
  static const Map<String, UatKind> _kinds = {'m': UatKind.municipality, 'o': UatKind.town, 'c': UatKind.commune};

  /// [FormatException] la un rând pe care nu-l înțelege: fișierul vine cu aplicația, deci un rând
  /// stricat e o greșeală de construire, nu ceva de ocolit în tăcere.
  static List<LocalityPoint> parse(String text) {
    final counties = <int, String>{};
    final uats = <int, ({String name, UatKind kind, int county})>{};
    final points = <LocalityPoint>[];
    for (final (index, line) in const LineSplitter().convert(text).indexed) {
      if (line.isEmpty || line.startsWith('#')) continue;
      final f = line.split('\t');
      FormatException bad() => FormatException('rândul ${index + 1} nu e valid', line);
      switch (f) {
        case ['C', final code, final name]:
          counties[int.tryParse(code) ?? (throw bad())] = name;
        case ['U', final siruta, final county, final kind, final name]:
          uats[int.tryParse(siruta) ?? (throw bad())] = (
            name: name,
            kind: _kinds[kind] ?? (throw bad()),
            county: int.tryParse(county) ?? (throw bad()),
          );
        case ['L', final siruta, final uat, final lat, final lon, final name]:
          final area = uats[int.tryParse(uat)] ?? (throw bad());
          points.add(
            LocalityPoint(
              Locality(
                siruta: int.tryParse(siruta) ?? (throw bad()),
                name: name,
                uatName: area.name,
                uatKind: area.kind,
                countyName: counties[area.county] ?? (throw bad()),
              ),
              double.tryParse(lat) ?? (throw bad()),
              double.tryParse(lon) ?? (throw bad()),
            ),
          );
        default:
          throw bad();
      }
    }
    return points;
  }
}

/// Localitățile cele mai apropiate de o poziție, calculate pe telefon. Poziția nu se păstrează.
abstract final class NearestLocalities {
  /// Câte localități propune foaia de căutare.
  static const int count = 5;

  /// Județul Bucureștiului: o singură unitate, cu sectoarele ca localități.
  static const String bucharest = 'București';

  static List<Locality> find(List<LocalityPoint> points, double latitude, double longitude, {int count = count}) {
    final ranked = [for (final point in points) (point.locality, distanceKm(latitude, longitude, point))]
      ..sort((a, b) => a.$2.compareTo(b.$2));
    if (ranked.isEmpty) return const [];
    // În București, coordonatele din Wikidata nu deosebesc sectoarele (cinci au același punct, centrul
    // orașului). Sectorul hotărăște grupul, deci se propun toate, în ordine, iar alegerea e a omului.
    if (ranked.first.$1.countyName == bucharest) {
      return [
        for (final point in points)
          if (point.locality.countyName == bucharest) point.locality,
      ]..sort((a, b) => a.siruta.compareTo(b.siruta));
    }
    return [for (final (locality, _) in ranked.take(count)) locality];
  }

  /// Distanța pe sferă (haversine), în kilometri.
  static double distanceKm(double latitude, double longitude, LocalityPoint point) {
    const earthKm = 6371.0;
    double rad(double degrees) => degrees * math.pi / 180;
    final dLat = rad(point.latitude - latitude);
    final dLon = rad(point.longitude - longitude);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(latitude)) * math.cos(rad(point.latitude)) * math.pow(math.sin(dLon / 2), 2);
    return 2 * earthKm * math.asin(math.sqrt(a));
  }
}
