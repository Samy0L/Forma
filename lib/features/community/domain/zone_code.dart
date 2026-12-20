import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// Zona aproximativă a utilizatorului: un geohash cu [precision] caractere, adică o celulă de
/// aproximativ 5 × 5 km (la latitudinea României, ~3,4 km pe est-vest și ~4,9 km pe nord-sud).
///
/// Poziția se transformă în cod imediat ce e citită, iar coordonatele nu se păstrează: codul e
/// singurul lucru despre locație care se salvează sau (în Etapa 5) pleacă de pe telefon.
@immutable
class ZoneCode {
  const ZoneCode._(this.value);

  /// Codul celulei care conține poziția dată. Coordonatele nu sunt reținute.
  factory ZoneCode.fromPosition(double latitude, double longitude) {
    if (!latitude.isFinite || latitude < -90 || latitude > 90) {
      throw ArgumentError.value(latitude, 'latitude', 'latitudinea e între -90 și 90');
    }
    if (!longitude.isFinite || longitude < -180 || longitude > 180) {
      throw ArgumentError.value(longitude, 'longitude', 'longitudinea e între -180 și 180');
    }
    return ZoneCode._(encode(latitude, longitude, precision));
  }

  /// Un cod salvat sau primit; [FormatException] dacă nu are [precision] caractere din alfabetul geohash.
  factory ZoneCode.parse(String text) {
    if (text.length != precision || text.split('').any((c) => !_alphabet.contains(c))) {
      throw FormatException('codul de zonă nu e un geohash cu $precision caractere', text);
    }
    return ZoneCode._(text);
  }

  static const int precision = 5;
  static const String _alphabet = '0123456789bcdefghjkmnpqrstuvwxyz';

  final String value;

  /// Geohash-ul cu [length] caractere al poziției date (algoritmul standard: biții alternează
  /// longitudine / latitudine, câte 5 biți pe caracter).
  @visibleForTesting
  static String encode(double latitude, double longitude, int length) {
    var south = -90.0, north = 90.0, west = -180.0, east = 180.0;
    var even = true;
    final out = StringBuffer();
    while (out.length < length) {
      var index = 0;
      for (var bit = 0; bit < 5; bit++) {
        if (even) {
          final middle = (west + east) / 2;
          index = index * 2 + (longitude >= middle ? 1 : 0);
          longitude >= middle ? west = middle : east = middle;
        } else {
          final middle = (south + north) / 2;
          index = index * 2 + (latitude >= middle ? 1 : 0);
          latitude >= middle ? south = middle : north = middle;
        }
        even = !even;
      }
      out.write(_alphabet[index]);
    }
    return out.toString();
  }

  /// Marginile celulei, în grade.
  ({double south, double west, double north, double east}) get bounds {
    var south = -90.0, north = 90.0, west = -180.0, east = 180.0;
    var even = true;
    for (final char in value.split('')) {
      final index = _alphabet.indexOf(char);
      for (var bit = 4; bit >= 0; bit--) {
        final on = (index >> bit) & 1 == 1;
        if (even) {
          final middle = (west + east) / 2;
          on ? west = middle : east = middle;
        } else {
          final middle = (south + north) / 2;
          on ? south = middle : north = middle;
        }
        even = !even;
      }
    }
    return (south: south, west: west, north: north, east: east);
  }

  /// Centrul celulei (nu poziția utilizatorului).
  ({double latitude, double longitude}) get center {
    final b = bounds;
    return (latitude: (b.south + b.north) / 2, longitude: (b.west + b.east) / 2);
  }

  /// Distanța dintre centrele celor două celule, în km (pe sferă, raza medie a Pământului).
  double distanceKmTo(ZoneCode other) {
    const earthRadiusKm = 6371.0;
    double radians(double degrees) => degrees * math.pi / 180;
    final a = center, b = other.center;
    final dLat = radians(b.latitude - a.latitude);
    final dLon = radians(b.longitude - a.longitude);
    final h =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(radians(a.latitude)) * math.cos(radians(b.latitude)) * math.pow(math.sin(dLon / 2), 2);
    return 2 * earthRadiusKm * math.asin(math.min(1, math.sqrt(h)));
  }

  @override
  bool operator ==(Object other) => other is ZoneCode && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'ZoneCode($value)';
}
