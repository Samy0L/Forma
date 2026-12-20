import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/community/data/community_test_data.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/domain/zone_code.dart';

void main() {
  final marasti = ZoneCode.parse('u82f1');
  final designChat = CommunityTestData.seed(CommunityTestData.designGroupId, DateTime(2026, 12, 20, 10));
  List<String> ids(List<ChatItem> items) => [for (final i in items) i.id];

  group('confirmarea vârstei', () {
    test('la început Comunitatea cere vârsta și nu se poate scrie', () {
      const s = CommunitySettings.initial;
      expect(s.step, CommunityStep.age);
      expect(s.canPost, isFalse);
    });

    test('sub 16 ani: tabul rămâne închis, chiar cu zonă și reguli acceptate', () {
      final s = CommunitySettings.initial.withZone(marasti, ZoneSource.manual).acceptRules().withAge(AgeAnswer.under16);
      expect(s.step, CommunityStep.closed);
      expect(s.canPost, isFalse);
    });

    test('16+: urmează zona, apoi chatul', () {
      final adult = CommunitySettings.initial.withAge(AgeAnswer.atLeast16);
      expect(adult.step, CommunityStep.zone);
      expect(adult.withZone(marasti, ZoneSource.location).step, CommunityStep.chat);
    });
  });

  group('regulile', () {
    test('se scrie doar după acceptarea regulilor', () {
      final s = CommunitySettings.initial.withAge(AgeAnswer.atLeast16).withZone(marasti, ZoneSource.location);
      expect(s.canPost, isFalse);
      expect(s.acceptRules().canPost, isTrue);
      expect(s.acceptRules().rulesAccepted, CommunityRules.version);
    });

    test('regulile acceptate într-o versiune mai veche trebuie acceptate din nou', () {
      const s = CommunitySettings(age: AgeAnswer.atLeast16, rulesAccepted: CommunityRules.version - 1);
      expect(s.canPost, isFalse);
    });
  });

  group('zona', () {
    test('„Oprește locația” uită zona și sursa ei; vârsta și regulile rămân', () {
      final s = CommunitySettings.initial
          .withAge(AgeAnswer.atLeast16)
          .withZone(marasti, ZoneSource.location)
          .acceptRules()
          .withoutZone();
      expect(s.zone, isNull);
      expect(s.zoneSource, isNull);
      expect(s.step, CommunityStep.zone);
      expect(s.canPost, isTrue);
    });

    test('zona aleasă manual își păstrează sursa', () {
      final s = CommunitySettings.initial.withZone(marasti, ZoneSource.manual);
      expect(s.zoneSource, ZoneSource.manual);
    });
  });

  group('blocarea', () {
    test('blocarea păstrează numele, nu se dublează, iar deblocarea îl scoate', () {
      final s = CommunitySettings.initial.block(CommunityTestData.radu).block(CommunityTestData.radu);
      expect(s.blocked, [const BlockedMember(id: 'radu', name: 'Radu T.')]);
      expect(s.isBlocked('radu'), isTrue);
      final unblocked = s.block(CommunityTestData.ioana).unblock('radu');
      expect(unblocked.blocked.map((b) => b.name), ['Ioana M.']);
    });
  });

  group('ChatFilter', () {
    test('fără blocări și raportări se vede toată conversația din design', () {
      expect(ChatFilter.visible(designChat, CommunitySettings.initial), designChat);
    });

    test('un om blocat dispare cu tot cu mesajele lui', () {
      final s = CommunitySettings.initial.block(CommunityTestData.radu);
      final visible = ChatFilter.visible(designChat, s);
      expect(visible.any((i) => i.author.id == 'radu'), isFalse);
      expect(visible, hasLength(3));
    });

    test('blocarea ascunde și cardurile de activitate ale omului', () {
      final s = CommunitySettings.initial.block(CommunityTestData.mara);
      expect(ChatFilter.visible(designChat, s).whereType<ActivityPost>(), isEmpty);
    });

    test('un mesaj raportat dispare, restul rămân în ordine', () {
      final reportedId = designChat.first.id;
      final visible = ChatFilter.visible(designChat, CommunitySettings.initial.report(reportedId));
      expect(ids(visible), ids(designChat).skip(1));
    });

    test('după deblocare mesajele revin; cele raportate rămân ascunse', () {
      final ioanaMessage = designChat.first.id;
      final s = CommunitySettings.initial.block(CommunityTestData.ioana).report(ioanaMessage).unblock('ioana');
      expect(ids(ChatFilter.visible(designChat, s)), isNot(contains(ioanaMessage)));
      expect(ChatFilter.visible(designChat, s), hasLength(designChat.length - 1));
    });

    test('mesajele proprii nu sunt ascunse niciodată', () {
      final mine = designChat.firstWhere((i) => i.mine);
      final s = CommunitySettings.initial.block(CommunityTestData.me).report(mine.id);
      expect(ChatFilter.visible(designChat, s), contains(mine));
    });
  });

  test('egalitatea după valoare (providerii notifică doar la schimbări reale)', () {
    final a = CommunitySettings.initial.block(CommunityTestData.radu).report('x').report('y');
    final b = CommunitySettings.initial.block(CommunityTestData.radu).report('y').report('x');
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(a.report('z')));
  });

  group('ChatText', () {
    test('textul e curățat de spații și de prea multe rânduri goale', () {
      expect(ChatText.normalize('  Salut!  '), 'Salut!');
      expect(ChatText.normalize('a\n\n\n\nb'), 'a\n\nb');
    });

    test('un mesaj gol sau prea lung nu se trimite', () {
      expect(ChatText.normalize(' \n '), isNull);
      expect(ChatText.normalize('a' * ChatText.maxLength), hasLength(ChatText.maxLength));
      expect(ChatText.normalize('a' * (ChatText.maxLength + 1)), isNull);
    });

    test('emoji-urile contează câte un caracter', () {
      expect(ChatText.normalize('💪' * ChatText.maxLength), isNotNull);
    });
  });

  group('CommunityMember', () {
    test('inițialele și prenumele din numele scurt', () {
      expect(CommunityTestData.ioana.initials, 'IM');
      expect(CommunityTestData.mara.initials, 'MP');
      expect(CommunityTestData.mara.firstName, 'Mara');
      expect(const CommunityMember(id: 'x', name: 'ștefan').initials, 'Ș');
    });
  });
}
