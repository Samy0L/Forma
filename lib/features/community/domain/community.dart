import 'package:flutter/foundation.dart';

/// Un membru al comunității (numele scurt din design: „Ioana M.”).
@immutable
class CommunityMember {
  const CommunityMember({required this.id, required this.name});

  final String id;
  final String name;

  /// „Ioana M.” → „IM”; „Mara” → „M”.
  String get initials => name
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part.substring(0, 1).toUpperCase())
      .join();

  /// „Ioana M.” → „Ioana” (cardul de activitate: „Mara a terminat…”).
  String get firstName => name.split(RegExp(r'\s+')).firstWhere((part) => part.isNotEmpty, orElse: () => name);

  @override
  bool operator ==(Object other) => other is CommunityMember && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// Felul grupului: cele 3 grupuri ale fiecărei zone.
enum GroupKind {
  /// Grupul zonei, cu numele ei („Cluj-Napoca”, „Sectorul 3”). Deschis implicit.
  general,

  /// „Începători”.
  beginners,

  /// „Antrenament acasă”.
  home,
}

/// Un grup din zonă (pastilele din antet).
@immutable
class CommunityGroup {
  const CommunityGroup({required this.id, required this.kind});

  final String id;
  final GroupKind kind;

  @override
  bool operator ==(Object other) => other is CommunityGroup && other.id == id && other.kind == kind;

  @override
  int get hashCode => Object.hash(id, kind);
}

/// Comunitatea localității din profil: zona (comuna, orașul sau, în București, sectorul), câți
/// membri are și grupurile ei.
@immutable
class CommunityZone {
  const CommunityZone({
    required this.id,
    required this.city,
    this.district,
    this.county,
    required this.members,
    required this.groups,
  });

  final String id;

  /// „Cluj-Napoca”; în București, „București”.
  final String city;

  /// Sectorul, doar în București („Sectorul 3”).
  final String? district;

  /// Județul („Cluj”), pentru rândul de sub comutator și pentru Comunitățile tale.
  final String? county;

  /// Câți membri are zona; null sub [fewMembers] („sub 10 membri”): serverul nu trimite numărul exact
  /// al zonelor mici, ca schimbarea lui să nu arate cine a intrat sau a ieșit.
  final int? members;

  /// Pragul de sub care serverul spune doar „sub 10” (`private.few_members()` din migrarea 20261229100000).
  static const fewMembers = 10;

  /// În ordinea [GroupKind]: primul e grupul zonei. Gol dacă zona nu are încă grupuri.
  final List<CommunityGroup> groups;

  /// Numele scurt al zonei, pentru grupul ei: „Cluj-Napoca”, „Sectorul 3”.
  String get name => district ?? city;

  @override
  bool operator ==(Object other) =>
      other is CommunityZone &&
      other.id == id &&
      other.city == city &&
      other.district == district &&
      other.county == county &&
      other.members == members &&
      listEquals(other.groups, groups);

  @override
  int get hashCode => Object.hash(id, city, district, county, members, Object.hashAll(groups));
}

/// O comunitate a contului: zona și dacă e „Acasă” (zona localității contului).
@immutable
class CommunityMembership {
  const CommunityMembership({required this.zone, required this.home, this.joinedAt});

  final CommunityZone zone;

  /// „Acasă”: zona localității contului. Cealaltă e „Unde studiezi sau lucrezi”.
  final bool home;

  /// De când e omul în ea („din 25 dec.”).
  final DateTime? joinedAt;

  @override
  bool operator ==(Object other) =>
      other is CommunityMembership && other.zone == zone && other.home == home && other.joinedAt == joinedAt;

  @override
  int get hashCode => Object.hash(zone, home, joinedAt);
}

/// Comunitățile tale (`my_communities`): cel mult două, întâi „Acasă”; zona contului (și dacă omul a
/// ieșit din ea) și datele regulii de 30 de zile. Comunitățile le vede doar omul însuși.
@immutable
class MyCommunities {
  const MyCommunities({
    required this.communities,
    required this.home,
    required this.homeSiruta,
    this.startedAt,
    this.changedAt,
  });

  /// Întâi „Acasă”, apoi în ordinea intrării. Poate fi goală (a ieșit din toate).
  final List<CommunityMembership> communities;

  /// Zona localității contului, chiar dacă omul a ieșit din ea (pentru „Intră din nou”).
  final CommunityZone home;

  /// Codul SIRUTA al localității contului (intrarea din nou în „Acasă”).
  final int homeSiruta;

  /// Prima intrare în Comunitate (începutul perioadei libere); `null` înainte de ea.
  final DateTime? startedAt;

  /// Ultima schimbare care contează la regula de 30 de zile (doar data ei, nu ce s-a schimbat).
  final DateTime? changedAt;

  bool get started => startedAt != null;

  /// E în comunitatea „Acasă”.
  bool get inHome => communities.any((c) => c.home);

  /// Mai are loc pentru o comunitate.
  bool get hasRoom => communities.length < 2;

  /// Comunitatea „Unde studiezi sau lucrezi”, dacă există.
  CommunityMembership? get second {
    for (final c in communities) {
      if (!c.home) return c;
    }
    return null;
  }

  /// Zona de pe tab: [selected] (comunitatea aleasă ultima dată) dacă omul e încă în ea, altfel prima
  /// („Acasă”). Înainte de prima intrare, zona contului. `null` fără nicio comunitate.
  CommunityZone? shown(String? selected) {
    if (communities.isEmpty) return started ? null : home;
    return (selected == null ? null : find(selected))?.zone ?? communities.first.zone;
  }

