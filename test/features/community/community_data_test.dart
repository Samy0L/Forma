import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;
import 'package:forma/core/storage/json_document_store.dart';
import 'package:forma/features/community/data/chat_repository.dart';
import 'package:forma/features/community/data/community_directory.dart';
import 'package:forma/features/community/data/community_settings_codec.dart';
import 'package:forma/features/community/data/community_test_data.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/community/domain/community_settings.dart';

void main() {
  group('datele de test', () {
    test('zona din design: Cluj-Napoca, 128 de membri și cele trei grupuri, în ordine', () {
      const zone = CommunityTestData.zone;
      expect((zone.city, zone.district, zone.name), ('Cluj-Napoca', null, 'Cluj-Napoca'));
      expect(zone.members, 128);
      expect(zone.groups.map((g) => g.kind), GroupKind.values);
      expect(zone.groups.first.id, CommunityTestData.designGroupId);
      expect(zone.groups.map((g) => g.id).toSet(), hasLength(3));
    });

    test('conversația din design, în ordine, cu orele din design', () {
      final items = CommunityTestData.seed(CommunityTestData.designGroupId, DateTime(2026, 12, 20, 10));
      expect(items.map((i) => i.author.name), ['Ioana M.', 'Radu T.', '', 'Mara P.']);
      expect(items.map((i) => '${i.sentAt.hour}:${i.sentAt.minute}'), ['8:12', '8:20', '8:24', '8:31']);
      final mine = items[2] as ChatMessage;
      expect(mine.mine, isTrue);
      expect(mine.text, 'Eu merg, pe la 10. Sunt în săptămâna 3 din plan.');
      expect(items.any((i) => i.hidden), isFalse);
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

    test('începătorii au sfatul și cardul; „Antrenament acasă” e gol', () {
      final now = DateTime(2026, 12, 20, 10);
      expect(CommunityTestData.seed('cluj-beginners', now), hasLength(2));
      expect(CommunityTestData.seed('cluj-beginners', now).map((i) => i.id).toSet(), hasLength(2));
      expect(CommunityTestData.seed('cluj-home', now), isEmpty);
    });
  });

  group('comunitatea din profil', () {
    test('fără server: zona din datele de test; se poate și fără acces', () async {
      final mine = await TestCommunityDirectory().communities();
      expect(mine!.communities.single.zone, CommunityTestData.zone);
      expect(mine.communities.single.home, isTrue);
      expect((await TestCommunityDirectory(null).communities())!.communities, isEmpty);
    });

    test('răspunsul serverului: zona, membrii și grupurile, în ordinea felului lor', () {
      final zone = SupabaseCommunityDirectory.parse({
        'area': {'id': 412, 'name': 'Cluj-Napoca', 'county': 'Cluj', 'sector': false},
        'members': 128,
        'groups': [
          {'id': 9, 'kind': 'home'},
          {'id': 7, 'kind': 'general'},
          {'id': 8, 'kind': 'beginners'},
        ],
      });
      expect((zone.id, zone.city, zone.district, zone.members), ('412', 'Cluj-Napoca', null, 128));
      expect(zone.groups, const [
        CommunityGroup(id: '7', kind: GroupKind.general),
        CommunityGroup(id: '8', kind: GroupKind.beginners),
        CommunityGroup(id: '9', kind: GroupKind.home),
      ]);
    });

    test('în București, zona e sectorul; fără grupuri, lista e goală; un fel necunoscut se sare', () {
      final zone = SupabaseCommunityDirectory.parse({
        'area': {'id': 3, 'name': 'București, Sectorul 3', 'county': 'București', 'sector': true},
        'members': 0,
        'groups': [
          {'id': 1, 'kind': 'running'},
        ],
      });
      expect((zone.city, zone.district, zone.name), ('București', 'Sectorul 3', 'Sectorul 3'));
      expect(zone.groups, isEmpty);
    });
  });

  group('SupabaseChatRepository (fără rețea)', () {
    const me = 'aaaaaaaa-0000-0000-0000-000000000001';
    const radu = 'aaaaaaaa-0000-0000-0000-000000000002';
    final names = {radu: (name: 'Radu T.', avatar: 'silhouette-2')};

    test('un mesaj text: autorul din nume, ora locală, ascuns doar dacă serverul spune', () {
      final item = SupabaseChatRepository.itemFrom(
        {
          'id': 'm1',
          'author_id': radu,
          'kind': 'text',
          'body': 'Salut',
          'created_at': '2026-12-18T07:20:00+00:00',
          'hidden': false,
          'bravo_count': 0,
          'bravo_by_me': false,
        },
        groupId: '7',
        me: me,
        names: names,
      );
      expect(item, isA<ChatMessage>().having((m) => m.text, 'text', 'Salut'));
      expect((item.author.name, item.mine, item.hidden, item.groupId), ('Radu T.', false, false, '7'));
      expect(item.sentAt, DateTime.utc(2026, 12, 18, 7, 20).toLocal());
    });

    test('cardul tău de antrenament, ascuns: „Bravo” și numerele vin de pe server', () {
      final item = SupabaseChatRepository.itemFrom(
        {
          'id': 'm2',
          'author_id': me,
          'kind': 'workout',
          'workout_title': 'Corp întreg A',
          'exercise_count': 6,
          'new_records': 2,
          'created_at': '2026-12-18T07:31:00Z',
          'hidden': true,
          'bravo_count': 3,
          'bravo_by_me': false,
        },
        groupId: '7',
        me: me,
        names: names,
      );
      expect(item, isA<ActivityPost>());
      final post = item as ActivityPost;
      expect((post.mine, post.hidden, post.author.name), (true, true, ''));
      expect((post.workoutTitle, post.exerciseCount, post.newRecords, post.bravoCount), ('Corp întreg A', 6, 2, 3));
    });

    test('erorile anti-spam devin motive; limita orară vine cu ora de reluare', () {
      PostgrestException error(String message, [Object? details]) =>
          PostgrestException(message: message, code: '23514', details: details);
      final limited = SupabaseChatRepository.sendFailure(error('community_rate_limited', '2026-12-18T08:12:00Z'));
      expect(limited.failure, ChatSendFailure.rateLimited);
      expect(limited.retryAt, DateTime.utc(2026, 12, 18, 8, 12).toLocal());
      expect(
        SupabaseChatRepository.sendFailure(error('community_links_not_allowed')).failure,
        ChatSendFailure.linksNotAllowed,
      );
      expect(
        SupabaseChatRepository.sendFailure(error('community_duplicate_message')).failure,
        ChatSendFailure.duplicate,
      );
      expect(SupabaseChatRepository.sendFailure(error('new row violates policy')).failure, ChatSendFailure.rejected);
    });

    test('motivele raportării, ca pe server', () {
      expect(ReportReason.values.map(SupabaseChatRepository.reasonWire), [
        'spam',
        'harassment',
        'inappropriate',
        'dangerous_advice',
        'other',
      ]);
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
      expect(sent.hidden, isFalse);
      expect(sent.sentAt, now);
    });

    test('un mesaj gol nu se trimite', () async {
      expect(() => repo.send(group, '   '), throwsArgumentError);
    });

    test('schimbările dintr-un grup nu ajung la ascultătorii altui grup', () async {
      final events = <List<ChatItem>>[];
      final sub = repo.watch('cluj-home').listen(events.add);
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

    test('„Blochează” dintr-un mesaj: mesajul la moderare o singură dată, apoi blocarea', () async {
      await repo.blockAuthor('$group-3', 'mara');
      await repo.blockAuthor('$group-3', 'mara');
      expect(repo.blockReports, ['$group-3']);
      expect(repo.blocked, {'mara'});
      await repo.report('$group-2', ReportReason.spam);
      await repo.blockAuthor('$group-2', 'radu');
      expect(repo.blockReports, ['$group-3'], reason: 'raportat deja de aceeași persoană');
      expect(repo.blocked, {'mara', 'radu'});
    });
  });

  test('SupabaseChatRepository: după ce erori „Blochează” se face fără raportare', () {
    bool falls(String code, String message) =>
        SupabaseChatRepository.blockFallsBack(PostgrestException(message: message, code: code));
    expect(falls('P0002', 'message_not_found'), isTrue, reason: 'mesajul nu mai e vizibil');
    expect(falls('23514', 'message_author_deleted'), isTrue, reason: 'autorul și-a șters contul');
    expect(falls('PGRST202', 'Could not find the function'), isTrue, reason: 'serverul fără migrarea din Etapa 6');
    expect(falls('23514', 'block_own_message'), isFalse);
    expect(falls('42501', 'permission denied'), isFalse);
  });

  group('CommunitySettingsCodec', () {
    test('dus-întors păstrează tot', () {
      final settings = CommunitySettings.initial
          .withAge(AgeAnswer.atLeast18)
          .join()
          .acceptRules()
          .block(CommunityTestData.radu)
          .report('b')
          .report('a');
      final json = CommunitySettingsCodec.encode(settings);
      expect(json, {
        'age': 'atLeast18',
        'joined': true,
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

    test('setările de la început se scriu fără reguli', () {
      final json = CommunitySettingsCodec.encode(CommunitySettings.initial);
      expect(json, {
        'age': 'unanswered',
        'joined': false,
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

    test('ora celui mai nou mesaj văzut se păstrează, în UTC; lipsește până la primul', () {
      final seen = const CommunitySettings(
        age: AgeAnswer.atLeast18,
        joined: true,
      ).markSeen(DateTime.utc(2026, 12, 18, 7));
      final json = CommunitySettingsCodec.encode(seen);
      expect(json['lastSeen'], '2026-12-18T07:00:00.000Z');
      expect(CommunitySettingsCodec.decode(json), seen);
      expect(CommunitySettingsCodec.encode(CommunitySettings.initial).keys, isNot(contains('lastSeen')));
    });

    test('schema 4 rămâne la fel: fără mesaje văzute', () {
      final schema4 = CommunitySettingsCodec.encode(const CommunitySettings(age: AgeAnswer.atLeast18, joined: true));
      final settings = CommunitySettingsCodec.decode(CommunitySettingsCodec.migrations[4]!(schema4));
      expect(settings, const CommunitySettings(age: AgeAnswer.atLeast18, joined: true));
      expect(settings.lastSeen, isNull);
    });

    test('anunțurile închise se păstrează, în ordine, cel mult 50; lipsesc până la primul', () {
      var settings = const CommunitySettings(age: AgeAnswer.atLeast18, joined: true);
      settings = settings.dismissAnnouncement('7').dismissAnnouncement('9').dismissAnnouncement('7');
      expect(settings.dismissedAnnouncements, ['7', '9']);
      final json = CommunitySettingsCodec.encode(settings);
      expect(json['dismissedAnnouncements'], ['7', '9']);
      expect(CommunitySettingsCodec.decode(json), settings);
      expect(CommunitySettingsCodec.encode(CommunitySettings.initial).keys, isNot(contains('dismissedAnnouncements')));
      for (var i = 0; i < 60; i++) {
        settings = settings.dismissAnnouncement('a$i');
      }
      expect(settings.dismissedAnnouncements.length, CommunitySettings.maxDismissedAnnouncements);
      expect(settings.dismissedAnnouncements.first, 'a10', reason: 'cele mai vechi ies primele');
      expect(settings.dismissedAnnouncements.last, 'a59');
    });

    test('schema 5 rămâne la fel: fără anunțuri închise', () {
      final schema5 = CommunitySettingsCodec.encode(const CommunitySettings(age: AgeAnswer.atLeast18, joined: true));
      final settings = CommunitySettingsCodec.decode(CommunitySettingsCodec.migrations[5]!(schema5));
      expect(settings.dismissedAnnouncements, isEmpty);
    });

    test('schema 1 primește fără corectură folosită și fără anunț', () {
      final migrations = CommunitySettingsCodec.migrations;
      final migrated = [1, 2, 3, 4, 5].fold<JsonMap>({
        'age': 'under16',
        'blocked': <Object?>[],
        'reported': <Object?>[],
      }, (data, version) => migrations[version]!(data));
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

    test('schema 3: codul de zonă și sursa lui dispar; „Grupul localității tale” apare o dată', () {
      final migrated = CommunitySettingsCodec.migrations[3]!({
        'age': 'atLeast18',
        'zone': 'u82f1',
        'zoneSource': 'location',
        'rulesAccepted': CommunityRules.version,
        'blocked': <Object?>[],
        'reported': <Object?>[],
        'ageCorrected': false,
        'resetNotice': false,
      });
      expect(migrated.keys, isNot(contains('zone')));
      expect(migrated.keys, isNot(contains('zoneSource')));
      final settings = CommunitySettingsCodec.decode(migrated);
      expect(settings.step, CommunityStep.intro);
      expect(settings.canPost, isTrue, reason: 'regulile acceptate rămân');
    });

    test('date nevalide fac documentul stricat', () {
      final valid = CommunitySettingsCodec.encode(CommunitySettings.initial);
      for (final bad in <JsonMap>[
        {...valid, 'age': 'maybe'},
        {...valid, 'age': 'atLeast16'},
        {...valid, 'joined': 'da'},
        {...valid, 'lastSeen': 'ieri'},
        {
          ...valid,
          'dismissedAnnouncements': [3],
        },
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
