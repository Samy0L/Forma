import '../../../core/storage/json_document_store.dart';
import '../../../core/storage/json_read.dart';
import '../domain/community_settings.dart';
import '../domain/zone_code.dart';

/// [CommunitySettings] ↔ JSON (`community.json`). Doar codul de zonă, niciodată coordonate.
abstract final class CommunitySettingsCodec {
  /// Versiunea schemei documentului `community.json`.
  ///
  /// 1: vârsta, zona și sursa ei, versiunea regulilor acceptate, blocările, raportările.
  /// 2: + corectura unică a vârstei (`ageCorrected`) și anunțul resetării (`resetNotice`).
  static const int schemaVersion = 2;

  static final Map<int, JsonMigration> migrations = {
    1: (data) => {...data, 'ageCorrected': false, 'resetNotice': false},
  };

  static JsonMap encode(CommunitySettings settings) {
    final zone = settings.zone;
    final source = settings.zoneSource;
    final rules = settings.rulesAccepted;
    return {
      'age': settings.age.name,
      'zone': ?zone?.value,
      if (zone != null) 'zoneSource': ?source?.name,
      'rulesAccepted': ?rules,
      'blocked': [
        for (final b in settings.blocked) {'id': b.id, 'name': b.name},
      ],
      // Sortate, ca fișierul să rămână stabil între salvări.
      'reported': [...settings.reported]..sort(),
      'ageCorrected': settings.ageCorrected,
      'resetNotice': settings.resetNotice,
    };
  }

  static CommunitySettings decode(JsonMap data) {
    final zoneText = data.containsKey('zone') ? data.string('zone') : null;
    final ZoneCode? zone;
    try {
      zone = zoneText == null ? null : ZoneCode.parse(zoneText);
    } on FormatException catch (e) {
      throw StoreFormatException(e.message);
    }
    return CommunitySettings(
      age: data.enumValue('age', AgeAnswer.values),
      zone: zone,
      zoneSource: zone == null ? null : data.enumValue('zoneSource', ZoneSource.values),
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
    );
  }
}
