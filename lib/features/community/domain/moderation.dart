import 'package:flutter/foundation.dart';

import 'community.dart';

/// Starea unui mesaj ajuns la moderare.
enum ModerationStatus {
  /// Raportat, încă vizibil pentru ceilalți.
  inReview,

  /// Ascuns de server (3 raportări sau un cuvânt din listă), până la decizia moderatorului.
  autoHidden,

  /// Ascuns de un moderator sau de un admin.
  hiddenByModerator,
}

/// Cele două liste din „Moderare”: de verificat și ascunse de moderare.
enum ModerationView { open, hidden }

/// Ce poate face moderatorul cu un caz.
enum ModerationAction {
  /// „Ascunde mesajul” (sau „Păstrează ascuns” la unul ascuns automat).
  hide,

  /// „Restabilește” (sau „Respinge raportarea” la unul încă vizibil).
  restore,
}

/// O zonă moderată: Cluj-Napoca, jud. Cluj.
@immutable
class ModerationArea {
  const ModerationArea({required this.id, required this.name, required this.county});

  final String id;
  final String name;
  final String county;

  @override
  bool operator ==(Object other) =>
      other is ModerationArea && other.id == id && other.name == name && other.county == county;

  @override
  int get hashCode => Object.hash(id, name, county);
}

/// Pentru un moderator local: zonele lui și câte mesaje așteaptă o decizie.
@immutable
class ModerationSummary {
  const ModerationSummary({required this.areas, required this.open});

  final List<ModerationArea> areas;
  final int open;

  @override
  bool operator ==(Object other) => other is ModerationSummary && listEquals(other.areas, areas) && other.open == open;

  @override
  int get hashCode => Object.hash(Object.hashAll(areas), open);
}

/// Un mesaj la moderare. Fără emailul sau telefonul autorului și fără cine l-a raportat.
@immutable
class ModerationCase {
  const ModerationCase({
    required this.messageId,
    required this.groupKind,
    required this.areaName,
    required this.createdAt,
    required this.status,
    this.text,
    this.workoutTitle,
    this.exerciseCount,
    this.newRecords,
    this.authorName,
    this.authorId,
    this.openReports = 0,
    this.reasons = const [],
    this.filtered = false,
    this.blocked = false,
    this.lastReportedAt,
  });

  final String messageId;
  final GroupKind groupKind;

  /// Numele zonei (numele grupului general).
  final String areaName;
  final DateTime createdAt;
  final ModerationStatus status;

  /// Textul mesajului; la cardurile de antrenament, [workoutTitle] cu cifrele lui.
  final String? text;
  final String? workoutTitle;
  final int? exerciseCount;
  final int? newRecords;

  /// „Andrei P.”; `null` dacă autorul și-a șters contul.
  final String? authorName;

  /// Id-ul autorului: doar pentru admini (panoul, „Suspendă autorul…”); moderatorii locali nu-l primesc.
  final String? authorId;
  final int openReports;

  /// Motivele raportărilor (fără cele puse de server).
  final List<ReportReason> reasons;

  /// Oprit de lista de cuvinte a serverului.
  final bool filtered;

  /// Raportat prin „Blochează” (cineva l-a blocat pe autor din acest mesaj).
  final bool blocked;
  final DateTime? lastReportedAt;

  bool get authorDeleted => authorName == null;

  /// Acțiunile din foaia cazului, în ordinea butoanelor (prima e cea principală).
  /// - în verificare: ascunde sau respinge raportarea;
  /// - ascuns automat: păstrează ascuns sau restabilește;
  /// - ascuns de moderare: restabilește;
  /// - autorul și-a șters contul: doar ascunde (mesajul se șterge la închiderea cazului).
  List<ModerationAction> get actions {
    if (authorDeleted) return status == ModerationStatus.hiddenByModerator ? const [] : const [ModerationAction.hide];
    return switch (status) {
      ModerationStatus.inReview => const [ModerationAction.hide, ModerationAction.restore],
      ModerationStatus.autoHidden => const [ModerationAction.hide, ModerationAction.restore],
      ModerationStatus.hiddenByModerator => const [ModerationAction.restore],
    };
  }

  @override
  bool operator ==(Object other) =>
      other is ModerationCase &&
      other.messageId == messageId &&
      other.groupKind == groupKind &&
      other.areaName == areaName &&
      other.createdAt == createdAt &&
      other.status == status &&
      other.text == text &&
      other.workoutTitle == workoutTitle &&
      other.exerciseCount == exerciseCount &&
      other.newRecords == newRecords &&
      other.authorName == authorName &&
      other.authorId == authorId &&
      other.openReports == openReports &&
      listEquals(other.reasons, reasons) &&
      other.filtered == filtered &&
      other.blocked == blocked &&
      other.lastReportedAt == lastReportedAt;

  @override
  int get hashCode => Object.hash(
    messageId,
    groupKind,
    areaName,
    createdAt,
    status,
    text,
    workoutTitle,
    exerciseCount,
    newRecords,
    authorName,
    authorId,
    openReports,
    Object.hashAll(reasons),
    filtered,
    blocked,
    lastReportedAt,
  );
}

/// De ce n-a mers o decizie.
enum ModerationFailure {
  /// Cazul s-a schimbat între timp (alt moderator a decis, mesajul a dispărut).
  stale,

  /// Rolul nu mai e activ (luat de admin, mutare în altă localitate).
  notAllowed,
  network,
}

class ModerationException implements Exception {
  const ModerationException(this.failure);

  final ModerationFailure failure;

  @override
  String toString() => 'ModerationException($failure)';
}
