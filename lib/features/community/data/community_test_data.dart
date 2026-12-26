import '../domain/community.dart';

/// Datele de test ale Comunității, pentru aplicația fără server și pentru teste: zona, membrii și
/// conversația din design. Mesajele sunt în română, ca într-un grup real din România (nu trec
/// prin ARB).
abstract final class CommunityTestData {
  static const CommunityMember ioana = CommunityMember(id: 'ioana', name: 'Ioana M.');
  static const CommunityMember radu = CommunityMember(id: 'radu', name: 'Radu T.');
  static const CommunityMember mara = CommunityMember(id: 'mara', name: 'Mara P.');

  /// Utilizatorul (numele lui nu apare în propriile mesaje).
  static const CommunityMember me = CommunityMember(id: 'me', name: '');

  /// Grupul zonei, din design (acolo era cartierul „Mărăști”; acum zona e orașul).
  static const String designGroupId = 'cluj-general';

  /// Codul localității contului din datele de test (nu e un cod SIRUTA real).
  static const int homeSiruta = 54984;

  /// Comunitatea din design: Cluj-Napoca, cu cele 3 grupuri.
  static const CommunityZone zone = CommunityZone(
    id: 'cluj',
    city: 'Cluj-Napoca',
    county: 'Cluj',
    members: 128,
    groups: [
      CommunityGroup(id: designGroupId, kind: GroupKind.general),
      CommunityGroup(id: 'cluj-beginners', kind: GroupKind.beginners),
      CommunityGroup(id: 'cluj-home', kind: GroupKind.home),
    ],
  );

  /// Baia de Criș (ComunitateDoua.dc.html), cu grupuri.
  static const CommunityZone baiaDeCris = CommunityZone(
    id: 'baia-de-cris',
    city: 'Baia de Criș',
    county: 'Hunedoara',
    members: 41,
    groups: [
      CommunityGroup(id: 'baia-general', kind: GroupKind.general),
      CommunityGroup(id: 'baia-beginners', kind: GroupKind.beginners),
      CommunityGroup(id: 'baia-home', kind: GroupKind.home),
    ],
  );

  /// Florești (ADouaComunitate.dc.html): fără grup încă.
  static const CommunityZone floresti = CommunityZone(
    id: 'floresti',
    city: 'Florești',
    county: 'Cluj',
    members: null,
    groups: [],
  );

  /// Apahida: fără grup încă.
  static const CommunityZone apahida = CommunityZone(
    id: 'apahida',
    city: 'Apahida',
    county: 'Cluj',
    members: null,
    groups: [],
  );

  /// Zonele pe care le găsește căutarea din „A doua comunitate” (codurile nu sunt coduri SIRUTA reale).
  static const List<TestArea> areas = [
    TestArea(siruta: 54984, locality: 'Cluj-Napoca', zone: zone),
    TestArea(siruta: 57706, locality: 'Florești', zone: floresti),
    TestArea(siruta: 55696, locality: 'Apahida', zone: apahida),
    TestArea(siruta: 87754, locality: 'Baia de Criș', zone: baiaDeCris),
  ];

  /// Ziua în care se petrece conversația: azi dacă e trecut de 9 dimineața, altfel ieri
  /// (mesajele au ore între 08:12 și 08:31 și nu pot fi în viitor).
  static DateTime conversationDay(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return now.hour >= 9 ? today : DateTime(today.year, today.month, today.day - 1);
  }

  /// Mesajele de pornire ale grupului [groupId]: conversația din design în grupul zonei, sfatul
  /// Ioanei și cardul Marei la începători, nimic în rest.
  static List<ChatItem> seed(String groupId, DateTime now) {
    final day = conversationDay(now);
    DateTime at(int hour, int minute) => DateTime(day.year, day.month, day.day, hour, minute);
    final advice = ChatMessage(
      id: '$groupId-1',
      groupId: groupId,
      author: ioana,
      sentAt: at(8, 12),
      text: 'La presa de picioare nu bloca genunchii la final. Mai bine o greutate mai mică și mișcarea completă.',
    );
    final activity = ActivityPost(
      id: '$groupId-4',
      groupId: groupId,
      author: mara,
      sentAt: at(8, 31),
      workoutTitle: 'Corp întreg A',
      exerciseCount: 6,
      newRecords: 2,
      bravoCount: 12,
    );
    if (groupId == designGroupId) {
      return [
        advice,
        ChatMessage(
          id: '$groupId-2',
          groupId: groupId,
          author: radu,
          sentAt: at(8, 20),
          text: 'Merge cineva sâmbătă dimineață la sala de pe Fabricii? Caut partener de antrenament.',
        ),
        ChatMessage(
          id: '$groupId-3',
          groupId: groupId,
          author: me,
          mine: true,
          sentAt: at(8, 24),
          text: 'Eu merg, pe la 10. Sunt în săptămâna 3 din plan.',
        ),
        activity,
      ];
    }
    if (groupId == 'cluj-beginners') return [advice, activity];
    return const [];
  }
}

/// O zonă din datele de test, cu localitatea după care se găsește.
class TestArea {
  const TestArea({required this.siruta, required this.locality, required this.zone});

  final int siruta;
  final String locality;
  final CommunityZone zone;
}
