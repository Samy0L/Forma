import 'dart:convert';

import '../../plan/domain/saved_plan.dart';
import '../../plan/domain/week_schedule.dart';
import '../../workout/domain/workout_log.dart';

typedef JsonObject = Map<String, Object?>;

/// Un document din cont (planul sau programul), cu versiunea formatului.
class RemoteDocument {
  const RemoteDocument({required this.schemaVersion, required this.payload, this.updatedAt});

  final int schemaVersion;
  final JsonObject payload;

  /// Când s-a salvat ultima dată în cont („salvat marți” în „Ai două planuri”).
  final DateTime? updatedAt;

  /// Amprenta documentului, cu versiunea formatului (vezi [SyncBase]).
  String get fingerprint => HealthSyncPlanner.documentFingerprint(schemaVersion, payload);
}

/// Amprentele planului și ale programului din cont la ultima sincronizare reușită, ținute pe
/// telefon. Arată cine s-a schimbat de atunci: telefonul, contul (alt telefon) sau amândouă.
class SyncBase {
  const SyncBase({this.plan, this.schedule});

  static const SyncBase none = SyncBase();

  final String? plan;
  final String? schedule;

  @override
  bool operator ==(Object other) => other is SyncBase && other.plan == plan && other.schedule == schedule;

  @override
  int get hashCode => Object.hash(plan, schedule);
}

/// „Ai două planuri”: planul din cont și cel de pe telefon s-au schimbat amândouă de la ultima
/// sincronizare (sau telefonul nu s-a mai sincronizat cu acest cont). Până la o alegere, planul și
/// programul nu se mai trimit și nu se mai aduc; antrenamentele se unesc mai departe.
class PlanConflict {
  const PlanConflict({required this.remotePlan, this.remoteSchedule, this.savedAt});

  final SavedPlan remotePlan;
  final ScheduleChanges? remoteSchedule;
  final DateTime? savedAt;
}

/// Ce e în cont: documentele și amprentele antrenamentelor (fără conținutul lor).
class RemoteSnapshot {
  const RemoteSnapshot({this.plan, this.schedule, this.workoutHashes = const {}});

  static const RemoteSnapshot empty = RemoteSnapshot();

  final RemoteDocument? plan;
  final RemoteDocument? schedule;

  /// Id → amprentă.
  final Map<String, String> workoutHashes;
}

/// Cum se transformă datele locale în JSON și înapoi (codecurile fișierelor de pe telefon).
/// `decode*` întoarce `null` dacă documentul nu poate fi citit (ex. scris de o versiune mai
/// nouă a aplicației).
abstract interface class HealthCodecs {
  int get planVersion;
  int get scheduleVersion;
  int get workoutVersion;

  JsonObject encodePlan(SavedPlan plan);
  SavedPlan? decodePlan(RemoteDocument document);

  JsonObject encodeSchedule(ScheduleChanges changes);
  ScheduleChanges? decodeSchedule(RemoteDocument document);

  JsonObject encodeWorkout(WorkoutLog log);
}

/// Un antrenament de trimis.
class WorkoutUpload {
  const WorkoutUpload({required this.log, required this.payload, required this.hash});

  final WorkoutLog log;
  final JsonObject payload;
  final String hash;
}

/// Ce face o sincronizare.
class HealthSyncActions {
  const HealthSyncActions({
    this.restorePlan,
    this.restoreSchedule,
    this.uploadPlan,
    this.uploadSchedule,
    this.uploadWorkouts = const [],
    this.downloadWorkouts = const [],
    this.conflict,
    this.base = SyncBase.none,
  });

  /// Planul și programul din cont: telefonul n-are plan, ori doar contul s-a schimbat de la
  /// ultima sincronizare (de pe alt telefon).
  final SavedPlan? restorePlan;
  final ScheduleChanges? restoreSchedule;

  /// Planul și programul de pe telefon, dacă diferă de cele din cont.
  final JsonObject? uploadPlan;
  final JsonObject? uploadSchedule;

  /// Antrenamentele terminate care lipsesc din cont sau s-au schimbat.
  final List<WorkoutUpload> uploadWorkouts;

  /// Antrenamentele din cont care lipsesc de pe telefon (făcute pe alt telefon).
  final List<String> downloadWorkouts;

