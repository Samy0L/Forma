import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/community/data/community_test_data.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/community/domain/community_settings.dart';

void main() {
  final designChat = CommunityTestData.seed(CommunityTestData.designGroupId, DateTime(2026, 12, 20, 10));
  List<String> ids(List<ChatItem> items) => [for (final i in items) i.id];

  group('anul nașterii', () {
    final today = DateTime(2026, 12, 20);

    test('lista are anii de la cel curent înapoi, inclusiv cei sub prag', () {
      final years = AgeCheck.birthYears(today);
      expect(years.first, 2026);
      expect(years.last, 2026 - AgeCheck.oldestAge);
      expect(years, contains(2015));
    });

    test('doar cu anul contează vârsta cea mai mică posibilă', () {
      expect(AgeCheck.fromBirthYear(2009, today), AgeAnswer.from16to17);
      expect(AgeCheck.fromBirthYear(2008, today), AgeAnswer.from16to17);
      // Născut în 2007: poate avea încă 18 ani abia împliniți, dar nu mai puțin.
      expect(AgeCheck.fromBirthYear(2007, today), AgeAnswer.atLeast18);
      expect(AgeCheck.fromBirthYear(1990, today), AgeAnswer.atLeast18);
      // Născut în 2010: poate avea încă 15 ani (dacă e născut pe 31 decembrie).
      expect(AgeCheck.fromBirthYear(2010, today), AgeAnswer.under16);
      expect(AgeCheck.fromBirthYear(2010, DateTime(2027, 1, 1)), AgeAnswer.from16to17);
      expect(AgeCheck.fromBirthYear(2008, DateTime(2027, 1, 1)), AgeAnswer.atLeast18);
      expect(AgeCheck.fromBirthYear(2026, today), AgeAnswer.under16);
    });

    test('Comunitatea e deschisă de la 16 ani, în ambele categorii', () {
      expect(AgeAnswer.unanswered.allowsCommunity, isFalse);
      expect(AgeAnswer.under16.allowsCommunity, isFalse);
      expect(AgeAnswer.from16to17.allowsCommunity, isTrue);
      expect(AgeAnswer.atLeast18.allowsCommunity, isTrue);
      for (final answer in AgeAnswer.values) {
        expect(AgeAnswer.fromGroup(answer.group), answer);
      }
      expect(const CommunitySettings(age: AgeAnswer.from16to17).step, CommunityStep.intro);
      expect(const CommunitySettings(age: AgeAnswer.from16to17).acceptRules().canPost, isTrue);
    });
  });

  group('corectura unică', () {
    test('cu tabul închis, „Am greșit anul nașterii” readuce întrebarea, o singură dată', () {
      const closed = CommunitySettings(age: AgeAnswer.under16);
      expect(closed.canCorrectAge, isTrue);
      final corrected = closed.correctAge();
      expect(corrected.step, CommunityStep.age);
      expect(corrected.ageCorrected, isTrue);
      final again = corrected.withAge(AgeAnswer.under16);
      expect(again.step, CommunityStep.closed);
      expect(again.canCorrectAge, isFalse);
      expect(again.correctAge(), again);
    });

    test('cu 16+ sau fără răspuns nu e nimic de corectat', () {
      expect(CommunitySettings.initial.canCorrectAge, isFalse);
      expect(CommunitySettings.initial.withAge(AgeAnswer.atLeast18).canCorrectAge, isFalse);
    });
  });

  test('anunțul resetării apare o dată', () {
    const reset = CommunitySettings.afterReset;
    expect(reset.resetNotice, isTrue);
    expect(reset.step, CommunityStep.age);
    expect(reset.dismissResetNotice(), CommunitySettings.initial);
  });

  group('confirmarea vârstei', () {
    test('la început Comunitatea cere vârsta și nu se poate scrie', () {
      const s = CommunitySettings.initial;
      expect(s.step, CommunityStep.age);
      expect(s.canPost, isFalse);
    });

    test('sub 16 ani: tabul rămâne închis, chiar după „Intră în grup” și reguli acceptate', () {
      final s = CommunitySettings.initial.join().acceptRules().withAge(AgeAnswer.under16);
      expect(s.step, CommunityStep.closed);
      expect(s.canPost, isFalse);
    });

    test('16+: urmează o dată grupul localității, apoi chatul', () {
      final adult = CommunitySettings.initial.withAge(AgeAnswer.atLeast18);
      expect(adult.step, CommunityStep.intro);
      expect(adult.join().step, CommunityStep.chat);
    });
  });

  group('regulile', () {
    test('se scrie doar după acceptarea regulilor', () {
      final s = CommunitySettings.initial.withAge(AgeAnswer.atLeast18).join();
      expect(s.canPost, isFalse);
      expect(s.acceptRules().canPost, isTrue);
      expect(s.acceptRules().rulesAccepted, CommunityRules.version);
    });

    test('regulile acceptate într-o versiune mai veche trebuie acceptate din nou', () {
      const s = CommunitySettings(age: AgeAnswer.atLeast18, rulesAccepted: CommunityRules.version - 1);
      expect(s.canPost, isFalse);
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

  group('mesaje noi (punctul de pe tab)', () {
    final noon = DateTime.utc(2026, 12, 18, 12);

    test('fără mesaje de la alții nu e nimic nou; primul mesaj e nou', () {
      expect(CommunitySettings.initial.hasUnread(null), isFalse);
      expect(CommunitySettings.initial.hasUnread(noon), isTrue);
    });

    test('văzut până la o oră: doar unul mai nou e nou', () {
      final seen = CommunitySettings.initial.markSeen(noon);
      expect(seen.lastSeen, noon);
      expect(seen.hasUnread(noon), isFalse);
      expect(seen.hasUnread(noon.subtract(const Duration(minutes: 1))), isFalse);
      expect(seen.hasUnread(noon.add(const Duration(seconds: 1))), isTrue);
    });

    test('ora văzută nu se dă înapoi și se ține în UTC', () {
      final seen = CommunitySettings.initial.markSeen(noon);
      expect(seen.markSeen(noon.subtract(const Duration(hours: 1))), same(seen));
      final local = DateTime(2026, 12, 18, 15);
      expect(seen.markSeen(local).lastSeen!.isUtc, isTrue);
      expect(seen.markSeen(local).lastSeen, local.toUtc());
    });

    test('ora văzută contează la egalitate', () {
      expect(CommunitySettings.initial.markSeen(noon), isNot(CommunitySettings.initial));
      expect(CommunitySettings.initial.markSeen(noon), CommunitySettings.initial.markSeen(noon));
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
