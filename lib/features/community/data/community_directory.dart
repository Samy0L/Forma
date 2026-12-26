import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/community.dart';
import '../domain/community_change_rule.dart';
import '../domain/community_notices.dart';
import 'community_test_data.dart';

/// Comunitățile utilizatorului. „Acasă” vine din localitatea din profil, pe server; a doua se alege din
/// lista SIRUTA. Telefonul nu trimite niciodată coordonate: la intrare pleacă doar codul localității.
abstract interface class CommunityDirectory {
  /// Comunitățile tale (cel mult două), cu zona contului și datele regulii de 30 de zile. `null` fără
  /// acces: fără categoria de vârstă în profil, sub 16 ani sau suspendat.
  Future<MyCommunities?> communities();

  /// Suspendarea activă din Comunitate (atunci [communities] dă `null`); `null` fără suspendare.
  Future<CommunitySuspension?> suspension();

  /// Anunțurile active pentru comunitățile omului (și pentru toate zonele), cele mai noi întâi.
  Future<List<CommunityAnnouncement>> announcements();

  /// Intră în comunitatea zonei din care face parte localitatea [siruta]. Aruncă [CommunityChangeException].
  Future<void> join(int siruta);

  /// Iese din comunitatea zonei [areaId], imediat. Aruncă [CommunityChangeException].
  Future<void> leave(String areaId);

  /// Localitățile pentru „A doua comunitate” (cel puțin 2 litere), câte una pe zonă.
  Future<List<CommunityAreaResult>> search(String query);
}

/// Fără server: comunitățile din datele de test, cu aceleași reguli ca pe server.
class TestCommunityDirectory implements CommunityDirectory {
  TestCommunityDirectory([
    CommunityZone? zone = CommunityTestData.zone,
    DateTime Function()? now,
    List<TestArea> areas = CommunityTestData.areas,
  ]) : _now = now ?? DateTime.now,
       _areas = [...areas],
       home = zone ?? CommunityTestData.zone,
       memberships = [if (zone != null) CommunityMembership(zone: zone, home: true)];

  final DateTime Function() _now;
  final List<TestArea> _areas;

  /// Zona localității contului.
  CommunityZone home;

  /// Codul localității contului.
  int homeSiruta = CommunityTestData.homeSiruta;

  List<CommunityMembership> memberships;

  /// Prima intrare; implicit, de mult (în afara perioadei libere).
  DateTime? startedAt = DateTime(2026, 9, 1);
  DateTime? changedAt;
  CommunitySuspension? activeSuspension;
  List<CommunityAnnouncement> activeAnnouncements = const [];

  /// Următoarea intrare sau ieșire aruncă asta (ex. fără internet).
  CommunityChangeException? failNext;

  final List<String> calls = [];

  /// Zona de test (pentru [TestCommunityDirectory.zone], compatibilitatea cu testele de dinainte).
  CommunityZone? get zone => memberships.isEmpty ? null : memberships.first.zone;

  set zone(CommunityZone? value) {
    memberships = [if (value != null) CommunityMembership(zone: value, home: true)];
    if (value != null) home = value;
  }

  @override
  Future<MyCommunities?> communities() async => activeSuspension == null
      ? MyCommunities(
          communities: List.unmodifiable(memberships),
          home: home,
          homeSiruta: homeSiruta,
          startedAt: startedAt,
          changedAt: changedAt,
        )
      : null;

  @override
  Future<CommunitySuspension?> suspension() async => activeSuspension;

  @override
  Future<List<CommunityAnnouncement>> announcements() async =>
      activeSuspension == null ? activeAnnouncements : const [];

  CommunityChangeException? _takeFailure() {
    final failure = failNext;
    failNext = null;
    return failure;
  }

  CommunityZone? _zoneOf(int siruta) {
    if (siruta == homeSiruta) return home;
    for (final area in _areas) {
      if (area.siruta == siruta) return area.zone;
    }
    return null;
  }

  @override
  Future<void> join(int siruta) async {
    calls.add('join:$siruta');
    if (_takeFailure() case final failure?) throw failure;
    if (activeSuspension != null) throw const CommunityChangeException(CommunityChangeFailure.suspended);
    final zone = _zoneOf(siruta);
    if (zone == null) throw const CommunityChangeException(CommunityChangeFailure.rejected);
    if (memberships.any((m) => m.zone.id == zone.id)) {
      throw const CommunityChangeException(CommunityChangeFailure.alreadyMember);
    }
    if (memberships.length >= CommunityChangeRule.maxCommunities) {
      throw const CommunityChangeException(CommunityChangeFailure.limitReached);
    }
    if (zone.groups.isEmpty) throw const CommunityChangeException(CommunityChangeFailure.withoutGroups);
    final now = _now();
    final until = CommunityChangeRule.nextChangeAt(startedAt: startedAt, changedAt: changedAt, now: now);
    if (until != null) throw CommunityChangeException(CommunityChangeFailure.tooSoon, until);
    final isHome = zone.id == home.id;
    final joined = CommunityMembership(zone: zone, home: isHome, joinedAt: now);
    memberships = isHome ? [joined, ...memberships] : [...memberships, joined];
    _record(now);
  }

  @override
  Future<void> leave(String areaId) async {
    calls.add('leave:$areaId');
    if (_takeFailure() case final failure?) throw failure;
    if (!memberships.any((m) => m.zone.id == areaId)) {
      throw const CommunityChangeException(CommunityChangeFailure.rejected);
    }
    memberships = [...memberships.where((m) => m.zone.id != areaId)];
    _record(_now());
  }