  /// Două planuri diferite, schimbate amândouă: alege omul („Ai două planuri”).
  final PlanConflict? conflict;

  /// Amprentele din cont după această sincronizare, de ținut minte dacă reușește.
  final SyncBase base;

  bool get isEmpty =>
      restorePlan == null &&
      restoreSchedule == null &&
      uploadPlan == null &&
      uploadSchedule == null &&
      uploadWorkouts.isEmpty &&
      downloadWorkouts.isEmpty;
}

/// Sincronizarea datelor de antrenament cu contul (doar cu consimțământul pentru sănătate).
///
/// Telefonul rămâne sursa principală:
/// - **planul și programul**: se compară cu [SyncBase], amprenta din cont de la ultima sincronizare:
///   - telefonul n-are plan (telefon nou, aplicație reinstalată): se aduc din cont;
///   - s-a schimbat doar telefonul (sau contul n-are încă plan): se trimit;
///   - s-a schimbat doar contul (de pe alt telefon): se aduc;
///   - planurile s-au schimbat amândouă (sau telefonul nu s-a mai sincronizat cu acest cont și
///     planurile diferă): [PlanConflict], până alege omul; nimic nu se suprascrie;
///   - un document scris de o versiune mai nouă a aplicației nu se suprascrie și nu se citește;
///   - programul (mutări, sărituri) schimbat pe ambele: câștigă telefonul, ca până acum;
/// - **antrenamentele**: se unesc după id. Cele terminate pe telefon se trimit (dacă lipsesc sau
///   s-au schimbat), cele din cont care lipsesc de pe telefon se aduc. Nu se șterge nimic
///   automat: copia din cont dispare doar la retragerea consimțământului sau cu contul;
/// - antrenamentul în curs nu pleacă de pe telefon până nu e terminat.
abstract final class HealthSyncPlanner {
  static HealthSyncActions plan({
    required SavedPlan? localPlan,
    required ScheduleChanges localSchedule,
    required WorkoutHistory localHistory,
    required RemoteSnapshot remote,
    required HealthCodecs codecs,
    SyncBase base = SyncBase.none,
  }) {
    SavedPlan? restorePlan;
    ScheduleChanges? restoreSchedule;
    JsonObject? uploadPlan;
    JsonObject? uploadSchedule;
    PlanConflict? conflict;
    var planBase = base.plan;
    var scheduleBase = base.schedule;
    final remotePlan = remote.plan;
    final remoteSchedule = remote.schedule;

    // Aduce planul (și programul, dacă se poate citi) din cont.
    bool pull() {
      final plan = remotePlan == null ? null : codecs.decodePlan(remotePlan);
      if (plan == null) return false;
      restorePlan = plan;
      planBase = remotePlan!.fingerprint;
      if (remoteSchedule != null && remoteSchedule.schemaVersion <= codecs.scheduleVersion) {
        restoreSchedule = codecs.decodeSchedule(remoteSchedule);
        if (restoreSchedule != null) scheduleBase = remoteSchedule.fingerprint;
      }
      return true;
    }

    if (localPlan == null) {
      pull();
    } else if (remotePlan != null && remotePlan.schemaVersion > codecs.planVersion) {
      // Scris de o versiune mai nouă a aplicației: nici nu se citește, nici nu se suprascrie.
    } else {
      final plan = codecs.encodePlan(localPlan);
      final local = documentFingerprint(codecs.planVersion, plan);
      final account = remotePlan?.fingerprint;
      var pulled = false;
      if (account == null) {
        uploadPlan = plan;
        planBase = local;
      } else if (account == local) {
        planBase = local;
      } else if (_samePlan(remotePlan!, local, codecs)) {
        // Același plan, scris de o versiune mai veche a aplicației: se trimite în formatul de acum.
        uploadPlan = plan;
        planBase = local;
      } else if (base.plan == account) {
        uploadPlan = plan;
        planBase = local;
      } else if (base.plan == local) {
        pulled = pull();
        if (!pulled) {
          // Documentul din cont nu se poate citi: îl înlocuiește cel de pe telefon.
          uploadPlan = plan;
          planBase = local;
        }
      } else {
        final decoded = codecs.decodePlan(remotePlan);
        if (decoded == null) {
          uploadPlan = plan;
          planBase = local;
        } else {
          conflict = PlanConflict(
            remotePlan: decoded,
            remoteSchedule: remoteSchedule == null || remoteSchedule.schemaVersion > codecs.scheduleVersion
                ? null
                : codecs.decodeSchedule(remoteSchedule),
            savedAt: remotePlan.updatedAt,
          );
        }
      }
      if (conflict == null && !pulled) {
        final schedule = codecs.encodeSchedule(localSchedule);
        final phoneSchedule = documentFingerprint(codecs.scheduleVersion, schedule);
        final accountSchedule = remoteSchedule?.fingerprint;
        if (remoteSchedule != null && remoteSchedule.schemaVersion > codecs.scheduleVersion) {
          // Ca la plan: nu se atinge.
        } else if (accountSchedule == phoneSchedule) {
          scheduleBase = phoneSchedule;
        } else if (remoteSchedule != null && _sameSchedule(remoteSchedule, phoneSchedule, codecs)) {
          uploadSchedule = schedule;
          scheduleBase = phoneSchedule;
        } else if (accountSchedule != null && base.schedule == phoneSchedule && base.schedule != accountSchedule) {
          final decoded = codecs.decodeSchedule(remoteSchedule!);
          if (decoded != null) {
            restoreSchedule = decoded;
            scheduleBase = accountSchedule;
          } else {
            uploadSchedule = schedule;
            scheduleBase = phoneSchedule;
          }
        } else {
          uploadSchedule = schedule;
          scheduleBase = phoneSchedule;
        }
      }
    }

    final uploads = <WorkoutUpload>[];
    for (final log in localHistory.workouts) {
      if (log.isOpen) continue;
      final payload = codecs.encodeWorkout(log);
      final hash = fingerprint(payload);
      if (remote.workoutHashes[log.id] != hash) uploads.add(WorkoutUpload(log: log, payload: payload, hash: hash));
    }
    final downloads = [
      for (final id in remote.workoutHashes.keys)
        if (localHistory.byId(id) == null) id,
    ]..sort();

    return HealthSyncActions(
      restorePlan: restorePlan,
      restoreSchedule: restoreSchedule,
      uploadPlan: uploadPlan,
      uploadSchedule: uploadSchedule,
      uploadWorkouts: uploads,
      downloadWorkouts: downloads,
      conflict: conflict,
      base: SyncBase(plan: planBase, schedule: scheduleBase),
    );
  }

