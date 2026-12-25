import 'package:flutter/foundation.dart';

import '../../account/domain/account_models.dart';
import 'community.dart';

/// Rezultatul întrebării despre vârstă, înainte de primul acces în Comunitate. Anul nașterii
/// nu se păstrează: doar categoria.
enum AgeAnswer {
  /// Nu a răspuns încă: Comunitatea cere anul nașterii.
  unanswered,

  /// Din anul nașterii poate avea sub 16 ani: tabul rămâne închis (restul aplicației merge normal).
  under16,

  /// Din anul nașterii are cel puțin 16 ani, dar poate avea sub 18.
  from16to17,

  /// Din anul nașterii are cel puțin 18 ani.
  atLeast18;

  /// Comunitatea e deschisă de la 16 ani.
  bool get allowsCommunity => this == from16to17 || this == atLeast18;

  /// Categoria din profil (`null` = nu a răspuns).
  AgeGroup? get group => switch (this) {
    unanswered => null,
    under16 => AgeGroup.under16,
    from16to17 => AgeGroup.from16to17,
    atLeast18 => AgeGroup.atLeast18,
  };

  static AgeAnswer fromGroup(AgeGroup? group) => switch (group) {
    null => unanswered,
    AgeGroup.under16 => under16,
    AgeGroup.from16to17 => from16to17,
    AgeGroup.atLeast18 => atLeast18,
  };
}

/// Vârsta din anul nașterii, calculată pe telefon.
abstract final class AgeCheck {
  static const int minimumAge = 16;
  static const int adultAge = 18;

  /// Câți ani înapoi merge lista de ani.
  static const int oldestAge = 100;

  /// Anii din listă, de la cel curent înapoi. Lista nu arată pragul: are și anii sub 16.
  static List<int> birthYears(DateTime today) => [for (var age = 0; age <= oldestAge; age++) today.year - age];

  /// Doar cu anul, ziua de naștere nu se știe: contează vârsta cea mai mică posibilă (născut pe
  /// 31 decembrie). Cine împlinește 16 ani anul acesta intră de la 1 ianuarie anul viitor.
  static AgeAnswer fromBirthYear(int year, DateTime today) {
    final youngest = today.year - year - 1;
    if (youngest < minimumAge) return AgeAnswer.under16;
    return youngest < adultAge ? AgeAnswer.from16to17 : AgeAnswer.atLeast18;
  }
}

/// Categoria de vârstă e a contului: cu server, cea din profil are întâietate față de cea de pe
/// telefon (de ex. pe un telefon nou sau după un răspuns dat pe alt telefon).
abstract final class AgeSync {
  /// Setările după ce a sosit profilul: categoria și corectura vin de pe server. Excepție face
  /// corectura începută pe telefon („Am greșit anul nașterii”), care așteaptă noul răspuns.
  ///
  /// Un răspuns de pe telefon nu urcă singur pe server: putea fi dat în alt cont.
  static CommunitySettings adopt(CommunitySettings local, AccountProfile profile) {
    final server = AgeAnswer.fromGroup(profile.ageGroup);
    final correcting =
        local.age == AgeAnswer.unanswered && local.ageCorrected && server == AgeAnswer.under16 && !profile.ageCorrected;
    return local._copy(
      age: correcting ? AgeAnswer.unanswered : server,
      ageCorrected: local.ageCorrected || profile.ageCorrected,
    );
  }
}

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

/// Ultima ieșire dintr-o comunitate, ținută doar pe telefon (serverul ține doar data ultimei schimbări):
/// cardul „A doua comunitate, de pe …” spune din ce comunitate a ieșit omul.
@immutable
class LeftCommunity {
  const LeftCommunity({required this.name, required this.at});

  final String name;
  final DateTime at;

  @override
  bool operator ==(Object other) => other is LeftCommunity && other.name == name && other.at == at;

  @override
  int get hashCode => Object.hash(name, at);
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

  /// O singură dată: grupul localității din profil, ce află serverul, regulile și „Intră în grup”.
  intro,

  /// Chatul grupului.
  chat,
}

/// Ce ține telefonul despre Comunitate (`community.json`): răspunsul despre vârstă, dacă a intrat
/// în grup, regulile acceptate, oamenii blocați și mesajele raportate. Zona vine din localitatea
/// profilului, pe server; coordonatele nu sunt nicăieri.
@immutable
class CommunitySettings {
  const CommunitySettings({
    this.age = AgeAnswer.unanswered,
    this.joined = false,
    this.rulesAccepted,
    this.blocked = const [],
    this.reported = const {},
    this.ageCorrected = false,
    this.resetNotice = false,
    this.lastSeen,
    this.dismissedAnnouncements = const [],
    this.selectedArea,
    this.lastLeft,
  });

  static const CommunitySettings initial = CommunitySettings();

  final AgeAnswer age;

  /// A trecut de ecranul „Grupul localității tale” („Intră în grup”).
  final bool joined;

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

  /// Ora (de pe server, UTC) celui mai nou mesaj de la alții văzut în Comunitate; `null` până la
  /// primul. Punctul de pe tab apare pentru unul mai nou.
  final DateTime? lastSeen;

  /// Id-urile anunțurilor închise cu „×”, cele mai noi la final (cel mult
  /// [maxDismissedAnnouncements]).
  final List<String> dismissedAnnouncements;

  static const int maxDismissedAnnouncements = 50;

