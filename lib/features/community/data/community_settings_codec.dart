import '../../../core/storage/json_document_store.dart';
import '../../../core/storage/json_read.dart';
import '../domain/community_settings.dart';

/// [CommunitySettings] ↔ JSON (`community.json`). Fără zonă și fără coordonate.
abstract final class CommunitySettingsCodec {
  /// Versiunea schemei documentului `community.json`.
  ///
  /// 1: vârsta, zona și sursa ei, versiunea regulilor acceptate, blocările, raportările.
  /// 2: + corectura unică a vârstei (`ageCorrected`) și anunțul resetării (`resetNotice`).
  /// 3: vârsta în trei categorii (sub 16 / 16–17 / 18+); vechiul „16+” devine 16–17, varianta
  ///    prudentă (peste 2 ani, serverul o trece singur la 18+).
  /// 4: zona vine din localitatea profilului: în locul codului de zonă (geohash) și al sursei lui,
  ///    doar `joined`. Ecranul „Grupul localității tale” apare o dată și celor care aveau o zonă.
  /// 5: + ora celui mai nou mesaj văzut (`lastSeen`, opțională), pentru punctul de pe tab.
  /// 6: + anunțurile închise (`dismissedAnnouncements`, opțională).
  /// 7: + comunitatea deschisă ultima dată (`selectedArea`) și ultima ieșire (`lastLeft`: nume și dată),
  ///    ambele opționale (Etapa 14, două comunități).
  static const int schemaVersion = 7;

  static final Map<int, JsonMigration> migrations = {
    1: (data) => {...data, 'ageCorrected': false, 'resetNotice': false},
    2: (data) => {...data, if (data['age'] == 'atLeast16') 'age': AgeAnswer.from16to17.name},
    3: (data) => {
      for (final entry in data.entries)
        if (entry.key != 'zone' && entry.key != 'zoneSource') entry.key: entry.value,
      'joined': false,
    },
    // `lastSeen` lipsește până la primul mesaj văzut.
    4: (data) => data,
    // `dismissedAnnouncements` lipsește până la primul anunț închis.
    5: (data) => data,
    // `selectedArea` și `lastLeft` lipsesc până la prima alegere / ieșire.
    6: (data) => data,
  };

  static JsonMap encode(CommunitySettings settings) {
    final rules = settings.rulesAccepted;
    final seen = settings.lastSeen;
    return {
      'age': settings.age.name,
      'joined': settings.joined,
      'rulesAccepted': ?rules,
      'blocked': [
        for (final b in settings.blocked) {'id': b.id, 'name': b.name},
      ],
      // Sortate, ca fișierul să rămână stabil între salvări.
      'reported': [...settings.reported]..sort(),
      'ageCorrected': settings.ageCorrected,
      'resetNotice': settings.resetNotice,
      if (seen != null) 'lastSeen': formatInstant(seen),
      if (settings.dismissedAnnouncements.isNotEmpty) 'dismissedAnnouncements': settings.dismissedAnnouncements,
      'selectedArea': ?settings.selectedArea,
      if (settings.lastLeft case final left?) 'lastLeft': {'name': left.name, 'at': formatInstant(left.at)},
    };
  }

  static CommunitySettings decode(JsonMap data) {
    return CommunitySettings(
      age: data.enumValue('age', AgeAnswer.values),
      joined: data.boolean('joined'),
      rulesAccepted: data.containsKey('rulesAccepted') ? data.integer('rulesAccepted') : null,
      blocked: [
        for (final raw in data.list('blocked'))
          BlockedMember(id: asObject(raw).string('id'), name: asObject(raw).string('name')),
      ],
      reported: {
        for (final raw in data.list('reported'))
          raw is String ? raw : throw const StoreFormatException('„reported” conține un id nevalid'),
      },
      ageCorrected: data.boolean('ageCorrected'),
      resetNotice: data.boolean('resetNotice'),
      lastSeen: data.instantOrNull('lastSeen')?.toUtc(),
      dismissedAnnouncements: data.containsKey('dismissedAnnouncements')
          ? List.unmodifiable([
              for (final raw in data.list('dismissedAnnouncements'))
                raw is String
                    ? raw
                    : throw const StoreFormatException('„dismissedAnnouncements” conține un id nevalid'),
            ])
          : const [],
      selectedArea: data.containsKey('selectedArea') ? data.string('selectedArea') : null,
      lastLeft: data.containsKey('lastLeft')
          ? LeftCommunity(name: data.object('lastLeft').string('name'), at: data.object('lastLeft').instant('at').toUtc())
          : null,
    );
  }
}
