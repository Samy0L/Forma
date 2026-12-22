import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/community.dart';
import 'community_test_data.dart';

/// Comunitatea utilizatorului. Zona vine din localitatea din profil, pe server: telefonul nu
/// trimite nici coordonate, nici cod de zonă.
abstract interface class CommunityDirectory {
  /// Comunitatea localității din profil, cu grupurile ei (lista e goală dacă zona nu are încă
  /// grupuri). `null` fără acces: fără categoria de vârstă în profil sau sub 16 ani.
  Future<CommunityZone?> mine();
}

/// Fără server: zona din datele de test.
class TestCommunityDirectory implements CommunityDirectory {
  TestCommunityDirectory([this.zone = CommunityTestData.zone]);

  CommunityZone? zone;

  @override
  Future<CommunityZone?> mine() async => zone;
}

/// `public.my_community()`: zona, numărul de membri și grupurile.
class SupabaseCommunityDirectory implements CommunityDirectory {
  SupabaseCommunityDirectory(this._client);

  final SupabaseClient _client;

  @override
  Future<CommunityZone?> mine() async {
    final data = await _client.rpc<Object?>('my_community');
    return data is Map ? parse(data.cast<String, Object?>()) : null;
  }

  /// Răspunsul funcției: `{area: {id, name, county, sector}, members, groups: [{id, kind}]}`.
  /// Numele sectoarelor e „București, Sectorul 3”.
  static CommunityZone parse(Map<String, Object?> data) {
    final area = (data['area']! as Map).cast<String, Object?>();
    final name = area['name']! as String;
    final sector = area['sector'] == true;
    final comma = name.indexOf(', ');
    final groups = [
      for (final raw in data['groups']! as List)
        if (GroupKind.values.asNameMap()[(raw as Map)['kind']] case final kind?)
          CommunityGroup(id: '${raw['id']}', kind: kind),
    ]..sort((a, b) => a.kind.index.compareTo(b.kind.index));
    return CommunityZone(
      id: '${area['id']}',
      city: sector && comma > 0 ? name.substring(0, comma) : name,
      district: sector && comma > 0 ? name.substring(comma + 2) : null,
      members: (data['members']! as num).toInt(),
      groups: groups,
    );
  }
}
