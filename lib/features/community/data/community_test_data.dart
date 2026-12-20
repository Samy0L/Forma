import '../domain/community.dart';
import '../domain/zone_code.dart';

/// Datele de test ale Comunității, până la server (Etapa 5): zonele, membrii și conversația din
/// design. Mesajele sunt în română, ca într-un grup real din România (nu trec prin ARB).
abstract final class CommunityTestData {
  static const CommunityMember ioana = CommunityMember(id: 'ioana', name: 'Ioana M.', mentor: true);
  static const CommunityMember radu = CommunityMember(id: 'radu', name: 'Radu T.');
  static const CommunityMember mara = CommunityMember(id: 'mara', name: 'Mara P.');

  /// Utilizatorul (numele lui nu apare în propriile mesaje).
  static const CommunityMember me = CommunityMember(id: 'me', name: '');

  /// [shortCity] e numele din grupul de începători („Începători Cluj”).
  static CommunityZone _zone(
    String code,
    String city,
    String district,
    int members,
    String citySlug, [
    String? shortCity,
  ]) => CommunityZone(
    code: ZoneCode.parse(code),
    city: city,
    district: district,
    members: members,
    groups: [
      CommunityGroup(id: '$code-local', name: district),
      CommunityGroup(id: '$citySlug-beginners', name: 'Începători ${shortCity ?? city}'),
      CommunityGroup(id: '$code-home', name: 'Antrenament acasă'),
    ],
  );

  /// Ordonate după oraș, ca în lista „Aleg orașul”.
  static final List<CommunityZone> zones = [
    _zone('u845w', 'Brașov', 'Centrul Vechi', 64, 'brasov'),
    _zone('sxfsc', 'București', 'Universitate', 342, 'bucuresti'),
    _zone('u82f0', 'Cluj-Napoca', 'Centru', 186, 'cluj', 'Cluj'),
    _zone('u82f1', 'Cluj-Napoca', 'Mărăști', 128, 'cluj', 'Cluj'),
    _zone('sxu77', 'Constanța', 'Tomis', 71, 'constanta'),
    _zone('u87s7', 'Iași', 'Copou', 93, 'iasi'),
    _zone('u2ph7', 'Timișoara', 'Centru', 88, 'timisoara'),
  ];

  /// Grupul din design: „Cluj-Napoca · Mărăști”.
  static const String designGroupId = 'u82f1-local';

  /// Ziua în care se petrece conversația: azi dacă e trecut de 9 dimineața, altfel ieri
  /// (mesajele au ore între 08:12 și 08:31 și nu pot fi în viitor).
  static DateTime conversationDay(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return now.hour >= 9 ? today : DateTime(today.year, today.month, today.day - 1);
  }

  /// Mesajele de pornire ale grupului [groupId]: conversația din design în grupul Mărăști,
  /// sfatul Ioanei și cardul Marei în celelalte grupuri de cartier, nimic în rest.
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
          seen: true,
        ),
        activity,
      ];
    }
    if (groupId.endsWith('-local')) return [advice, activity];
    return const [];
  }
}
