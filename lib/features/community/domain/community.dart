import 'package:flutter/foundation.dart';

import 'zone_code.dart';

/// Un membru al comunității (numele scurt din design: „Ioana M.”).
@immutable
class CommunityMember {
  const CommunityMember({required this.id, required this.name, this.mentor = false});

  final String id;
  final String name;

  /// Insigna „MENTOR” (criteriile vin în Etapa 5, odată cu serverul).
  final bool mentor;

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
  bool operator ==(Object other) =>
      other is CommunityMember && other.id == id && other.name == name && other.mentor == mentor;

  @override
  int get hashCode => Object.hash(id, name, mentor);
}

/// Un grup din zonă (pastilele din antet: „Mărăști”, „Începători Cluj”, „Antrenament acasă”).
@immutable
class CommunityGroup {
  const CommunityGroup({required this.id, required this.name});

  final String id;
  final String name;

  @override
  bool operator ==(Object other) => other is CommunityGroup && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// Comunitatea unei zone: „Cluj-Napoca · Mărăști · 128 membri”, cu grupurile ei.
@immutable
class CommunityZone {
  const CommunityZone({
    required this.code,
    required this.city,
    required this.district,
    required this.members,
    required this.groups,
  });

  final ZoneCode code;
  final String city;
  final String district;
  final int members;

  /// Primul e grupul zonei (cartierul), deschis implicit.
  final List<CommunityGroup> groups;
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
  });

  final String id;
  final String groupId;
  final CommunityMember author;
  final DateTime sentAt;

  /// Trimis de utilizator (bula din dreapta, fără nume).
  final bool mine;
}

/// Un mesaj text. [seen] contează doar la mesajele proprii („08:24 · Văzut”).
class ChatMessage extends ChatItem {
  const ChatMessage({
    required super.id,
    required super.groupId,
    required super.author,
    required super.sentAt,
    super.mine,
    required this.text,
    this.seen = false,
  });

  final String text;
  final bool seen;
}

/// Cardul „Mara a terminat Corp întreg A / 6 exerciții · 2 recorduri noi / Bravo · 12”.
class ActivityPost extends ChatItem {
  const ActivityPost({
    required super.id,
    required super.groupId,
    required super.author,
    required super.sentAt,
    super.mine,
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
    workoutTitle: workoutTitle,
    exerciseCount: exerciseCount,
    newRecords: newRecords,
    bravoCount: bravoByMe ? bravoCount - 1 : bravoCount + 1,
    bravoByMe: !bravoByMe,
  );
}

/// De ce raportează utilizatorul un mesaj (foaia de raportare).
enum ReportReason { spam, harassment, inappropriate, dangerousAdvice, other }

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
