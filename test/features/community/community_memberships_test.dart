import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/community/data/community_directory.dart';
import 'package:forma/features/community/data/community_settings_codec.dart';
import 'package:forma/features/community/data/community_test_data.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/community/domain/community_notices.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/presentation/community_l10n.dart';
import 'package:forma/l10n/app_localizations.dart';

/// Etapa 14: două comunități. Depozitul fără server aplică aceleași reguli ca serverul; răspunsurile
/// serverului se citesc corect; setările țin minte comunitatea deschisă și ultima ieșire.
void main() {
  group('depozitul fără server, cu regulile serverului', () {
    late DateTime now;
    late TestCommunityDirectory directory;

    setUp(() {
      now = DateTime(2026, 12, 25, 9);
      directory = TestCommunityDirectory(CommunityTestData.zone, () => now)..startedAt = DateTime(2026, 9, 1);
    });

    test('intră într-o a doua comunitate; a treia e refuzată', () async {
      await directory.join(87754);
      final mine = (await directory.communities())!;
      expect(mine.communities.map((c) => c.zone.name), ['Cluj-Napoca', 'Baia de Criș']);
      expect(mine.second!.zone.id, 'baia-de-cris');
      expect(mine.second!.joinedAt, now);
      expect(mine.hasRoom, isFalse);
      await expectLater(
        directory.join(55696),
        throwsA(isA<CommunityChangeException>().having((e) => e.failure, 'failure', CommunityChangeFailure.limitReached)),
      );
    });

    test('după perioada liberă, intrarea pornește cele 30 de zile; ieșirea la fel', () async {
      await directory.join(87754);
      expect(directory.changedAt, now);
      now = DateTime(2027, 1, 2);
      await directory.leave('baia-de-cris');
      expect(directory.changedAt, now);
      await expectLater(
        directory.join(87754),
        throwsA(
          isA<CommunityChangeException>()
              .having((e) => e.failure, 'failure', CommunityChangeFailure.tooSoon)
              .having((e) => e.until, 'until', DateTime(2027, 2, 1)),
        ),
      );
    });

    test('în perioada liberă, schimbările nu consumă nimic', () async {
      directory.startedAt = DateTime(2026, 12, 22);
      await directory.join(87754);
      await directory.leave('baia-de-cris');
      await directory.join(87754);
      expect(directory.changedAt, isNull);
    });

    test('o zonă fără grup nu se intră (se cere grupul)', () async {
      await expectLater(
        directory.join(57706),
        throwsA(isA<CommunityChangeException>().having((e) => e.failure, 'failure', CommunityChangeFailure.withoutGroups)),
      );
    });

    test('e deja în comunitatea aceea', () async {
      await expectLater(
        directory.join(CommunityTestData.homeSiruta),
        throwsA(isA<CommunityChangeException>().having((e) => e.failure, 'failure', CommunityChangeFailure.alreadyMember)),
      );
    });

    test('iese din „Acasă”; intră din nou în ea, tot ca „Acasă”, întâi în listă', () async {
      directory.startedAt = DateTime(2026, 12, 22);
      await directory.join(87754);
      await directory.leave('cluj');
      expect((await directory.communities())!.inHome, isFalse);
      await directory.join(CommunityTestData.homeSiruta);
      final mine = (await directory.communities())!;
      expect(mine.communities.first.home, isTrue);
      expect(mine.communities.first.zone.id, 'cluj');
    });

    test('suspendat: nici comunitățile, nici intrarea', () async {
      directory.activeSuspension = CommunitySuspension(reason: 'x', startsAt: now);
      expect(await directory.communities(), isNull);
      await expectLater(
        directory.join(87754),
        throwsA(isA<CommunityChangeException>().having((e) => e.failure, 'failure', CommunityChangeFailure.suspended)),
      );
    });

    test('căutarea: fără diacritice, cu grupurile zonei', () async {
      final results = await directory.search('cris');
      expect(results.single.areaName, 'Baia de Criș');
      expect(results.single.hasGroups, isTrue);
      expect((await directory.search('flor')).single.hasGroups, isFalse);
      expect(await directory.search('f'), isEmpty);
    });
  });

  group('zona de pe tab', () {
    const second = CommunityMembership(zone: CommunityTestData.baiaDeCris, home: false);
    const home = CommunityMembership(zone: CommunityTestData.zone, home: true);
    final mine = MyCommunities(
      communities: const [home, second],
      home: CommunityTestData.zone,
      homeSiruta: 1,
      startedAt: DateTime(2026, 9, 1),
    );

    test('cea aleasă ultima dată, dacă omul e încă în ea; altfel prima', () {
      expect(mine.shown('baia-de-cris'), CommunityTestData.baiaDeCris);
      expect(mine.shown(null), CommunityTestData.zone);
      expect(mine.shown('plecat'), CommunityTestData.zone);
    });

    test('fără nicio comunitate: nimic; înainte de prima intrare, zona contului', () {
      const empty = MyCommunities(communities: [], home: CommunityTestData.zone, homeSiruta: 1);
      expect(empty.shown(null), CommunityTestData.zone);
      expect(
        MyCommunities(communities: const [], home: CommunityTestData.zone, homeSiruta: 1, startedAt: DateTime(2026))
            .shown(null),
        isNull,
      );
    });
  });

  group('răspunsurile serverului', () {
    test('my_communities: lista, „Acasă”, zona contului și datele regulii', () {
      final mine = SupabaseCommunityDirectory.parseCommunities({
        'started_at': '2026-12-01T10:00:00Z',
        'free_until': '2026-12-08T10:00:00Z',
        'changed_at': '2026-12-25T09:00:00Z',
        'next_change_at': '2027-01-24T09:00:00Z',
        'home': {
          'area': {'id': 1456, 'name': 'Baia de Criș', 'county': 'Hunedoara', 'sector': false},
          'members': 41,
          'groups': [
            {'id': 7, 'kind': 'general'},
          ],
          'siruta': 87754,
          'locality': 'Baia de Criș',
        },
        'communities': [
          {
            'area': {'id': 1456, 'name': 'Baia de Criș', 'county': 'Hunedoara', 'sector': false},
            'members': 41,
            'groups': [
              {'id': 7, 'kind': 'general'},
            ],
            'joined_at': '2026-12-01T10:00:00Z',
            'home': true,
          },
          {
            'area': {'id': 3, 'name': 'București, Sectorul 3', 'county': 'București', 'sector': true},
            'members': 900,
            'groups': [],
            'joined_at': '2026-12-25T09:00:00Z',
            'home': false,
          },
        ],
      });
      expect(mine.homeSiruta, 87754);
      expect(mine.home.county, 'Hunedoara');
      expect(mine.startedAt!.isAtSameMomentAs(DateTime.utc(2026, 12, 1, 10)), isTrue);
      expect(mine.changedAt!.isAtSameMomentAs(DateTime.utc(2026, 12, 25, 9)), isTrue);
      expect(mine.communities.first.home, isTrue);
      expect(mine.second!.zone.district, 'Sectorul 3');
      expect(mine.second!.zone.city, 'București');
      expect(mine.second!.joinedAt!.isAtSameMomentAs(DateTime.utc(2026, 12, 25, 9)), isTrue);
    });

    test('search_community_areas: numele comunității (sectorul, fără „București, ”)', () {
      final result = SupabaseCommunityDirectory.parseResult({
        'siruta': 179141,
        'locality': 'Sectorul 3',
        'area_id': 3,
        'area_name': 'București, Sectorul 3',
        'county': 'București',
        'sector': true,
        'groups': 3,
        'members': 900,
      });
      expect(result.areaName, 'Sectorul 3');
      expect(result.areaId, '3');
      expect(result.hasGroups, isTrue);
      expect(result.members, 900);
    });

    test('sub 10 membri serverul trimite doar „sub 10”: membrii rămân necunoscuți', () {
      final result = SupabaseCommunityDirectory.parseResult({
        'siruta': 57715,
        'locality': 'Florești',
        'area_id': 7,
        'area_name': 'Florești',
        'county': 'Cluj',
        'sector': false,
        'groups': 0,
        'members': null,
        'members_under': 10,
      });
      expect(result.members, isNull);
      final zone = SupabaseCommunityDirectory.parse({
        'area': {'id': 7, 'name': 'Florești', 'county': 'Cluj', 'sector': false},
        'members': null,
        'members_under': 10,
        'groups': <Object?>[],
      });
      expect(zone.members, isNull);
    });
  });

  group('setările (community.json, versiunea 7)', () {
    test('comunitatea deschisă și ultima ieșire se salvează și se citesc', () {
      final settings = const CommunitySettings(age: AgeAnswer.atLeast18, joined: true)
          .selectArea('baia-de-cris')
          .left('Cluj-Napoca', DateTime.utc(2026, 12, 25, 9));
      final decoded = CommunitySettingsCodec.decode(CommunitySettingsCodec.encode(settings));
      expect(decoded, settings);
      expect(decoded.selectedArea, 'baia-de-cris');
      expect(decoded.lastLeft!.name, 'Cluj-Napoca');
    });

    test('un fișier de dinainte (fără cele două) se citește ca înainte', () {
      final old = CommunitySettingsCodec.encode(const CommunitySettings(age: AgeAnswer.atLeast18));
      expect(old.containsKey('selectedArea'), isFalse);
      expect(CommunitySettingsCodec.decode(old).lastLeft, isNull);
    });
  });

  group('numărul de membri', () {
    test('sub 10: „sub 10 membri”; de la 10, numărul exact (ro și en)', () {
      final ro = lookupAppLocalizations(const Locale('ro'));
      final en = lookupAppLocalizations(const Locale('en'));
      expect(memberCount(ro, null), 'sub 10 membri');
      expect(memberCount(en, null), 'under 10 members');
      expect(memberCount(ro, 128), '128 de membri');
      expect(memberCount(en, 10), '10 members');
      const small = CommunityZone(id: 'f', city: 'Florești', county: 'Cluj', members: null, groups: []);
      expect(zoneMeta(ro, small), 'Cluj · sub 10 membri · zonă aproximativă');
      expect(zoneMeta(en, small), 'Cluj · under 10 members · approximate area');
      expect(ro.communityMembers(memberCount(ro, null)), '· sub 10 membri');
    });
  });
}