  /// Zona comunității deschise ultima dată pe tab (cu două comunități); `null` = prima din listă.
  final String? selectedArea;

  /// Ultima ieșire dintr-o comunitate, făcută pe acest telefon.
  final LeftCommunity? lastLeft;

  /// Comutatorul de pe Comunitate: [areaId] rămâne deschisă și data viitoare.
  CommunitySettings selectArea(String areaId) => _copy(selectedArea: areaId);

  /// „Ieși” din Comunitățile tale.
  CommunitySettings left(String name, DateTime at) => _copy(lastLeft: LeftCommunity(name: name, at: at.toUtc()));

  /// „×” pe anunț: nu mai apare pe acest telefon.
  CommunitySettings dismissAnnouncement(String id) {
    if (dismissedAnnouncements.contains(id)) return this;
    final next = [...dismissedAnnouncements, id];
    final overflow = next.length - maxDismissedAnnouncements;
    return _copy(dismissedAnnouncements: List.unmodifiable(overflow > 0 ? next.sublist(overflow) : next));
  }

  /// Un mesaj de la alții, din [latest], e mai nou decât ce s-a văzut.
  bool hasUnread(DateTime? latest) {
    final seen = lastSeen;
    return latest != null && (seen == null || latest.isAfter(seen));
  }

  /// A văzut Comunitatea cu mesajele până la [latest]. Ora nu se dă înapoi.
  CommunitySettings markSeen(DateTime latest) => hasUnread(latest) ? _copy(lastSeen: latest.toUtc()) : this;

  /// „Am greșit anul nașterii” apare în Profil doar cu tabul închis și doar o dată.
  bool get canCorrectAge => age == AgeAnswer.under16 && !ageCorrected;

  CommunityStep get step => switch (age) {
    AgeAnswer.unanswered => CommunityStep.age,
    AgeAnswer.under16 => CommunityStep.closed,
    AgeAnswer.from16to17 || AgeAnswer.atLeast18 => joined ? CommunityStep.chat : CommunityStep.intro,
  };

  /// Poate scrie în grup: are 16+ și a acceptat regulile în versiunea curentă.
  bool get canPost => age.allowsCommunity && rulesAccepted == CommunityRules.version;

  Set<String> get blockedIds => {for (final b in blocked) b.id};

  bool isBlocked(String memberId) => blocked.any((b) => b.id == memberId);

  CommunitySettings withAge(AgeAnswer answer) => _copy(age: answer);

  /// Corectura unică: Comunitatea cere din nou anul nașterii.
  CommunitySettings correctAge() => canCorrectAge ? _copy(age: AgeAnswer.unanswered, ageCorrected: true) : this;

  /// Setările de după un `community.json` stricat: de la zero, cu anunțul resetării.
  static const CommunitySettings afterReset = CommunitySettings(resetNotice: true);

  CommunitySettings dismissResetNotice() => _copy(resetNotice: false);

  /// „Intră în grup”.
  CommunitySettings join() => _copy(joined: true);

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

  /// Cu server: blocările sunt cele de pe server (de ex. de pe alt telefon), iar raportările de
  /// pe telefon nu mai trebuie ținute minte, pentru că serverul nu mai trimite mesajele raportate.
  /// Așa dispar și id-urile rămase din datele de test.
  CommunitySettings withServerState(List<BlockedMember> serverBlocked) =>
      _copy(blocked: List.unmodifiable(serverBlocked), reported: const {});

  CommunitySettings _copy({
    AgeAnswer? age,
    bool? joined,
    int? rulesAccepted,
    List<BlockedMember>? blocked,
    Set<String>? reported,
    bool? ageCorrected,
    bool? resetNotice,
    DateTime? lastSeen,
    List<String>? dismissedAnnouncements,
    String? selectedArea,
    LeftCommunity? lastLeft,
  }) => CommunitySettings(
    age: age ?? this.age,
    joined: joined ?? this.joined,
    rulesAccepted: rulesAccepted ?? this.rulesAccepted,
    blocked: blocked ?? this.blocked,
    reported: reported ?? this.reported,
    ageCorrected: ageCorrected ?? this.ageCorrected,
    resetNotice: resetNotice ?? this.resetNotice,
    lastSeen: lastSeen ?? this.lastSeen,
    dismissedAnnouncements: dismissedAnnouncements ?? this.dismissedAnnouncements,
    selectedArea: selectedArea ?? this.selectedArea,
    lastLeft: lastLeft ?? this.lastLeft,
  );

  @override
  bool operator ==(Object other) =>
      other is CommunitySettings &&
      other.age == age &&
      other.joined == joined &&
      other.rulesAccepted == rulesAccepted &&
      listEquals(other.blocked, blocked) &&
      setEquals(other.reported, reported) &&
      other.ageCorrected == ageCorrected &&
      other.resetNotice == resetNotice &&
      other.lastSeen == lastSeen &&
      listEquals(other.dismissedAnnouncements, dismissedAnnouncements) &&
      other.selectedArea == selectedArea &&
      other.lastLeft == lastLeft;

  @override
  int get hashCode => Object.hash(
    age,
    joined,
    rulesAccepted,
    Object.hashAll(blocked),
    Object.hashAllUnordered(reported),
    ageCorrected,
    resetNotice,
    lastSeen,
    Object.hashAll(dismissedAnnouncements),
    selectedArea,
    lastLeft,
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
