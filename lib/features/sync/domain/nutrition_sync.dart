import '../../../core/storage/json_read.dart';
import '../../nutrition/data/nutrition_codecs.dart';
import '../../nutrition/domain/nutrition_journal.dart';
import '../../nutrition/domain/nutrition_settings.dart';
import 'health_sync.dart';

/// Ce e în cont din datele de nutriție: documentul cu datele și scopul, apoi amprentele zilelor din
/// jurnal (fără conținutul lor).
class RemoteNutrition {
  const RemoteNutrition({this.settings, this.dayHashes = const {}, this.deletedAt});

  final RemoteDocument? settings;

  /// Ziua (`2026-12-18`) → amprentă.
  final Map<String, String> dayHashes;

  /// Când s-au șters ultima oară datele de nutriție din cont („Șterge datele de nutriție”, de pe orice
  /// telefon); `null` dacă niciodată.
  final DateTime? deletedAt;
}

/// Ce ține minte telefonul despre nutriția din cont: dacă a mai sincronizat-o cu acest cont și ultima
/// ștergere de care știe.
class NutritionSyncBase {
  const NutritionSyncBase({this.synced = false, this.deletedAt});

  static const NutritionSyncBase none = NutritionSyncBase();

  final bool synced;
  final DateTime? deletedAt;

  @override
  bool operator ==(Object other) =>
      other is NutritionSyncBase && other.synced == synced && other.deletedAt == deletedAt;

  @override
  int get hashCode => Object.hash(synced, deletedAt);
}

/// O zi din jurnal de trimis în cont.
class NutritionDayUpload {
  const NutritionDayUpload({required this.day, required this.payload, required this.hash});

  /// `2026-12-18`.
  final String day;
  final JsonObject payload;
  final String hash;
}

/// Sincronizarea datelor de nutriție cu contul, sub aceeași regulă ca antrenamentele (acordul pentru
/// datele de sănătate, pentru versiunea în vigoare a textului).
///
/// - **datele și scopul** (cu comutatorul din Profil): câștigă varianta salvată ultima;
/// - **jurnalul**: se unește pe zile și, în fiecare zi, după id-ul alimentelor ([NutritionDay.merge]):
///   ce s-a scris pe două telefoane rămâne, ce s-a șters pe unul rămâne șters;
/// - ce a scris o versiune mai nouă a aplicației nu se citește și nu se suprascrie;
/// - **datele șterse din cont** („Șterge datele de nutriție”) se șterg și de pe celelalte telefoane care
///   le aveau ([deletionToApply]); altfel s-ar întoarce în cont.
abstract final class NutritionSyncPlanner {
  /// Ștergerea din cont de făcut și pe telefon; `null` dacă telefonul o știe deja. Un telefon care n-a mai
  /// sincronizat nutriția cu contul are date numai ale lui: acelea rămân.
  static DateTime? deletionToApply(NutritionSyncBase base, DateTime? remote) {
    if (remote == null || !base.synced) return null;
    final known = base.deletedAt;
    return known == null || remote.isAfter(known) ? remote : null;
  }

  /// Datele din cont de adus pe telefon; `null` dacă rămân cele de pe telefon.
  static NutritionSettings? settingsToRestore(NutritionSettings? local, RemoteDocument? remote) {
    final decoded = remote == null ? null : decodeSettings(remote);
    if (decoded == null) return null;
    return local == null || decoded.updatedAt.isAfter(local.updatedAt) ? decoded : null;
  }

  /// Datele de pe telefon de trimis; `null` dacă în cont e deja același lucru sau ceva mai nou.
  static JsonObject? settingsToUpload(NutritionSettings? local, RemoteDocument? remote) {
    if (local == null) return null;
    final payload = NutritionSettingsCodec.encode(local);
    if (remote == null) return payload;
    if (remote.schemaVersion > NutritionSettingsCodec.schemaVersion) return null;
    if (remote.fingerprint == HealthSyncPlanner.documentFingerprint(NutritionSettingsCodec.schemaVersion, payload)) {
      return null;
    }
    final decoded = decodeSettings(remote);
    return decoded != null && decoded.updatedAt.isAfter(local.updatedAt) ? null : payload;
  }

  /// Zilele din cont care lipsesc de pe telefon sau diferă: conținutul lor trebuie citit.
  static List<String> daysToFetch(NutritionJournal local, Map<String, String> remoteHashes) {
    final hashes = {for (final day in local.days.values) formatDate(day.date): _hash(day)};
    return [
      for (final MapEntry(key: day, value: hash) in remoteHashes.entries)
        if (hashes[day] != hash) day,
    ]..sort();
  }

  /// Zilele de pe telefon (deja unite cu cele din cont) de trimis. [untouchable]: zilele scrise de o
  /// versiune mai nouă a aplicației.
  static List<NutritionDayUpload> daysToUpload(
    NutritionJournal local,
    Map<String, String> remoteHashes, {
    Set<String> untouchable = const {},
  }) {
    final uploads = <NutritionDayUpload>[];
    for (final day in local.days.values) {
      final key = formatDate(day.date);
      if (untouchable.contains(key)) continue;
      final payload = NutritionJournalCodec.encodeDay(day);
      final hash = HealthSyncPlanner.fingerprint(payload);
      if (remoteHashes[key] != hash) uploads.add(NutritionDayUpload(day: key, payload: payload, hash: hash));
    }
    return uploads..sort((a, b) => a.day.compareTo(b.day));
  }

  /// `null` dacă documentul e stricat sau scris de o versiune mai nouă a aplicației.
  static NutritionSettings? decodeSettings(RemoteDocument document) =>
      _decode(document, NutritionSettingsCodec.schemaVersion, NutritionSettingsCodec.decode);

  static NutritionDay? decodeDay(RemoteDocument document) =>
      _decode(document, NutritionJournalCodec.schemaVersion, NutritionJournalCodec.decodeDay);

  static T? _decode<T>(RemoteDocument document, int current, T Function(JsonObject) decode) {
    // Azi există o singură versiune a formatului; la următoarea, aici intră migrarea celor vechi.
    if (document.schemaVersion != current) return null;
    try {
      return decode(document.payload);
    } on Object {
      return null;
    }
  }

  static String _hash(NutritionDay day) => HealthSyncPlanner.fingerprint(NutritionJournalCodec.encodeDay(day));
}