  void _record(DateTime now) {
    if (startedAt != null && !CommunityChangeRule.inFreePeriod(startedAt: startedAt, now: now)) changedAt = now;
  }

  @override
  Future<List<CommunityAreaResult>> search(String query) async {
    final term = _fold(query.trim());
    if (term.length < 2) return const [];
    return [
      for (final area in [
        TestArea(siruta: homeSiruta, locality: home.city, zone: home),
        ..._areas.where((a) => a.zone.id != home.id),
      ])
        if (_fold(area.locality).contains(term) || _fold(area.zone.name).contains(term))
          CommunityAreaResult(
            siruta: area.siruta,
            locality: area.locality,
            areaId: area.zone.id,
            areaName: area.zone.name,
            county: area.zone.county ?? '',
            groups: area.zone.groups.length,
            members: area.zone.members,
          ),
    ];
  }

  static String _fold(String value) {
    const from = 'ăâîșțşţĂÂÎȘȚŞŢ';
    const to = 'aaiststAAISTST';
    final buffer = StringBuffer();
    for (final rune in value.runes) {
      final c = String.fromCharCode(rune);
      final i = from.indexOf(c);
      buffer.write(i < 0 ? c : to[i]);
    }
    return buffer.toString().toLowerCase();
  }
}

/// `public.my_communities()`, `join_community`, `leave_community` și `search_community_areas`
/// (migrarea `20261229100000_two_communities.sql`).
class SupabaseCommunityDirectory implements CommunityDirectory {
  SupabaseCommunityDirectory(this._client);

  final SupabaseClient _client;

  @override
  Future<MyCommunities?> communities() async {
    final data = await _client.rpc<Object?>('my_communities');
    return data is Map ? parseCommunities(data.cast<String, Object?>()) : null;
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

  @override
  Future<void> join(int siruta) => _guard(() => _client.rpc<Object?>('join_community', params: {'locality_siruta': siruta}));

  @override
  Future<void> leave(String areaId) =>
      _guard(() => _client.rpc<Object?>('leave_community', params: {'target_area': int.parse(areaId)}));

  @override
  Future<List<CommunityAreaResult>> search(String query) async {
    if (query.trim().length < 2) return const [];
    final rows = await _client.rpc<List<dynamic>>(
      'search_community_areas',
      params: {'query': query.trim(), 'max_results': 20},
    );
    return [for (final row in rows) parseResult((row as Map).cast<String, Object?>())];
  }

  Future<void> _guard(Future<Object?> Function() call) async {
    try {
      await call();
    } on PostgrestException catch (e) {
      throw failure(e);
    } on SocketException {
      throw const CommunityChangeException(CommunityChangeFailure.network);
    } on TimeoutException {
      throw const CommunityChangeException(CommunityChangeFailure.network);
    } on Exception {
      // De ex. ClientException din `http`, fără rețea.
      throw const CommunityChangeException(CommunityChangeFailure.network);
    }
  }

  /// Refuzurile serverului, cu numele lor ca mesaj.
  static CommunityChangeException failure(PostgrestException e) => switch (e.message) {
    'community_change_too_soon' => CommunityChangeException(
      CommunityChangeFailure.tooSoon,
      DateTime.tryParse('${e.details}')?.toLocal(),
    ),
    'community_limit_reached' => const CommunityChangeException(CommunityChangeFailure.limitReached),
    'community_already_member' => const CommunityChangeException(CommunityChangeFailure.alreadyMember),
    'community_without_groups' => const CommunityChangeException(CommunityChangeFailure.withoutGroups),
    'community_suspended' => const CommunityChangeException(CommunityChangeFailure.suspended),
    _ => const CommunityChangeException(CommunityChangeFailure.rejected),
  };

  static DateTime? _time(Object? value) => value is String ? DateTime.parse(value).toLocal() : null;

  /// `{started_at, free_until, changed_at, next_change_at, home: {…zona, siruta, locality},
  /// communities: [{…zona, joined_at, home}]}`.
  static MyCommunities parseCommunities(Map<String, Object?> data) {
    final home = (data['home']! as Map).cast<String, Object?>();
    return MyCommunities(
      communities: [
        for (final raw in data['communities']! as List)
          CommunityMembership(
            zone: parse((raw as Map).cast<String, Object?>()),
            home: raw['home'] == true,
            joinedAt: _time(raw['joined_at']),
          ),
      ],
      home: parse(home),
      homeSiruta: (home['siruta']! as num).toInt(),
      startedAt: _time(data['started_at']),
      changedAt: _time(data['changed_at']),
    );
  }

  /// `{siruta, locality, area_id, area_name, county, sector, groups, members, members_under}`; `members` e null
  /// sub 10 membri.
  static CommunityAreaResult parseResult(Map<String, Object?> row) {
    final name = row['area_name']! as String;
    final comma = name.indexOf(', ');
    return CommunityAreaResult(
      siruta: (row['siruta']! as num).toInt(),
      locality: row['locality']! as String,
      areaId: '${row['area_id']}',
      areaName: row['sector'] == true && comma > 0 ? name.substring(comma + 2) : name,
      county: row['county']! as String,
      groups: (row['groups']! as num).toInt(),
      members: (row['members'] as num?)?.toInt(),
    );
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

  /// O zonă: `{area: {id, name, county, sector}, members, members_under, groups: [{id, kind}]}`; `members` e
  /// null sub 10 membri. Numele sectoarelor e „București, Sectorul 3”.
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
      county: area['county'] as String?,
      members: (data['members'] as num?)?.toInt(),
      groups: groups,
    );
  }
}