  /// Documentul din cont, citit și scris din nou în formatul de acum, e chiar cel de pe telefon.
  static bool _samePlan(RemoteDocument remote, String local, HealthCodecs codecs) {
    if (remote.schemaVersion == codecs.planVersion) return false;
    final decoded = codecs.decodePlan(remote);
    return decoded != null && documentFingerprint(codecs.planVersion, codecs.encodePlan(decoded)) == local;
  }

  static bool _sameSchedule(RemoteDocument remote, String local, HealthCodecs codecs) {
    if (remote.schemaVersion == codecs.scheduleVersion) return false;
    final decoded = codecs.decodeSchedule(remote);
    return decoded != null &&
        documentFingerprint(codecs.scheduleVersion, codecs.encodeSchedule(decoded)) == local;
  }

  /// Amprenta unui document din cont: conținutul și versiunea formatului.
  static String documentFingerprint(int schemaVersion, JsonObject payload) =>
      fingerprint({'version': schemaVersion, 'payload': payload});

  /// JSON cu cheile în ordine: același conținut dă același text, oricum l-ar fi reordonat serverul
  /// (și oricum ar scrie un număr întreg: 12 sau 12.0).
  static String canonicalJson(Object? value) => jsonEncode(_sorted(value));

  static Object? _sorted(Object? value) => switch (value) {
    Map() => {for (final key in (value.keys.map((k) => '$k').toList()..sort())) key: _sorted(value[key])},
    List() => [for (final v in value) _sorted(v)],
    double() when value.isFinite && value == value.truncateToDouble() && value.abs() < 1e15 => value.toInt(),
    _ => value,
  };

  /// Amprenta conținutului (FNV-1a pe 32 de biți, în hex): arată dacă un antrenament s-a schimbat.
  /// Nu e o protecție, doar o comparație.
  static String fingerprint(JsonObject payload) {
    var hash = 0x811c9dc5;
    for (final byte in utf8.encode(canonicalJson(payload))) {
      hash ^= byte;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
