import 'package:flutter/foundation.dart';

import 'community.dart';
import 'zone_code.dart';

/// Rezultatul întrebării despre vârstă, înainte de primul acces în Comunitate. Anul nașterii
/// nu se păstrează: doar acest rezultat.
enum AgeAnswer {
  /// Nu a răspuns încă: Comunitatea cere anul nașterii.
  unanswered,

  /// Din anul nașterii reiese că are cel puțin 16 ani.
  atLeast16,

  /// Din anul nașterii poate avea sub 16 ani: tabul rămâne închis (restul aplicației merge normal).
  under16,
}

/// Vârsta din anul nașterii, calculată pe telefon.
abstract final class AgeCheck {
  static const int minimumAge = 16;

  /// Câți ani înapoi merge lista de ani.
  static const int oldestAge = 100;

  /// Anii din listă, de la cel curent înapoi. Lista nu arată pragul: are și anii sub 16.
  static List<int> birthYears(DateTime today) => [for (var age = 0; age <= oldestAge; age++) today.year - age];

  /// Doar cu anul, ziua de naștere nu se știe: contează vârsta cea mai mică posibilă (născut pe
  /// 31 decembrie). Cine împlinește 16 ani anul acesta intră de la 1 ianuarie anul viitor.
  static AgeAnswer fromBirthYear(int year, DateTime today) =>
      today.year - year - 1 >= minimumAge ? AgeAnswer.atLeast16 : AgeAnswer.under16;
}

/// De unde vine zona: din locația aproximativă sau aleasă din lista de orașe.
enum ZoneSource { location, manual }

/// Un om blocat: numele rămâne salvat ca să apară în lista de deblocare.
@immutable
class BlockedMember {
  const BlockedMember({required this.id, required this.name});

  final String id;
  final String name;

  @override
  bool operator ==(Object other) => other is BlockedMember && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// Regulile grupului: se acceptă înainte de primul mesaj. Dacă se schimbă, [version] crește
/// și utilizatorul le acceptă din nou.
abstract final class CommunityRules {
  static const int version = 1;
}

/// Pasul în care se află utilizatorul la deschiderea tabului Comunitate.
enum CommunityStep {
  /// Întrebarea despre vârstă.
  age,

  /// A spus că are sub 16 ani: tabul e închis.
  closed,

  /// Explicația, regulile și alegerea zonei (locația aproximativă sau orașul).
  zone,

  /// Chatul grupului.
  chat,
}

/// Ce ține telefonul despre Comunitate (`community.json`): răspunsul despre vârstă, zona,
/// regulile acceptate, oamenii blocați și mesajele raportate. Coordonatele nu sunt aici.
@immutable
class CommunitySettings {
  const CommunitySettings({
    this.age = AgeAnswer.unanswered,
    this.zone,
    this.zoneSource,
    this.rulesAccepted,
    this.blocked = const [],
    this.reported = const {},
    this.ageCorrected = false,
    this.resetNotice = false,
  });

  static const CommunitySettings initial = CommunitySettings();

  final AgeAnswer age;
  final ZoneCode? zone;

  /// `null` când [zone] e `null`.
  final ZoneSource? zoneSource;

  /// Versiunea regulilor acceptate; `null` dacă nu le-a acceptat încă.
  final int? rulesAccepted;

  /// În ordinea blocării.
  final List<BlockedMember> blocked;

  /// Id-urile mesajelor raportate: nu mai apar pentru utilizator.
  final Set<String> reported;

  /// A folosit deja corectura unică „Am greșit anul nașterii” din Profil.
  final bool ageCorrected;

  /// `community.json` era stricat și s-a resetat: Comunitatea anunță asta o dată.
  final bool resetNotice;

  /// „Am greșit anul nașterii” apare în Profil doar cu tabul închis și doar o dată.
  bool get canCorrectAge => age == AgeAnswer.under16 && !ageCorrected;

