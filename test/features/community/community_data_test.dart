import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/storage/json_document_store.dart';
import 'package:forma/features/community/data/chat_repository.dart';
import 'package:forma/features/community/data/community_directory.dart';
import 'package:forma/features/community/data/community_settings_codec.dart';
import 'package:forma/features/community/data/community_test_data.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/domain/zone_code.dart';
import 'package:forma/features/community/domain/zone_directory.dart';

void main() {
  group('datele de test', () {
    test('codurile zonelor corespund cartierelor (poziții aproximative din centru)', () {
      final positions = {
        'Mărăști': (46.7784, 23.6175),
        'Universitate': (44.4355, 26.1025),
        'Copou': (47.1767, 27.5700),
        'Tomis': (44.1810, 28.6420),
        'Centrul Vechi': (45.6420, 25.5890),
      };
      for (final MapEntry(key: district, value: (lat, lon)) in positions.entries) {
        final zone = CommunityTestData.zones.firstWhere((z) => z.district == district);
        expect(ZoneCode.fromPosition(lat, lon), zone.code, reason: district);
      }
    });

    test('zona din design: Cluj-Napoca · Mărăști, 128 de membri și cele trei grupuri', () {
      final zone = CommunityTestData.zones.firstWhere((z) => z.code == ZoneCode.parse('u82f1'));
      expect(zone.city, 'Cluj-Napoca');
      expect(zone.members, 128);
      expect(zone.groups.map((g) => g.name), ['Mărăști', 'Începători Cluj', 'Antrenament acasă']);
      expect(zone.groups.first.id, CommunityTestData.designGroupId);
    });

    test('codurile și id-urile grupurilor sunt unice; grupul de începători e comun în oraș', () {
      final zones = CommunityTestData.zones;
      expect(zones.map((z) => z.code).toSet(), hasLength(zones.length));
      final cluj = zones.where((z) => z.city == 'Cluj-Napoca').toList();
      expect(cluj.map((z) => z.groups[1].id).toSet(), {'cluj-beginners'});
      expect(cluj.map((z) => z.groups.first.id).toSet(), hasLength(2));
    });

    test('conversația din design, în ordine, cu orele din design', () {
      final items = CommunityTestData.seed(CommunityTestData.designGroupId, DateTime(2026, 12, 20, 10));
      expect(items.map((i) => i.author.name), ['Ioana M.', 'Radu T.', '', 'Mara P.']);
      expect(items.map((i) => '${i.sentAt.hour}:${i.sentAt.minute}'), ['8:12', '8:20', '8:24', '8:31']);
      expect(items.first.author.mentor, isTrue);
      final mine = items[2] as ChatMessage;
      expect(mine.mine && mine.seen, isTrue);
      expect(mine.text, 'Eu merg, pe la 10. Sunt în săptămâna 3 din plan.');
      final card = items.last as ActivityPost;
      expect((card.workoutTitle, card.exerciseCount, card.newRecords, card.bravoCount), ('Corp întreg A', 6, 2, 12));
      expect(card.bravoByMe, isFalse);
    });

    test('înainte de ora 9, conversația e de ieri (mesajele nu pot fi în viitor)', () {
      final early = DateTime(2027, 1, 1, 7, 30);
      final items = CommunityTestData.seed(CommunityTestData.designGroupId, early);
      expect(items.every((i) => i.sentAt.isBefore(early)), isTrue);
      expect(items.first.sentAt, DateTime(2026, 12, 31, 8, 12));
      expect(CommunityTestData.conversationDay(DateTime(2026, 12, 20, 9)), DateTime(2026, 12, 20));
    });

    test('celelalte grupuri de cartier au sfatul și cardul; restul sunt goale', () {
      final now = DateTime(2026, 12, 20, 10);
      expect(CommunityTestData.seed('sxfsc-local', now), hasLength(2));
      expect(CommunityTestData.seed('sxfsc-local', now).map((i) => i.id).toSet(), hasLength(2));
      expect(CommunityTestData.seed('cluj-beginners', now), isEmpty);
    });
  });

  group('zona comunității', () {
    test('codul din Mărăști găsește comunitatea Mărăști', () async {
      final zone = await TestCommunityDirectory().zoneFor(ZoneCode.fromPosition(46.7784, 23.6175));
      expect(zone?.district, 'Mărăști');
    });

    test('o zonă vecină fără comunitate primește cea mai apropiată', () async {
      // Gheorgheni, în celula de la est de Mărăști.
      final code = ZoneCode.fromPosition(46.7650, 23.6600);
      expect(CommunityTestData.zones.map((z) => z.code), isNot(contains(code)));
      final zone = await TestCommunityDirectory().zoneFor(code);
      expect(zone?.city, 'Cluj-Napoca');
    });

    test('departe de orice comunitate: nicio zonă (nu se inventează una)', () async {
      // Sibiu: ~130 km de Cluj.
      expect(await TestCommunityDirectory().zoneFor(ZoneCode.fromPosition(45.7983, 24.1256)), isNull);
      expect(ZoneMatcher.nearest(ZoneCode.parse('u82f1'), const []), isNull);
    });

    test('lista „Aleg orașul” are toate zonele, ordonate după oraș', () async {
      final choices = await TestCommunityDirectory().choices();
      expect(choices, hasLength(CommunityTestData.zones.length));
      final cities = choices.map((z) => z.city).toList();
      expect(cities, [...cities]..sort());
    });
  });

  group('InMemoryChatRepository', () {
    final now = DateTime(2026, 12, 20, 10, 5);
    late InMemoryChatRepository repo;
    setUp(() => repo = InMemoryChatRepository(now: () => now));
    const group = CommunityTestData.designGroupId;

    test('watch dă conversația, apoi fiecare schimbare', () async {
      final events = <List<ChatItem>>[];
      final sub = repo.watch(group).listen(events.add);
      addTearDown(sub.cancel);
      await pumpEventQueue();
      expect(events.single, hasLength(4));

      final sent = await repo.send(group, '  Vin și eu!  ');
      await pumpEventQueue();
      expect(events, hasLength(2));
      expect(events.last.last, same(sent));
      expect(sent.text, 'Vin și eu!');
      expect(sent.mine, isTrue);
      expect(sent.seen, isFalse);
      expect(sent.sentAt, now);
    });

    test('un mesaj gol nu se trimite', () async {
      expect(() => repo.send(group, '   '), throwsArgumentError);
    });

    test('schimbările dintr-un grup nu ajung la ascultătorii altui grup', () async {
      final events = <List<ChatItem>>[];
      final sub = repo.watch('u82f1-home').listen(events.add);
      addTearDown(sub.cancel);
      await repo.send(group, 'Salut');
      await pumpEventQueue();
      expect(events, hasLength(1));
      expect(events.single, isEmpty);
    });

    test('„Bravo” se dă și se retrage; pe cardurile proprii nu se poate', () async {
      Future<ActivityPost> card(String id) async =>
          (await repo.watch(group).first).whereType<ActivityPost>().firstWhere((p) => p.id == id);
      final mara = (await repo.watch(group).first).whereType<ActivityPost>().single;

      await repo.toggleBravo(mara.id);
      expect(((await card(mara.id)).bravoCount, (await card(mara.id)).bravoByMe), (13, true));
      await repo.toggleBravo(mara.id);
      expect(((await card(mara.id)).bravoCount, (await card(mara.id)).bravoByMe), (12, false));

      final mine = await repo.shareWorkout(group, title: 'Corp întreg B', exerciseCount: 5, newRecords: 1);
      await repo.toggleBravo(mine.id);
      expect((await card(mine.id)).bravoCount, 0);
    });

    test('raportarea și blocarea sunt transmise (pentru moderarea din Etapa 5)', () async {
      await repo.report('$group-2', ReportReason.spam);
      await repo.block('radu');
      expect(repo.reports.single, (itemId: '$group-2', reason: ReportReason.spam));
      expect(repo.blocked, {'radu'});
      await repo.unblock('radu');
      expect(repo.blocked, isEmpty);
    });
  });

  group('CommunitySettingsCodec', () {
    test('dus-întors păstrează tot', () {
      final settings = CommunitySettings.initial
          .withAge(AgeAnswer.atLeast18)
          .withZone(ZoneCode.parse('u82f1'), ZoneSource.manual)
          .acceptRules()
          .block(CommunityTestData.radu)
          .report('b')
          .report('a');
      final json = CommunitySettingsCodec.encode(settings);
      expect(json, {
        'age': 'atLeast18',
        'zone': 'u82f1',
        'zoneSource': 'manual',
        'rulesAccepted': CommunityRules.version,
        'blocked': [
          {'id': 'radu', 'name': 'Radu T.'},
        ],
        'reported': ['a', 'b'],
        'ageCorrected': false,
        'resetNotice': false,
      });
      expect(CommunitySettingsCodec.decode(json), settings);
    });

    test('setările de la început se scriu fără zonă și fără reguli', () {
      final json = CommunitySettingsCodec.encode(CommunitySettings.initial);
      expect(json, {
        'age': 'unanswered',
        'blocked': <Object?>[],
        'reported': <Object?>[],
        'ageCorrected': false,
        'resetNotice': false,
      });
      expect(CommunitySettingsCodec.decode(json), CommunitySettings.initial);
    });

    test('corectura folosită și anunțul resetării se păstrează', () {
      final settings = const CommunitySettings(age: AgeAnswer.under16).correctAge();
      expect(CommunitySettingsCodec.decode(CommunitySettingsCodec.encode(settings)), settings);
      const reset = CommunitySettings.afterReset;
      expect(CommunitySettingsCodec.decode(CommunitySettingsCodec.encode(reset)).resetNotice, isTrue);
    });

    test('schema 1 primește fără corectură folosită și fără anunț', () {
      final migrated = CommunitySettingsCodec.migrations[1]!({
        'age': 'under16',
        'blocked': <Object?>[],
        'reported': <Object?>[],
      });
      final settings = CommunitySettingsCodec.decode(migrated);
      expect(settings.age, AgeAnswer.under16);
      expect(settings.canCorrectAge, isTrue);
      expect(settings.resetNotice, isFalse);
    });

    test('schema 2: vechiul „16+” devine 16–17, restul rămâne', () {
      final migration = CommunitySettingsCodec.migrations[2]!;
      final valid = CommunitySettingsCodec.encode(CommunitySettings.initial);
      expect(CommunitySettingsCodec.decode(migration({...valid, 'age': 'atLeast16'})).age, AgeAnswer.from16to17);
      expect(CommunitySettingsCodec.decode(migration({...valid, 'age': 'under16'})).age, AgeAnswer.under16);
      expect(CommunitySettingsCodec.decode(migration(valid)).age, AgeAnswer.unanswered);
    });

    test('date nevalide fac documentul stricat', () {
      final valid = CommunitySettingsCodec.encode(CommunitySettings.initial);
      for (final bad in <JsonMap>[
        {...valid, 'age': 'maybe'},
        {...valid, 'age': 'atLeast16'},
        {...valid, 'zone': 'u82'},
        {...valid, 'zone': 'u82f1'},
        {
          ...valid,
          'reported': [1],
        },
        {
          ...valid,
          'blocked': ['radu'],
        },
        {'age': 'unanswered'},
      ]) {
        expect(() => CommunitySettingsCodec.decode(bad), throwsA(isA<StoreFormatException>()), reason: '$bad');
      }
    });
  });
}
