import '../domain/community.dart';
import '../domain/zone_code.dart';
import '../domain/zone_directory.dart';
import 'community_test_data.dart';

/// Comunitățile pe zone. Serverul (Etapa 5) primește doar codul de zonă, niciodată coordonatele.
abstract interface class CommunityDirectory {
  /// Comunitatea zonei [code]; `null` dacă zona nu are încă una.
  Future<CommunityZone?> zoneFor(ZoneCode code);

  /// Lista „Aleg orașul”, pentru cine nu folosește locația.
  Future<List<CommunityZone>> choices();
}

/// Zonele din datele de test.
class TestCommunityDirectory implements CommunityDirectory {
  TestCommunityDirectory([List<CommunityZone>? zones]) : _zones = zones ?? CommunityTestData.zones;

  final List<CommunityZone> _zones;

  @override
  Future<CommunityZone?> zoneFor(ZoneCode code) async => ZoneMatcher.nearest(code, _zones);

  @override
  Future<List<CommunityZone>> choices() async => List.unmodifiable(_zones);
}