  CommunityMembership? find(String areaId) {
    for (final c in communities) {
      if (c.zone.id == areaId) return c;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is MyCommunities &&
      listEquals(other.communities, communities) &&
      other.home == home &&
      other.homeSiruta == homeSiruta &&
      other.startedAt == startedAt &&
      other.changedAt == changedAt;

  @override
  int get hashCode => Object.hash(Object.hashAll(communities), home, homeSiruta, startedAt, changedAt);
}

/// Un rezultat din căutarea pentru „A doua comunitate”: localitatea găsită și zona ei.
@immutable
class CommunityAreaResult {
  const CommunityAreaResult({
    required this.siruta,
    required this.locality,
    required this.areaId,
    required this.areaName,
    required this.county,
    required this.groups,
    required this.members,
  });

  /// Codul localității găsite: doar el pleacă la server la intrare.
  final int siruta;
  final String locality;
  final String areaId;

  /// Numele comunității („Florești”, „Sectorul 3”).
  final String areaName;
  final String county;
  final int groups;

  /// Ca [CommunityZone.members]: null sub [CommunityZone.fewMembers].
  final int? members;

  bool get hasGroups => groups > 0;

  @override
  bool operator ==(Object other) => other is CommunityAreaResult && other.siruta == siruta && other.areaId == areaId;

  @override
  int get hashCode => Object.hash(siruta, areaId);
}

/// De ce n-a mers o intrare sau o ieșire.
enum CommunityChangeFailure {
  /// Nu au trecut 30 de zile de la ultima schimbare ([CommunityChangeException.until]).
  tooSoon,

  /// Are deja două comunități.
  limitReached,

  /// E deja în comunitatea aceea.
  alreadyMember,

  /// Zona n-are încă grupuri: se cere grupul.
  withoutGroups,

  /// Contul e suspendat în Comunitate.
  suspended,

  /// Fără internet sau serverul nu răspunde.
  network,

  /// Altă eroare a serverului.
  rejected,
}

class CommunityChangeException implements Exception {
  const CommunityChangeException(this.failure, [this.until]);

  final CommunityChangeFailure failure;
  final DateTime? until;

  @override
  String toString() => 'CommunityChangeException(${failure.name})';
}

/// Un element din chat: mesaj text sau card de activitate.
@immutable
sealed class ChatItem {
  const ChatItem({
    required this.id,
    required this.groupId,
    required this.author,
    required this.sentAt,
    this.mine = false,
    this.hidden = false,
  });

  final String id;
  final String groupId;
  final CommunityMember author;
  final DateTime sentAt;

  /// Trimis de utilizator (bula din dreapta, fără nume).
  final bool mine;

  /// Ascuns până la verificarea unui moderator (filtrul de cuvinte sau 3 raportări). Doar autorul
  /// își mai vede mesajul ascuns.
  final bool hidden;
}

/// Un mesaj text.
class ChatMessage extends ChatItem {
  const ChatMessage({
    required super.id,
    required super.groupId,
    required super.author,
    required super.sentAt,
    super.mine,
    super.hidden,
    required this.text,
  });

  final String text;
}

/// Cardul „Mara a terminat Corp întreg A / 6 exerciții · 2 recorduri noi / Bravo · 12”.
class ActivityPost extends ChatItem {
  const ActivityPost({
    required super.id,
    required super.groupId,
    required super.author,
    required super.sentAt,
    super.mine,
    super.hidden,
    required this.workoutTitle,
    required this.exerciseCount,
    required this.newRecords,
    this.bravoCount = 0,
    this.bravoByMe = false,
  });

  /// Numele sesiunii, în limba celui care a partajat („Corp întreg A”).
  final String workoutTitle;
  final int exerciseCount;
  final int newRecords;
  final int bravoCount;
  final bool bravoByMe;

  /// „Bravo” dat sau retras de utilizator.
  ActivityPost toggleBravo() => ActivityPost(
    id: id,
    groupId: groupId,
    author: author,
    sentAt: sentAt,
    mine: mine,
    hidden: hidden,
    workoutTitle: workoutTitle,
    exerciseCount: exerciseCount,
    newRecords: newRecords,
    bravoCount: bravoByMe ? bravoCount - 1 : bravoCount + 1,
    bravoByMe: !bravoByMe,
  );
}

/// De ce raportează utilizatorul un mesaj (foaia de raportare).
enum ReportReason { spam, harassment, inappropriate, dangerousAdvice, other }

/// De ce n-a plecat un mesaj (regulile serverului împotriva spamului).
enum ChatSendFailure {
  /// Prea multe mesaje în ultima oră ([ChatSendException.retryAt] spune de când se poate scrie).
  rateLimited,

  /// Cont mai nou de 7 zile: fără linkuri.
  linksNotAllowed,

  /// Același text trimis deja în ultimele 24 de ore.
  duplicate,

  /// Fără internet sau serverul nu răspunde.
  network,

  /// Altă eroare a serverului.
  rejected,
}

class ChatSendException implements Exception {
  const ChatSendException(this.failure, [this.retryAt]);

  final ChatSendFailure failure;
  final DateTime? retryAt;

  @override
  String toString() => 'ChatSendException(${failure.name})';
}

/// Textul unui mesaj nou.
abstract final class ChatText {
  /// Cel mult atâtea caractere într-un mesaj.
  static const int maxLength = 500;

  /// Textul de trimis: fără spații la capete și cu cel mult un rând gol la rând; `null` dacă e gol
  /// sau mai lung de [maxLength].
  static String? normalize(String text) {
    final trimmed = text.trim().replaceAll(RegExp(r'\n{3,}'), '\n\n');
    // Puncte de cod, nu unități UTF-16: un emoji simplu contează o dată.
    if (trimmed.isEmpty || trimmed.runes.length > maxLength) return null;
    return trimmed;
  }
}
