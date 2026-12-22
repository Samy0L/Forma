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
    required this.members,
    required this.groups,
  });

  final String id;

  /// „Cluj-Napoca”; în București, „București”.
  final String city;

  /// Sectorul, doar în București („Sectorul 3”).
  final String? district;

  final int members;

  /// În ordinea [GroupKind]: primul e grupul zonei. Gol dacă zona nu are încă grupuri.
  final List<CommunityGroup> groups;

  /// Numele scurt al zonei, pentru grupul ei: „Cluj-Napoca”, „Sectorul 3”.
  String get name => district ?? city;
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
