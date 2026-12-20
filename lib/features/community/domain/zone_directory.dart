import 'community.dart';
import 'zone_code.dart';

/// Alegerea comunității pentru un cod de zonă: cea cunoscută cu centrul cel mai apropiat, dacă e
/// destul de aproape. Fără server, lista vine din datele de test.
abstract final class ZoneMatcher {
  /// Mai departe de atât, zona nu are încă o comunitate.
  static const double maxDistanceKm = 15;

  static CommunityZone? nearest(ZoneCode code, Iterable<CommunityZone> zones) {
    CommunityZone? best;
    var bestKm = double.infinity;
    for (final zone in zones) {
      final km = code.distanceKmTo(zone.code);
      if (km < bestKm) {
        best = zone;
        bestKm = km;
      }
    }
    return bestKm <= maxDistanceKm ? best : null;
  }
}
