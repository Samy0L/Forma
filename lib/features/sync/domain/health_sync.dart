import 'dart:convert';

import '../../plan/domain/saved_plan.dart';
import '../../plan/domain/week_schedule.dart';
import '../../workout/domain/workout_log.dart';

typedef JsonObject = Map<String, Object?>;

/// Un document din cont (planul sau programul), cu versiunea formatului.
class RemoteDocument {
  const RemoteDocument({required this.schemaVersion, required this.payload});

  final int schemaVersion;
  final JsonObject payload;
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
  });

  /// Telefonul n-are plan: planul și programul din cont.
  final SavedPlan? restorePlan;
  final ScheduleChanges? restoreSchedule;

  /// Planul și programul de pe telefon, dacă diferă de cele din cont.
  final JsonObject? uploadPlan;
  final JsonObject? uploadSchedule;

  /// Antrenamentele terminate care lipsesc din cont sau s-au schimbat.
  final List<WorkoutUpload> uploadWorkouts;

  /// Antrenamentele din cont care lipsesc de pe telefon (făcute pe alt telefon).
  final List<String> downloadWorkouts;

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
/// - **planul și programul**: cele de pe telefon înlocuiesc copia din cont; doar dacă telefonul
///   n-are plan (telefon nou, aplicație reinstalată) se aduc din cont;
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
  }) {
    SavedPlan? restorePlan;
    ScheduleChanges? restoreSchedule;
    JsonObject? uploadPlan;
    JsonObject? uploadSchedule;

    if (localPlan == null) {
      final remotePlan = remote.plan;
      restorePlan = remotePlan == null ? null : codecs.decodePlan(remotePlan);
      if (restorePlan != null && remote.schedule != null) restoreSchedule = codecs.decodeSchedule(remote.schedule!);
    } else {
      final plan = codecs.encodePlan(localPlan);
      if (!_same(remote.plan, codecs.planVersion, plan)) uploadPlan = plan;
      final schedule = codecs.encodeSchedule(localSchedule);
      if (!_same(remote.schedule, codecs.scheduleVersion, schedule)) uploadSchedule = schedule;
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
    );
  }

  static bool _same(RemoteDocument? remote, int version, JsonObject local) =>
      remote != null && remote.schemaVersion == version && canonicalJson(remote.payload) == canonicalJson(local);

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