  CommunityStep get step => switch (age) {
    AgeAnswer.unanswered => CommunityStep.age,
    AgeAnswer.under16 => CommunityStep.closed,
    AgeAnswer.atLeast16 => zone == null ? CommunityStep.zone : CommunityStep.chat,
  };

  /// Poate scrie în grup: are 16+ și a acceptat regulile în versiunea curentă.
  bool get canPost => age == AgeAnswer.atLeast16 && rulesAccepted == CommunityRules.version;

  Set<String> get blockedIds => {for (final b in blocked) b.id};

  bool isBlocked(String memberId) => blocked.any((b) => b.id == memberId);

  CommunitySettings withAge(AgeAnswer answer) => _copy(age: answer);

  /// Corectura unică: Comunitatea cere din nou anul nașterii.
  CommunitySettings correctAge() => canCorrectAge ? _copy(age: AgeAnswer.unanswered, ageCorrected: true) : this;

  /// Setările de după un `community.json` stricat: de la zero, cu anunțul resetării.
  static const CommunitySettings afterReset = CommunitySettings(resetNotice: true);

  CommunitySettings dismissResetNotice() => _copy(resetNotice: false);

  CommunitySettings withZone(ZoneCode code, ZoneSource source) => _copy(zone: code, zoneSource: source);

  /// „Oprește locația”: zona se uită, iar Comunitatea revine la alegerea zonei.
  CommunitySettings withoutZone() => _copy(clearZone: true);

  CommunitySettings acceptRules() => _copy(rulesAccepted: CommunityRules.version);

  /// Blocarea cuiva deja blocat nu schimbă nimic.
  CommunitySettings block(CommunityMember member) => isBlocked(member.id)
      ? this
      : _copy(
          blocked: [
            ...blocked,
            BlockedMember(id: member.id, name: member.name),
          ],
        );

  CommunitySettings unblock(String memberId) => _copy(blocked: [...blocked.where((b) => b.id != memberId)]);

  CommunitySettings report(String itemId) => _copy(reported: {...reported, itemId});

  CommunitySettings _copy({
    AgeAnswer? age,
    ZoneCode? zone,
    ZoneSource? zoneSource,
    bool clearZone = false,
    int? rulesAccepted,
    List<BlockedMember>? blocked,
    Set<String>? reported,
    bool? ageCorrected,
    bool? resetNotice,
  }) => CommunitySettings(
    age: age ?? this.age,
    zone: clearZone ? null : zone ?? this.zone,
    zoneSource: clearZone ? null : zoneSource ?? this.zoneSource,
    rulesAccepted: rulesAccepted ?? this.rulesAccepted,
    blocked: blocked ?? this.blocked,
    reported: reported ?? this.reported,
    ageCorrected: ageCorrected ?? this.ageCorrected,
    resetNotice: resetNotice ?? this.resetNotice,
  );

  @override
  bool operator ==(Object other) =>
      other is CommunitySettings &&
      other.age == age &&
      other.zone == zone &&
      other.zoneSource == zoneSource &&
      other.rulesAccepted == rulesAccepted &&
      listEquals(other.blocked, blocked) &&
      setEquals(other.reported, reported) &&
      other.ageCorrected == ageCorrected &&
      other.resetNotice == resetNotice;

  @override
  int get hashCode => Object.hash(
    age,
    zone,
    zoneSource,
    rulesAccepted,
    Object.hashAll(blocked),
    Object.hashAllUnordered(reported),
    ageCorrected,
    resetNotice,
  );
}

/// Ce vede utilizatorul din chat.
abstract final class ChatFilter {
  /// Fără mesajele și cardurile oamenilor blocați și fără elementele raportate. Ale
  /// utilizatorului rămân mereu. Ordinea se păstrează.
  static List<ChatItem> visible(List<ChatItem> items, CommunitySettings settings) {
    final blocked = settings.blockedIds;
    return [
      for (final item in items)
        if (item.mine || (!blocked.contains(item.author.id) && !settings.reported.contains(item.id))) item,
    ];
  }
}
