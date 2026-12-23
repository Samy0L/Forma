import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/community.dart';
import '../domain/community_notices.dart';
import 'community_test_data.dart';

/// Comunitatea utilizatorului. Zona vine din localitatea din profil, pe server: telefonul nu
/// trimite nici coordonate, nici cod de zonă.
abstract interface class CommunityDirectory {
  /// Comunitatea localității din profil, cu grupurile ei (lista e goală dacă zona nu are încă
  /// grupuri). `null` fără acces: fără categoria de vârstă în profil sau sub 16 ani.
  Future<CommunityZone?> mine();

  /// Suspendarea activă din Comunitate (atunci [mine] dă `null`); `null` fără suspendare.
  Future<CommunitySuspension?> suspension();

  /// Anunțurile active pentru zonă (și pentru toate zonele), cele mai noi întâi.
  Future<List<CommunityAnnouncement>> announcements();
}

/// Fără server: zona din datele de test.
class TestCommunityDirectory implements CommunityDirectory {
  TestCommunityDirectory([this.zone = CommunityTestData.zone]);

  CommunityZone? zone;
  CommunitySuspension? activeSuspension;
  List<CommunityAnnouncement> activeAnnouncements = const [];

  @override
  Future<CommunityZone?> mine() async => activeSuspension == null ? zone : null;

  @override
  Future<CommunitySuspension?> suspension() async => activeSuspension;

  @override
  Future<List<CommunityAnnouncement>> announcements() async =>
      activeSuspension == null ? activeAnnouncements : const [];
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

  @override
  Future<CommunitySuspension?> suspension() async {
    final data = await _client.rpc<Object?>('my_suspension');
    return data is Map ? parseSuspension(data.cast<String, Object?>()) : null;
  }

  @override
  Future<List<CommunityAnnouncement>> announcements() async {
    final rows = await _client.rpc<List<dynamic>>('my_announcements');
    return [for (final row in rows) parseAnnouncement((row as Map).cast<String, Object?>())];
  }

  /// `{reason, starts_at, ends_at}`; `ends_at` null = definitivă.
  static CommunitySuspension parseSuspension(Map<String, Object?> data) => CommunitySuspension(
    reason: data['reason']! as String,
    startsAt: DateTime.parse(data['starts_at']! as String),
    endsAt: switch (data['ends_at']) {
      final String at => DateTime.parse(at),
      _ => null,
    },
  );

  /// `{id, title, body, starts_at}`.
  static CommunityAnnouncement parseAnnouncement(Map<String, Object?> row) => CommunityAnnouncement(
    id: '${row['id']}',
    title: row['title']! as String,
    body: row['body']! as String,
    startsAt: DateTime.parse(row['starts_at']! as String),
  );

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
